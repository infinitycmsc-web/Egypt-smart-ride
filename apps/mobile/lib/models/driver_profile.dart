/// بيانات السائق التي تظهر للراكب.
class DriverProfile {
  const DriverProfile({
    required this.id,
    required this.name,
    required this.rating,
    required this.vehicleModel,
    required this.plate,
    required this.isApproved,
    required this.isOnline,
  });

  final String id;
  final String name;
  final double rating;
  final String vehicleModel;
  final String plate;
  final bool isApproved;
  final bool isOnline;
}
