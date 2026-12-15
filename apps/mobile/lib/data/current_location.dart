import 'package:geolocator/geolocator.dart';
import 'package:latlong2/latlong.dart';

import '../models/place.dart';

/// وسط القاهرة، يُستخدم عند رفض إذن الموقع أو تعذّر قراءته.
const Place cairoCenter = Place(label: 'وسط القاهرة', lat: 30.0444, lng: 31.2357);

/// موقع المستخدم الحالي كنقطة انطلاق. يرجع null إذا لم يُسمح بالموقع.
Future<Place?> currentPlace() async {
  try {
    if (!await Geolocator.isLocationServiceEnabled()) {
      return null;
    }
    var permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }
    if (permission == LocationPermission.denied ||
        permission == LocationPermission.deniedForever) {
      return null;
    }
    final position = await Geolocator.getCurrentPosition();
    return Place(
      label: 'موقعي الحالي',
      lat: position.latitude,
      lng: position.longitude,
    );
  } catch (_) {
    return null;
  }
}

/// اختصار للاستخدام في الاختبارات والشاشات.
LatLng pointOf(Place place) => LatLng(place.lat, place.lng);
