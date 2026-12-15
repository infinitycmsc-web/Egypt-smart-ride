import 'package:flutter_test/flutter_test.dart';
import 'package:latlong2/latlong.dart';
import 'package:smart_ride/data/mapbox_client.dart';

void main() {
  group('MapboxClient Search Box', () {
    test('reads suggestions with real place names and addresses', () {
      final suggestions = MapboxClient.parseSuggestBox({
        'suggestions': [
          {
            'name': 'مول مصر',
            'mapbox_id': 'id-mall',
            'feature_type': 'poi',
            'place_formatted': 'طريق القاهرة الإسكندرية الصحراوي، الجيزة، مصر',
          },
          {
            'name': 'كشري التحرير',
            'mapbox_id': 'id-koshary',
            'place_formatted': 'شارع طلعت حرب، القاهرة، مصر',
          },
          {'name': '', 'mapbox_id': 'id-empty'},
        ],
      });

      expect(suggestions, hasLength(2));
      expect(suggestions.first.name, 'مول مصر');
      expect(suggestions.first.id, 'id-mall');
      expect(suggestions.first.address, contains('الجيزة'));
    });

    test('reads coordinates keyed by mapbox id', () {
      final points = MapboxClient.parseRetrieveBox({
        'features': [
          {
            'type': 'Feature',
            'geometry': {
              'type': 'Point',
              'coordinates': [31.0146, 30.0066],
            },
            'properties': {'mapbox_id': 'id-mall', 'name': 'مول مصر'},
          },
        ],
      });

      expect(points['id-mall']!.latitude, closeTo(30.0066, 0.0001));
      expect(points['id-mall']!.longitude, closeTo(31.0146, 0.0001));
    });

    test('merges suggestions with coordinates and drops the rest', () {
      final merged = MapboxClient.mergeSuggestions(
        const [
          SearchBoxSuggestion(id: 'a', name: 'مكان', address: 'عنوان'),
          SearchBoxSuggestion(id: 'b', name: 'بلا إحداثيات', address: ''),
        ],
        {'a': const LatLng(30.0, 31.0)},
      );

      expect(merged, hasLength(1));
      expect(merged.first.name, 'مكان');
      expect(merged.first.point.latitude, 30.0);
    });
  });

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
