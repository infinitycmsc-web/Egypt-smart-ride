import 'package:latlong2/latlong.dart';

import '../models/place.dart';
import '../models/route_info.dart';

/// واجهة موحّدة لخدمات الخرائط: البحث، حساب المسار، وتحويل الإحداثيات
/// إلى عنوان. الشاشات تتعامل مع هذه الواجهة فقط، فيمكن تبديل المزوّد
/// (Mapbox أو Google) دون تغيير الشاشات.
abstract class MapService {
  bool get isConfigured;

  Future<List<PlaceSuggestion>> searchPlaces(String query, {LatLng? near});

  Future<RouteInfo> route(LatLng from, LatLng to);

  /// عنوان مقروء لنقطة على الخريطة، أو null إن تعذّر.
  Future<String?> reverseGeocode(LatLng point);
}

class MapServiceException implements Exception {
  const MapServiceException(this.message);

  final String message;

  @override
  String toString() => message;
}
