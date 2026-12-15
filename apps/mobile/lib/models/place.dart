import 'package:latlong2/latlong.dart';

/// نقطة على الخريطة: عنوان للعرض وإحداثيات.
class Place {
  const Place({required this.label, required this.lat, required this.lng});

  final String label;
  final double lat;
  final double lng;

  LatLng get point => LatLng(lat, lng);

  @override
  String toString() => label;
}

/// اقتراح مكان من خدمة البحث، أيًّا كان المزوّد.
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
