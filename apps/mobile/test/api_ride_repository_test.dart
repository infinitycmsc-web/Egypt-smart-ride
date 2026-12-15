import 'package:flutter_test/flutter_test.dart';
import 'package:smart_ride/data/api_ride_repository.dart';

void main() {
  group('ApiRideRepository.parseQuote', () {
    test('reads fare and distance from the server response', () {
      final quote = ApiRideRepository.parseQuote({
        'fareEgp': 74.5,
        'distanceKm': 4.96,
        'durationMinutes': 25,
        'commissionEgp': 11.18,
        'driverEarningsEgp': 63.32,
        'tariff': {
          'baseFareEgp': 15,
          'perKmEgp': 7.5,
          'perMinuteEgp': 1.5,
          'minimumFareEgp': 25,
          'surgeMultiplier': 1,
          'commissionPercent': 15,
        },
      });

      expect(quote.fareEgp, 74.5);
      expect(quote.distanceKm, closeTo(4.96, 0.001));
      expect(quote.durationMinutes, 25);
      expect(quote.minimumFareEgp, 25);
    });

    test('survives a response without a tariff block', () {
      final quote = ApiRideRepository.parseQuote({'fareEgp': 30});
      expect(quote.fareEgp, 30);
      expect(quote.minimumFareEgp, 0);
    });
  });
}
