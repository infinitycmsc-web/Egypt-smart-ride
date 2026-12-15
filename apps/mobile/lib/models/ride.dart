import 'driver_profile.dart';
import 'place.dart';
import 'ride_status.dart';
import 'trip_quote.dart';

/// رحلة واحدة من طلبها حتى إغلاقها.
class Ride {
  const Ride({
    required this.id,
    required this.pickup,
    required this.dropoff,
    required this.status,
    required this.quote,
    this.driver,
    this.requestedAt,
  });

  final String id;
  final Place pickup;
  final Place dropoff;
  final RideStatus status;
  final TripQuote quote;
  final DriverProfile? driver;
  final DateTime? requestedAt;

  Ride copyWith({RideStatus? status, DriverProfile? driver}) => Ride(
        id: id,
        pickup: pickup,
        dropoff: dropoff,
        status: status ?? this.status,
        quote: quote,
        driver: driver ?? this.driver,
        requestedAt: requestedAt,
      );
}
