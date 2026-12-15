import 'dart:math' as math;

import '../models/driver_profile.dart';
import '../models/place.dart';
import '../models/ride.dart';
import '../models/ride_status.dart';
import '../models/trip_quote.dart';
import 'ride_repository.dart';

/// تعريفة تجريبية للعرض فقط. التعريفة الحقيقية تأتي من الخدمة وإعدادات الإدارة،
/// وليست ثابتا في كود التطبيق.
class _IllustrativeTariff {
  static const num baseFare = 15;
  static const num perKm = 7.5;
  static const num perMinute = 1.5;
  static const num minimumFare = 25;
}

/// طبقة بيانات تجريبية تعمل بدون خدمة، لتشغيل الواجهات في المرحلة الأولى.
class MockRideRepository implements RideRepository {
  final List<Ride> _rides = <Ride>[];
  var _counter = 1000;

  static const DriverProfile _demoDriver = DriverProfile(
    id: 'drv-demo',
    name: '',
    rating: 4.8,
    vehicleModel: 'Sedan 2020',
    plate: 'أ ب ج 1234',
    isApproved: true,
    isOnline: true,
  );

  @override
  Future<TripQuote> quote({
    required Place pickup,
    required Place dropoff,
  }) async {
    final straightKm = _haversineKm(pickup.lat, pickup.lng, dropoff.lat, dropoff.lng);
    final distanceKm = double.parse((straightKm * 1.35).toStringAsFixed(1));
    final durationMinutes = math.max(4, (distanceKm / 24 * 60).round());

    final raw = _IllustrativeTariff.baseFare +
        _IllustrativeTariff.perKm * distanceKm +
        _IllustrativeTariff.perMinute * durationMinutes;
    final withMinimum = math.max(raw, _IllustrativeTariff.minimumFare);
    final fare = (withMinimum * 2).round() / 2;

    return TripQuote(
      distanceKm: distanceKm,
      durationMinutes: durationMinutes,
      fareEgp: fare,
      minimumFareEgp: _IllustrativeTariff.minimumFare,
    );
  }

  @override
  Future<Ride> requestRide({
    required Place pickup,
    required Place dropoff,
    required TripQuote quote,
  }) async {
    _counter += 1;
    final ride = Ride(
      id: 'ride-$_counter',
      pickup: pickup,
      dropoff: dropoff,
      status: RideStatus.assigned,
      quote: quote,
      driver: _demoDriver,
      requestedAt: DateTime.now(),
    );
    _rides.insert(0, ride);
    return ride;
  }

  @override
  Future<List<Ride>> history() async => List<Ride>.unmodifiable(_rides);

  @override
  Future<DriverProfile?> currentDriver() async => _demoDriver;

  static double _haversineKm(double lat1, double lng1, double lat2, double lng2) {
    const earthKm = 6371.0;
    final dLat = _rad(lat2 - lat1);
    final dLng = _rad(lng2 - lng1);
    final a = math.sin(dLat / 2) * math.sin(dLat / 2) +
        math.cos(_rad(lat1)) *
            math.cos(_rad(lat2)) *
            math.sin(dLng / 2) *
            math.sin(dLng / 2);
    return earthKm * 2 * math.atan2(math.sqrt(a), math.sqrt(1 - a));
  }

  static double _rad(double degrees) => degrees * math.pi / 180;
}
