/// نقطة على الخريطة: عنوان للعرض وإحداثيات.
class Place {
  const Place({required this.label, required this.lat, required this.lng});

  final String label;
  final double lat;
  final double lng;

  @override
  String toString() => label;
}
