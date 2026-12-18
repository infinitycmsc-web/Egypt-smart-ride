import '../models/driver_profile.dart';
import '../models/place.dart';
import '../models/ride.dart';
import '../models/trip_quote.dart';

/// العقد الذي تنفذه طبقة البيانات، تجريبية الآن وموصولة بالخدمة لاحقا.
abstract class RideRepository {
  /// السعر يُحسب من مسافة وزمن المسار الحقيقيين، لا من خط مستقيم.
  Future<TripQuote> quote({
    required Place pickup,
    required Place dropoff,
    required double distanceKm,
    required int durationMinutes,
  });

  Future<Ride> requestRide({
    required Place pickup,
    required Place dropoff,
    required TripQuote quote,
    String service = 'ride',
    Map<String, dynamic>? parcel,
    String? deliveryCode,
  });

  Future<List<Ride>> history();

  Future<DriverProfile?> currentDriver();
}
