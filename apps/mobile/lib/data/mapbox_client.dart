import 'dart:convert';
import 'dart:math';

import 'package:http/http.dart' as http;
import 'package:latlong2/latlong.dart';

import '../models/place.dart';
import '../models/route_info.dart';
import '../core/mapbox_config.dart';
import 'map_service.dart';

export '../models/place.dart' show PlaceSuggestion;

class MapboxException implements Exception {
  const MapboxException(this.message);

  final String message;

  @override
  String toString() => message;
}

/// عميل خدمات Mapbox: البحث عن الأماكن وحساب المسار.
class MapboxClient implements MapService {
  MapboxClient({http.Client? client, String? token, String? sessionToken})
      : _client = client ?? http.Client(),
        _token = token ?? MapboxConfig.token,
        _sessionToken = sessionToken ?? _newSessionToken();

  final http.Client _client;
  final String _token;

  /// جلسة بحث واحدة تُستخدم في Suggest ثم Retrieve كما تشترط Mapbox.
  final String _sessionToken;

  static String _newSessionToken() {
    final random = Random();
    final buffer = StringBuffer();
    for (var i = 0; i < 24; i++) {
      buffer.write(random.nextInt(16).toRadixString(16));
    }
    return buffer.toString();
  }

  @override
  bool get isConfigured => _token.isNotEmpty;

  /// البحث عن الأماكن عبر Search Box API (Suggest ثم Retrieve)، وهي
  /// التي ترجع أماكن ونقاط اهتمام حقيقية في مصر وليس الشوارع فقط.
  /// عند فشلها نرجع إلى خدمة الترميز الجغرافي القديمة.
  @override
  Future<List<PlaceSuggestion>> searchPlaces(String query, {LatLng? near}) async {
    if (_token.isEmpty) {
      throw const MapboxException('map token missing');
    }
    try {
      final suggestions = await _suggest(query, near: near);
      if (suggestions.isEmpty) {
        return const <PlaceSuggestion>[];
      }
      final points = await _retrieve(
        suggestions.map((suggestion) => suggestion.id).toList(),
      );
      return mergeSuggestions(suggestions, points);
    } on MapboxException {
      return _searchWithGeocoding(query, near: near);
    }
  }

  Future<List<SearchBoxSuggestion>> _suggest(String query, {LatLng? near}) async {
    final uri = Uri.https(
      'api.mapbox.com',
      '/search/searchbox/v1/suggest',
      {
        'q': query,
        'access_token': _token,
        'session_token': _sessionToken,
        'language': 'ar',
        'country': 'eg',
        'limit': '6',
        'types': 'poi,address,street,place,locality,neighborhood,district',
        if (near != null) 'proximity': '${near.longitude},${near.latitude}',
      },
    );
    final response = await _client.get(uri);
    if (response.statusCode != 200) {
      throw MapboxException('suggest failed (${response.statusCode})');
    }
    return parseSuggestBox(jsonDecode(response.body) as Map<String, dynamic>);
  }

  Future<Map<String, LatLng>> _retrieve(List<String> ids) async {
    final uri = Uri.https(
      'api.mapbox.com',
      '/search/searchbox/v1/retrieve/${ids.join(',')}',
      {
        'access_token': _token,
        'session_token': _sessionToken,
        'language': 'ar',
      },
    );
    final response = await _client.get(uri);
    if (response.statusCode != 200) {
      throw MapboxException('retrieve failed (${response.statusCode})');
    }
    return parseRetrieveBox(jsonDecode(response.body) as Map<String, dynamic>);
  }

  Future<List<PlaceSuggestion>> _searchWithGeocoding(
    String query, {
    LatLng? near,
  }) async {
    final uri = Uri.https(
      'api.mapbox.com',
      '/geocoding/v5/mapbox.places/${Uri.encodeComponent(query)}.json',
      {
        'access_token': _token,
        'country': 'eg',
        'limit': '5',
        'language': 'ar',
        'autocomplete': 'true',
        if (near != null) 'proximity': '${near.longitude},${near.latitude}',
      },
    );
    final response = await _client.get(uri);
    if (response.statusCode != 200) {
      throw MapboxException('search failed (${response.statusCode})');
    }
    return parseGeocoding(jsonDecode(response.body) as Map<String, dynamic>);
  }

  @override
  Future<RouteInfo> route(LatLng from, LatLng to) async {
    if (_token.isEmpty) {
      throw const MapboxException('map token missing');
    }
    final uri = Uri.https(
      'api.mapbox.com',
      '/directions/v5/mapbox/driving/'
          '${from.longitude},${from.latitude};${to.longitude},${to.latitude}',
      {
        'access_token': _token,
        'geometries': 'geojson',
        'overview': 'full',
        'alternatives': 'false',
      },
    );
    final response = await _client.get(uri);
    if (response.statusCode != 200) {
      throw MapboxException('route failed (${response.statusCode})');
    }
    return parseDirections(jsonDecode(response.body) as Map<String, dynamic>);
  }

  @override
  Future<String?> reverseGeocode(LatLng point) async {
    if (_token.isEmpty) {
      throw const MapboxException('map token missing');
    }
    final uri = Uri.https(
      'api.mapbox.com',
      '/geocoding/v5/mapbox.places/'
          '${point.longitude},${point.latitude}.json',
      {
        'access_token': _token,
        'language': 'ar',
        'limit': '1',
        'types': 'address,poi,place,locality',
      },
    );
    final response = await _client.get(uri);
    if (response.statusCode != 200) {
      throw MapboxException('reverse geocode failed (${response.statusCode})');
    }
    return parseReverseGeocode(
      jsonDecode(response.body) as Map<String, dynamic>,
    );
  }

  /// اقتراح من Search Box قبل معرفة إحداثياته.
  static List<SearchBoxSuggestion> parseSuggestBox(Map<String, dynamic> json) {
    final items = (json['suggestions'] as List?) ?? const <dynamic>[];
    final out = <SearchBoxSuggestion>[];
    for (final item in items) {
      final map = item as Map<String, dynamic>;
      final id = (map['mapbox_id'] as String?) ?? '';
      final name = (map['name'] as String?) ??
          (map['name_preferred'] as String?) ??
          '';
      final address = (map['place_formatted'] as String?) ??
          (map['full_address'] as String?) ??
          name;
      if (id.isEmpty || name.isEmpty) {
        continue;
      }
      out.add(SearchBoxSuggestion(id: id, name: name, address: address));
    }
    return out;
  }

  /// إحداثيات نتائج Retrieve مفهرسة بمعرّف المكان.
  static Map<String, LatLng> parseRetrieveBox(Map<String, dynamic> json) {
    final features = (json['features'] as List?) ?? const <dynamic>[];
    final out = <String, LatLng>{};
    for (final feature in features) {
      final map = feature as Map<String, dynamic>;
      final properties =
          (map['properties'] as Map?) ?? const <String, dynamic>{};
      final geometry = (map['geometry'] as Map?) ?? const <String, dynamic>{};
      final coordinates =
          (geometry['coordinates'] as List?) ?? const <dynamic>[];
      if (coordinates.length < 2) {
        continue;
      }
      final id = (properties['mapbox_id'] as String?) ??
          (map['id'] as String?) ??
          '';
      if (id.isEmpty) {
        continue;
      }
      out[id] = LatLng(
        (coordinates[1] as num).toDouble(),
        (coordinates[0] as num).toDouble(),
      );
    }
    return out;
  }

  /// دمج الاقتراحات مع إحداثياتها؛ ما لا إحداثيات له يُهمل.
  static List<PlaceSuggestion> mergeSuggestions(
    List<SearchBoxSuggestion> suggestions,
    Map<String, LatLng> points,
  ) {
    final out = <PlaceSuggestion>[];
    for (final suggestion in suggestions) {
      final point = points[suggestion.id];
      if (point == null) {
        continue;
      }
      out.add(
        PlaceSuggestion(
          name: suggestion.name,
          address: suggestion.address,
          point: point,
        ),
      );
    }
    return out;
  }

  static List<PlaceSuggestion> parseGeocoding(Map<String, dynamic> json) {
    final features = (json['features'] as List?) ?? const <dynamic>[];
    return features.map((feature) {
      final map = feature as Map<String, dynamic>;
      final center = (map['center'] as List?) ?? const <dynamic>[0, 0];
      final name =
          (map['text'] as String?) ?? (map['place_name'] as String?) ?? '';
      return PlaceSuggestion(
        name: name,
        address: (map['place_name'] as String?) ?? name,
        point: LatLng(
          (center[1] as num).toDouble(),
          (center[0] as num).toDouble(),
        ),
      );
    }).toList();
  }

  static String? parseReverseGeocode(Map<String, dynamic> json) {
    final features = (json['features'] as List?) ?? const <dynamic>[];
    if (features.isEmpty) {
      return null;
    }
    final first = features.first as Map<String, dynamic>;
    return (first['place_name'] as String?) ?? (first['text'] as String?);
  }

  static RouteInfo parseDirections(Map<String, dynamic> json) {
    final routes = (json['routes'] as List?) ?? const <dynamic>[];
    if (routes.isEmpty) {
      throw const MapboxException('no route found');
    }
    final route = routes.first as Map<String, dynamic>;
    final geometry = (route['geometry'] as Map?) ?? const <String, dynamic>{};
    final coordinates = (geometry['coordinates'] as List?) ?? const <dynamic>[];
    final points = coordinates.map((coordinate) {
      final pair = coordinate as List;
      return LatLng((pair[1] as num).toDouble(), (pair[0] as num).toDouble());
    }).toList();
    return RouteInfo(
      points: points,
      distanceKm: (route['distance'] as num).toDouble() / 1000,
      durationMinutes: ((route['duration'] as num).toDouble() / 60).round(),
    );
  }
}

/// اقتراح من Mapbox Search Box قبل معرفة إحداثياته.
class SearchBoxSuggestion {
  const SearchBoxSuggestion({
    required this.id,
    required this.name,
    required this.address,
  });

  final String id;
  final String name;
  final String address;
}
