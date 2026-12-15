import '../core/api_config.dart';
import 'api_ride_repository.dart';
import 'mock_ride_repository.dart';
import 'ride_repository.dart';

/// نقطة واحدة للتبديل بين البيانات التجريبية والخدمة الحقيقية:
/// السعر من الخادم عند ضبط عنوان الخدمة، وإلا الحساب المحلي.
final RideRepository rideRepository = _build();

RideRepository _build() {
  final mock = MockRideRepository();
  if (!ApiConfig.hasApi) {
    return mock;
  }
  return ApiRideRepository(fallback: mock, baseUrl: ApiConfig.baseUrl);
}
