import '../core/api_config.dart';
import 'api_ride_repository.dart';
import 'firebase_bootstrap.dart';
import 'firestore_ride_repository.dart';
import 'mock_ride_repository.dart';
import 'ride_repository.dart';

/// نقطة واحدة للتبديل بين البيانات التجريبية والخدمة الحقيقية:
/// Firestore عند نجاح تشغيل Firebase، ثم الخدمة عند ضبط عنوانها، وإلا الحساب المحلي.
final RideRepository rideRepository = _build();

RideRepository _build() {
  final mock = MockRideRepository();
  final RideRepository base = ApiConfig.hasApi
      ? ApiRideRepository(fallback: mock, baseUrl: ApiConfig.baseUrl)
      : mock;
  if (!FirebaseBootstrap.ready) {
    return base;
  }
  return FirestoreRideRepository(fallback: base);
}
