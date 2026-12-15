import 'package:flutter_test/flutter_test.dart';
import 'package:smart_ride/models/ride_status.dart';

void main() {
  group('RideStatus', () {
    test('follows the happy path', () {
      for (var i = 0; i < RideStatus.happyPath.length - 1; i++) {
        expect(
          RideStatus.happyPath[i].canMoveTo(RideStatus.happyPath[i + 1]),
          isTrue,
          reason: '${RideStatus.happyPath[i]} -> ${RideStatus.happyPath[i + 1]}',
        );
      }
    });

    test('rejects skipping steps', () {
      expect(RideStatus.requested.canMoveTo(RideStatus.completed), isFalse);
      expect(RideStatus.searching.canMoveTo(RideStatus.inProgress), isFalse);
    });

    test('terminal states accept no transitions', () {
      for (final status in RideStatus.values.where((s) => s.isTerminal)) {
        for (final next in RideStatus.values) {
          expect(status.canMoveTo(next), isFalse);
        }
      }
    });

    test('can be cancelled before the ride starts', () {
      expect(RideStatus.searching.canMoveTo(RideStatus.cancelled), isTrue);
      expect(RideStatus.driverArriving.canMoveTo(RideStatus.cancelled), isTrue);
    });
  });
}
