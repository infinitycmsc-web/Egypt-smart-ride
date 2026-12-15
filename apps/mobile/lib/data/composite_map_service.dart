import 'dart:math' as math;

import 'package:latlong2/latlong.dart';

import '../models/place.dart';
import '../models/route_info.dart';
import 'geoapify_client.dart';
import 'map_service.dart';

/// يجمع المصدرين: نقاط الاهتمام من Geoapify أولا، ثم نتائج Mapbox
/// (الشوارع والعناوين)، في قائمة واحدة بلا تكرار.
class CompositeMapService implements MapService {
  CompositeMapService({required MapService base, GeoapifyClient? poi})
      : _base = base,
        _poi = poi;

  final MapService _base;
  final GeoapifyClient? _poi;

  @override
  bool get isConfigured => _base.isConfigured;

  @override
  Future<List<PlaceSuggestion>> searchPlaces(String query, {LatLng? near}) async {
    final poi = _poi;
    final List<PlaceSuggestion> places;
    if (poi != null && poi.isConfigured) {
      try {
        places = await poi.searchPlaces(query, near: near);
      } on MapServiceException {
        return _base.searchPlaces(query, near: near);
      }
    } else {
      places = const <PlaceSuggestion>[];
    }

    List<PlaceSuggestion> addresses;
    try {
      addresses = await _base.searchPlaces(query, near: near);
    } on MapServiceException {
      addresses = const <PlaceSuggestion>[];
    }

    return mergePlaces(poiResults: places, addressResults: addresses);
  }

  @override
  Future<RouteInfo> route(LatLng from, LatLng to) => _base.route(from, to);

  @override
  Future<String?> reverseGeocode(LatLng point) => _base.reverseGeocode(point);

  /// نقاط الاهتمام أولا، ثم العناوين، مع إسقاط أي نتيجة مكررة بالاسم أو
  /// قريبة (أقل من 40 مترا) من نتيجة سابقة.
  static List<PlaceSuggestion> mergePlaces({
    required List<PlaceSuggestion> poiResults,
    required List<PlaceSuggestion> addressResults,
    int limit = 6,
  }) {
    final out = <PlaceSuggestion>[];
    for (final candidate in [...poiResults, ...addressResults]) {
      final duplicate = out.any(
        (kept) =>
            _sameName(kept.name, candidate.name) ||
            _distanceMeters(kept.point, candidate.point) < 40,
      );
      if (duplicate) {
        continue;
      }
      out.add(candidate);
      if (out.length >= limit) {
        break;
      }
    }
    return out;
  }

  static bool _sameName(String a, String b) {
    String norm(String value) => value
        .replaceAll(RegExp(r'[\u064B-\u065F]'), '')
        .replaceAll('أ', 'ا')
        .replaceAll('إ', 'ا')
        .replaceAll('آ', 'ا')
        .replaceAll('ى', 'ي')
        .replaceAll('ة', 'ه')
        .replaceAll(' ', '')
        .trim();
    final left = norm(a);
    final right = norm(b);
    return left.isNotEmpty && left == right;
  }

  static double _distanceMeters(LatLng a, LatLng b) {
    const earthRadius = 6371000.0;
    const degToRad = math.pi / 180;
    final dLat = (b.latitude - a.latitude) * degToRad;
    final dLng = (b.longitude - a.longitude) * degToRad;
    final lat1 = a.latitude * degToRad;
    final lat2 = b.latitude * degToRad;
    final h = math.pow(math.sin(dLat / 2), 2) +
        math.cos(lat1) * math.cos(lat2) * math.pow(math.sin(dLng / 2), 2);
    final clamped = h < 0 ? 0.0 : (h > 1 ? 1.0 : h.toDouble());
    return earthRadius * 2 * math.asin(math.sqrt(clamped));
  }
}
