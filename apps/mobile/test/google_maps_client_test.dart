import 'package:flutter_test/flutter_test.dart';
import 'package:latlong2/latlong.dart';
import 'package:smart_ride/core/map_config.dart';
import 'package:smart_ride/data/google_maps_client.dart';
import 'package:smart_ride/data/map_service.dart';
import 'package:smart_ride/data/polyline_codec.dart';

void main() {
  group('decodePolyline', () {
    test('decodes the reference polyline', () {
      final points = decodePolyline('_p~iF~ps|U_ulLnnqC_mqNvxq`@');
      expect(points, hasLength(3));
      expect(points[0].latitude, closeTo(38.5, 0.0001));
      expect(points[0].longitude, closeTo(-120.2, 0.0001));
      expect(points[2].latitude, closeTo(43.252, 0.0001));
      expect(points[2].longitude, closeTo(-126.453, 0.0001));
    });

    test('returns an empty list for empty input', () {
      expect(decodePolyline(''), isEmpty);
    });
  });

  group('GoogleMapsClient.parsePlaceSearch', () {
    test('reads name, address and coordinates', () {
      final results = GoogleMapsClient.parsePlaceSearch({
        'places': [
          {
            'displayName': {'text': 'مول مصر'},
            'formattedAddress': 'طريق القاهرة الإسكندرية الصحراوي، الجيزة، مصر',
            'location': {'latitude': 30.0066, 'longitude': 31.0146},
          },
        ],
      });

      expect(results, hasLength(1));
      expect(results.first.name, 'مول مصر');
      expect(results.first.address, contains('الجيزة'));
      expect(results.first.point.latitude, closeTo(30.0066, 0.0001));
      expect(results.first.point.longitude, closeTo(31.0146, 0.0001));
    });

    test('returns an empty list when Google finds nothing', () {
      expect(GoogleMapsClient.parsePlaceSearch({}), isEmpty);
    });
  });

  group('GoogleMapsClient.parseDirections', () {
    test('reads distance, duration and the route line', () {
      final route = GoogleMapsClient.parseDirections({
        'status': 'OK',
        'routes': [
          {
            'overview_polyline': {'points': '_p~iF~ps|U_ulLnnqC_mqNvxq`@'},
            'legs': [
              {
                'distance': {'value': 4960},
                'duration': {'value': 1510},
              },
            ],
          },
        ],
      });

      expect(route.distanceKm, closeTo(4.96, 0.001));
      expect(route.durationMinutes, 25);
      expect(route.points, hasLength(3));
    });

    test('falls back to a straight line when the polyline is missing', () {
      final route = GoogleMapsClient.parseDirections(
        {
          'status': 'OK',
          'routes': [
            {
              'legs': [
                {
                  'distance': {'value': 1000},
                  'duration': {'value': 60},
                },
              ],
            },
          ],
        },
        fallbackFrom: const LatLng(30.0444, 31.2357),
        fallbackTo: const LatLng(30.0626, 31.2497),
      );

      expect(route.points, hasLength(2));
    });

    test('throws a readable error when Google refuses the request', () {
      expect(
        () => GoogleMapsClient.parseDirections({
          'status': 'REQUEST_DENIED',
          'routes': [],
        }),
        throwsA(isA<MapServiceException>()),
      );
    });
  });

  group('GoogleMapsClient.parseReverseGeocode', () {
    test('reads the formatted address', () {
      expect(
        GoogleMapsClient.parseReverseGeocode({
          'status': 'OK',
          'results': [
            {'formatted_address': 'شارع 9، المعادي، القاهرة، مصر'},
          ],
        }),
        'شارع 9، المعادي، القاهرة، مصر',
      );
    });

    test('returns null when there is no result', () {
      expect(GoogleMapsClient.parseReverseGeocode({'results': []}), isNull);
    });
  });

  group('MapConfig', () {
    test('uses Mapbox when no Google key was injected at build time', () {
      expect(MapConfig.hasGoogleKey, isFalse);
      expect(MapConfig.provider, MapProvider.mapbox);
    });
  });
}
