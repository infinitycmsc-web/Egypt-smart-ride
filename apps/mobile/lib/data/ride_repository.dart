import '../models/driver_profile.dart';
import '../models/place.dart';
import '../models/ride.dart';
import '../models/trip_quote.dart';

/// العقد الذي تنفذه طبقة البيانات، تجريبية الآن وموصولة بالخدمة لاحقا.
abstract class RideRepository {
  Future<TripQuote> quote({required Place pickup, required Place dropoff});

  Future<Ride> requestRide({
    required Place pickup,
    required Place dropoff,
    required TripQuote quote,
  });

  Future<List<Ride>> history();

  Future<DriverProfile?> currentDriver();
}
