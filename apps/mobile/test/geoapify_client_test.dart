import 'package:flutter_test/flutter_test.dart';
import 'package:latlong2/latlong.dart';
import 'package:smart_ride/data/composite_map_service.dart';
import 'package:smart_ride/data/geoapify_client.dart';
import 'package:smart_ride/models/place.dart';

void main() {
  group('GeoapifyClient.parseSearch', () {
    test('reads POI name, formatted address and coordinates', () {
      final results = GeoapifyClient.parseSearch({
        'type': 'FeatureCollection',
        'features': [
          {
            'type': 'Feature',
            'properties': {
              'name': 'كشري التحرير',
              'result_type': 'amenity',
              'formatted': 'كشري التحرير, شارع وصفى, الجيزة, مصر',
            },
            'geometry': {
              'type': 'Point',
              'coordinates': [31.2, 30.01],
            },
          },
        ],
      });

      expect(results, hasLength(1));
      expect(results.first.name, 'كشري التحرير');
      expect(results.first.address, contains('الجيزة'));
      expect(results.first.point.latitude, closeTo(30.01, 0.0001));
      expect(results.first.point.longitude, closeTo(31.2, 0.0001));
    });

    test('skips features without coordinates or name', () {
      final results = GeoapifyClient.parseSearch({
        'features': [
          {
            'properties': {'name': 'بلا إحداثيات'},
            'geometry': {'coordinates': <double>[]},
          },
          {
            'properties': {'name': ''},
            'geometry': {
              'coordinates': [31.0, 30.0],
            },
          },
        ],
      });
      expect(results, isEmpty);
    });
  });

  group('CompositeMapService.mergePlaces', () {
    const poi = PlaceSuggestion(
      name: 'كشري التحرير',
      address: 'شارع وصفى، الجيزة',
      point: LatLng(30.01, 31.2),
    );
    const streetSameSpot = PlaceSuggestion(
      name: 'شارع التحرير',
      address: 'المرج، القاهرة',
      point: LatLng(30.0101, 31.2001),
    );
    const farStreet = PlaceSuggestion(
      name: 'شارع التحرير',
      address: 'المنصورة',
      point: LatLng(31.04, 31.38),
    );

    test('puts POI hits before address results', () {
      final merged = CompositeMapService.mergePlaces(
        poiResults: const [poi],
        addressResults: const [farStreet],
      );
      expect(merged, hasLength(2));
      expect(merged.first.name, 'كشري التحرير');
      expect(merged.last.name, 'شارع التحرير');
    });

    test('drops an address result sitting on top of a POI hit', () {
      final merged = CompositeMapService.mergePlaces(
        poiResults: const [poi],
        addressResults: const [streetSameSpot],
      );
      expect(merged, hasLength(1));
      expect(merged.single.name, 'كشري التحرير');
    });

    test('drops a duplicate name even when far away', () {
      final merged = CompositeMapService.mergePlaces(
        poiResults: const [poi],
        addressResults: const [
          PlaceSuggestion(
            name: 'كشرى التحرير',
            address: 'نسخة أخرى',
            point: LatLng(31.5, 31.9),
          ),
        ],
      );
      expect(merged, hasLength(1));
    });

    test('respects the result limit', () {
      final merged = CompositeMapService.mergePlaces(
        poiResults: List<PlaceSuggestion>.generate(
          4,
          (i) => PlaceSuggestion(
            name: 'مكان $i',
            address: '',
            point: LatLng(30.0 + i * 0.01, 31.0),
          ),
        ),
        addressResults: List<PlaceSuggestion>.generate(
          4,
          (i) => PlaceSuggestion(
            name: 'شارع $i',
            address: '',
            point: LatLng(31.0 + i * 0.01, 31.0),
          ),
        ),
        limit: 6,
      );
      expect(merged, hasLength(6));
      expect(merged.first.name, 'مكان 0');
    });
  });
}
