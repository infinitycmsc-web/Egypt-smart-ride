import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:latlong2/latlong.dart';

import '../core/geoapify_config.dart';
import '../models/place.dart';
import 'map_service.dart';

/// بحث نقاط الاهتمام (مطاعم، مولات، مستشفيات، محطات) عبر Geoapify.
/// Mapbox لا يملك بيانات أماكن في مصر، فهذه هي المصدر الذي يغطيها.
class GeoapifyClient {
  GeoapifyClient({http.Client? client, String? key})
      : _client = client ?? http.Client(),
        _key = key ?? GeoapifyConfig.key;

  final http.Client _client;
  final String _key;

  bool get isConfigured => _key.isNotEmpty;

  Future<List<PlaceSuggestion>> searchPlaces(
    String query, {
    LatLng? near,
    int limit = 6,
  }) async {
    if (_key.isEmpty) {
      throw const MapServiceException('geoapify key missing');
    }
    final uri = Uri.https('api.geoapify.com', '/v1/geocode/search', {
      'text': query,
      'lang': 'ar',
      'limit': '$limit',
      'filter': 'countrycode:eg',
      'apiKey': _key,
      if (near != null) 'bias': 'proximity:${near.longitude},${near.latitude}',
    });
    final response = await _client.get(uri);
    if (response.statusCode != 200) {
      throw MapServiceException('geoapify search failed (${response.statusCode})');
    }
    return parseSearch(jsonDecode(response.body) as Map<String, dynamic>);
  }

  static List<PlaceSuggestion> parseSearch(Map<String, dynamic> json) {
    final features = (json['features'] as List?) ?? const <dynamic>[];
    final out = <PlaceSuggestion>[];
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
      final name = (properties['name'] as String?) ??
          (properties['address_line1'] as String?) ??
          '';
      final formatted = (properties['formatted'] as String?) ?? name;
      if (name.isEmpty) {
        continue;
      }
      out.add(
        PlaceSuggestion(
          name: name,
          address: formatted,
          point: LatLng(
            (coordinates[1] as num).toDouble(),
            (coordinates[0] as num).toDouble(),
          ),
        ),
      );
    }
    return out;
  }
}
