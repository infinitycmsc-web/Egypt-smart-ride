import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:latlong2/latlong.dart';

import '../core/map_config.dart';
import '../models/place.dart';
import '../models/route_info.dart';
import 'map_service.dart';
import 'polyline_codec.dart';

/// عميل خدمات Google Maps: البحث (Places API الجديدة)، حساب المسار
/// (Directions API)، وتحويل الإحداثيات إلى عنوان (Geocoding API).
///
/// المفتاح يُمرَّر وقت البناء عبر `--dart-define=GOOGLE_MAPS_KEY=...`
/// ولا يُحفظ في المستودع.
class GoogleMapsClient implements MapService {
  GoogleMapsClient({http.Client? client, String? key})
      : _client = client ?? http.Client(),
        _key = key ?? MapConfig.googleMapsKey;

  final http.Client _client;
  final String _key;

  @override
  bool get isConfigured => _key.isNotEmpty;

  @override
  Future<List<PlaceSuggestion>> searchPlaces(String query, {LatLng? near}) async {
    if (_key.isEmpty) {
      throw const MapServiceException('google maps key missing');
    }
    final body = <String, dynamic>{
      'textQuery': query,
      'languageCode': 'ar',
      'regionCode': 'EG',
      'maxResultCount': 5,
      if (near != null)
        'locationBias': {
          'circle': {
            'center': {
              'latitude': near.latitude,
              'longitude': near.longitude,
            },
            'radius': 30000.0,
          },
        },
    };
    final response = await _client.post(
      Uri.parse('https://places.googleapis.com/v1/places:searchText'),
      headers: {
        'Content-Type': 'application/json',
        'X-Goog-Api-Key': _key,
        'X-Goog-FieldMask':
            'places.displayName,places.formattedAddress,places.location',
      },
      body: jsonEncode(body),
    );
    if (response.statusCode != 200) {
      throw MapServiceException('search failed (${response.statusCode})');
    }
    return parsePlaceSearch(jsonDecode(response.body) as Map<String, dynamic>);
  }

  @override
  Future<RouteInfo> route(LatLng from, LatLng to) async {
    if (_key.isEmpty) {
      throw const MapServiceException('google maps key missing');
    }
    final uri = Uri.https('maps.googleapis.com', '/maps/api/directions/json', {
      'origin': '${from.latitude},${from.longitude}',
      'destination': '${to.latitude},${to.longitude}',
      'mode': 'driving',
      'language': 'ar',
      'region': 'eg',
      'key': _key,
    });
    final response = await _client.get(uri);
    if (response.statusCode != 200) {
      throw MapServiceException('route failed (${response.statusCode})');
    }
    return parseDirections(
      jsonDecode(response.body) as Map<String, dynamic>,
      fallbackFrom: from,
      fallbackTo: to,
    );
  }

  @override
  Future<String?> reverseGeocode(LatLng point) async {
    if (_key.isEmpty) {
      throw const MapServiceException('google maps key missing');
    }
    final uri = Uri.https('maps.googleapis.com', '/maps/api/geocode/json', {
      'latlng': '${point.latitude},${point.longitude}',
      'language': 'ar',
      'region': 'eg',
      'key': _key,
    });
    final response = await _client.get(uri);
    if (response.statusCode != 200) {
      throw MapServiceException(
        'reverse geocode failed (${response.statusCode})',
      );
    }
    return parseReverseGeocode(
      jsonDecode(response.body) as Map<String, dynamic>,
    );
  }

  static List<PlaceSuggestion> parsePlaceSearch(Map<String, dynamic> json) {
    final places = (json['places'] as List?) ?? const <dynamic>[];
    return places.map((place) {
      final map = place as Map<String, dynamic>;
      final display = (map['displayName'] as Map?) ?? const <String, dynamic>{};
      final location = (map['location'] as Map?) ?? const <String, dynamic>{};
      final name = (display['text'] as String?) ?? '';
      return PlaceSuggestion(
        name: name.isEmpty ? ((map['formattedAddress'] as String?) ?? '') : name,
        address: (map['formattedAddress'] as String?) ?? name,
        point: LatLng(
          ((location['latitude'] as num?) ?? 0).toDouble(),
          ((location['longitude'] as num?) ?? 0).toDouble(),
        ),
      );
    }).toList();
  }

  static RouteInfo parseDirections(
    Map<String, dynamic> json, {
    LatLng? fallbackFrom,
    LatLng? fallbackTo,
  }) {
    final status = (json['status'] as String?) ?? '';
    if (status.isNotEmpty && status != 'OK') {
      throw MapServiceException('directions: $status');
    }
    final routes = (json['routes'] as List?) ?? const <dynamic>[];
    if (routes.isEmpty) {
      throw const MapServiceException('no route found');
    }
    final route = routes.first as Map<String, dynamic>;
    final legs = (route['legs'] as List?) ?? const <dynamic>[];
    if (legs.isEmpty) {
      throw const MapServiceException('no route legs');
    }
    final leg = legs.first as Map<String, dynamic>;
    final distance = (leg['distance'] as Map?) ?? const <String, dynamic>{};
    final duration = (leg['duration'] as Map?) ?? const <String, dynamic>{};
    final overview =
        (route['overview_polyline'] as Map?) ?? const <String, dynamic>{};
    var points = decodePolyline((overview['points'] as String?) ?? '');
    if (points.isEmpty && fallbackFrom != null && fallbackTo != null) {
      points = [fallbackFrom, fallbackTo];
    }
    return RouteInfo(
      points: points,
      distanceKm: ((distance['value'] as num?) ?? 0).toDouble() / 1000,
      durationMinutes:
          (((duration['value'] as num?) ?? 0).toDouble() / 60).round(),
    );
  }

  static String? parseReverseGeocode(Map<String, dynamic> json) {
    final results = (json['results'] as List?) ?? const <dynamic>[];
    if (results.isEmpty) {
      return null;
    }
    final first = results.first as Map<String, dynamic>;
    return first['formatted_address'] as String?;
  }
}
