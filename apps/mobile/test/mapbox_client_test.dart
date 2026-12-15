import 'package:flutter_test/flutter_test.dart';
import 'package:smart_ride/data/mapbox_client.dart';

void main() {
  group('MapboxClient.parseGeocoding', () {
    test('reads name, address and coordinates from a feature', () {
      final results = MapboxClient.parseGeocoding({
        'features': [
          {
            'text': 'المعادي',
            'place_name': 'المعادي، القاهرة، مصر',
            'center': [31.25, 29.96],
          },
        ],
      });

      expect(results, hasLength(1));
      expect(results.first.name, 'المعادي');
      expect(results.first.address, 'المعادي، القاهرة، مصر');
      expect(results.first.point.latitude, closeTo(29.96, 0.0001));
      expect(results.first.point.longitude, closeTo(31.25, 0.0001));
    });

    test('returns an empty list when there are no features', () {
      expect(MapboxClient.parseGeocoding({'features': []}), isEmpty);
    });
  });

  group('MapboxClient.parseDirections', () {
    test('reads the route line, distance and duration', () {
      final route = MapboxClient.parseDirections({
        'routes': [
          {
            'distance': 4200.0,
            'duration': 720.0,
            'geometry': {
              'coordinates': [
                [31.2357, 30.0444],
                [31.2400, 30.0500],
                [31.2497, 30.0626],
              ],
            },
          },
        ],
      });

      expect(route.distanceKm, closeTo(4.2, 0.001));
      expect(route.durationMinutes, 12);
      expect(route.points, hasLength(3));
      expect(route.points.first.latitude, closeTo(30.0444, 0.0001));
      expect(route.points.first.longitude, closeTo(31.2357, 0.0001));
    });

    test('throws when no route came back', () {
      expect(
        () => MapboxClient.parseDirections({'routes': []}),
        throwsA(isA<MapboxException>()),
      );
    });
  });
}
