import 'mock_ride_repository.dart';
import 'ride_repository.dart';

/// نقطة واحدة للتبديل بين البيانات التجريبية والخدمة الحقيقية.
final RideRepository rideRepository = MockRideRepository();
