import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/trip_quote.dart';

/// تعريفة الطلبات: بتُقرأ من مستند `settings/tariff` في Firestore،
/// فالإدارة تقدر تغيّر سعر الرحلة أو الطرد من غير ما نغيّر كود ولا نطلع بناء.
/// لو المستند مش موجود أو القراءة فشلت، بنستخدم القيم الافتراضية دي.
class TariffService {
  TariffService({FirebaseFirestore? firestore})
      : _db = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _db;

  static const num defaultRidePerKm = 7.5;
  static const num defaultRideMinimum = 25;
  static const num defaultParcelPerKm = 9;
  static const num defaultParcelMinimum = 35;
  static const num defaultParcelBase = 10;

  Map<String, num>? _cache;
  DateTime? _cachedAt;

  Future<Map<String, num>> load() async {
    final cached = _cache;
    final at = _cachedAt;
    if (cached != null &&
        at != null &&
        DateTime.now().difference(at).inMinutes < 2) {
      return cached;
    }
    final values = <String, num>{
      'ridePerKm': defaultRidePerKm,
      'rideMinimum': defaultRideMinimum,
      'parcelPerKm': defaultParcelPerKm,
      'parcelMinimum': defaultParcelMinimum,
      'parcelBase': defaultParcelBase,
    };
    try {
      final doc = await _db.collection('settings').doc('tariff').get();
      final data = doc.data();
      if (data != null) {
        for (final key in values.keys.toList()) {
          final value = data[key];
          if (value is num) values[key] = value;
        }
      }
    } catch (_) {
      // بنكمل بالقيم الافتراضية.
    }
    _cache = values;
    _cachedAt = DateTime.now();
    return values;
  }

  /// سعر توصيل طرد: أجرة أساسية + سعر الكيلو، مع حد أدنى.
  Future<TripQuote> quoteParcel({
    required double distanceKm,
    required int durationMinutes,
  }) async {
    final tariff = await load();
    final perKm = tariff['parcelPerKm'] ?? defaultParcelPerKm;
    final minimum = tariff['parcelMinimum'] ?? defaultParcelMinimum;
    final base = tariff['parcelBase'] ?? defaultParcelBase;
    final raw = base + perKm * distanceKm;
    final fare = raw < minimum ? minimum : raw;
    return TripQuote(
      distanceKm: distanceKm,
      durationMinutes: durationMinutes,
      fareEgp: fare.round(),
      minimumFareEgp: minimum,
    );
  }
}
