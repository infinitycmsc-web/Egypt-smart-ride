import 'package:latlong2/latlong.dart';

import 'place.dart';

/// مسار محسوب بين نقطتين: الخط على الخريطة والمسافة والزمن.
class RouteInfo {
  const RouteInfo({
    required this.points,
    required this.distanceKm,
    required this.durationMinutes,
  });

  final List<LatLng> points;
  final double distanceKm;
  final int durationMinutes;
}

/// نتيجة اختيار الوجهة من الخريطة.
class DestinationSelection {
  const DestinationSelection({required this.destination, required this.route});

  final Place destination;
  final RouteInfo route;
}
