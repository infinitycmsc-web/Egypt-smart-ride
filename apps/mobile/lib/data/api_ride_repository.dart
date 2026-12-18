import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/driver_profile.dart';
import '../models/place.dart';
import '../models/ride.dart';
import '../models/trip_quote.dart';
import 'ride_repository.dart';

/// طبقة بيانات تستخدم الخدمة لحساب السعر على الخادم، وترجع إلى
/// النسخة المحلية إن لم تكن الخدمة متاحة، حتى لا تتعطل الرحلة.
class ApiRideRepository implements RideRepository {
  ApiRideRepository({
    required RideRepository fallback,
    required String baseUrl,
    http.Client? client,
  })  : _fallback = fallback,
        _baseUrl = baseUrl.endsWith('/')
            ? baseUrl.substring(0, baseUrl.length - 1)
            : baseUrl,
        _client = client ?? http.Client();

  final RideRepository _fallback;
  final String _baseUrl;
  final http.Client _client;

  @override
  Future<TripQuote> quote({
    required Place pickup,
    required Place dropoff,
    required double distanceKm,
    required int durationMinutes,
  }) async {
    try {
      final response = await _client.post(
        Uri.parse('$_baseUrl/pricing/quote'),
        headers: const {'content-type': 'application/json'},
        body: jsonEncode({
          'distanceKm': distanceKm,
          'durationMinutes': durationMinutes,
        }),
      );
      if (response.statusCode != 200) {
        throw Exception('quote failed (${response.statusCode})');
      }
      return parseQuote(jsonDecode(response.body) as Map<String, dynamic>);
    } catch (_) {
      return _fallback.quote(
        pickup: pickup,
        dropoff: dropoff,
        distanceKm: distanceKm,
        durationMinutes: durationMinutes,
      );
    }
  }

  static TripQuote parseQuote(Map<String, dynamic> json) {
    final tariff = (json['tariff'] as Map?) ?? const <String, dynamic>{};
    return TripQuote(
      distanceKm: ((json['distanceKm'] as num?) ?? 0).toDouble(),
      durationMinutes: ((json['durationMinutes'] as num?) ?? 0).round(),
      fareEgp: (json['fareEgp'] as num?) ?? 0,
      minimumFareEgp: (tariff['minimumFareEgp'] as num?) ?? 0,
    );
  }

  @override
  Future<Ride> requestRide({
    required Place pickup,
    required Place dropoff,
    required TripQuote quote,
    String service = 'ride',
    Map<String, dynamic>? parcel,
    String? deliveryCode,
  }) =>
      _fallback.requestRide(
        pickup: pickup,
        dropoff: dropoff,
        quote: quote,
        service: service,
        parcel: parcel,
        deliveryCode: deliveryCode,
      );

  @override
  Future<List<Ride>> history() => _fallback.history();

  @override
  Future<DriverProfile?> currentDriver() => _fallback.currentDriver();
}
