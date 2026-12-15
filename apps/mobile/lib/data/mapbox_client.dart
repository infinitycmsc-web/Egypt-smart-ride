import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:latlong2/latlong.dart';

import '../models/route_info.dart';
import '../core/mapbox_config.dart';

class MapboxException implements Exception {
  const MapboxException(this.message);

  final String message;

  @override
  String toString() => message;
}

/// اقتراح مكان من خدمة البحث.
class PlaceSuggestion {
  const PlaceSuggestion({
    required this.name,
    required this.address,
    required this.point,
  });

  final String name;
  final String address;
  final LatLng point;
}

/// عميل خدمات Mapbox: البحث عن الأماكن وحساب المسار.
class MapboxClient {
  MapboxClient({http.Client? client, String? token})
      : _client = client ?? http.Client(),
        _token = token ?? MapboxConfig.token;

  final http.Client _client;
  final String _token;

  bool get isConfigured => _token.isNotEmpty;

  Future<List<PlaceSuggestion>> searchPlaces(String query, {LatLng? near}) async {
    if (_token.isEmpty) {
      throw const MapboxException('map token missing');
    }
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
