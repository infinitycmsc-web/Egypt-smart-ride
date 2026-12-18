import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../core/firebase_config.dart';
import '../models/driver_profile.dart';
import '../models/place.dart';
import '../models/ride.dart';
import '../models/ride_status.dart';
import '../models/trip_quote.dart';
import 'ride_repository.dart';

/// تحويل النقاط بين الكود و Firestore.
Map<String, dynamic> placeToMap(Place place) => {
      'label': place.label,
      'lat': place.lat,
      'lng': place.lng,
    };

Place placeFromMap(Object? value) {
  final map = (value as Map<Object?, Object?>?) ?? const {};
  return Place(
    label: (map['label'] as String?) ?? '',
    lat: ((map['lat'] as num?) ?? 0).toDouble(),
    lng: ((map['lng'] as num?) ?? 0).toDouble(),
  );
}

RideStatus rideStatusFromName(Object? value) {
  final raw = value as String?;
  return RideStatus.values.firstWhere(
    (status) => status.name == raw,
    orElse: () => RideStatus.requested,
  );
}

/// الرحلات الحقيقية في Firestore، مع رجوع للطبقة التجريبية عند أي فشل
/// حتى لا تتعطل الشاشة على المستخدم.
class FirestoreRideRepository implements RideRepository {
  FirestoreRideRepository({
    required RideRepository fallback,
    FirebaseFirestore? firestore,
    FirebaseAuth? auth,
  })  : _fallback = fallback,
        _db = firestore ?? FirebaseFirestore.instance,
        _auth = auth ?? FirebaseAuth.instance;

  final RideRepository _fallback;
  final FirebaseFirestore _db;
  final FirebaseAuth _auth;

  String? get _uid => _auth.currentUser?.uid;

  @override
  Future<TripQuote> quote({
    required Place pickup,
    required Place dropoff,
    required double distanceKm,
    required int durationMinutes,
  }) =>
      _fallback.quote(
        pickup: pickup,
        dropoff: dropoff,
        distanceKm: distanceKm,
        durationMinutes: durationMinutes,
      );

  @override
  Future<Ride> requestRide({
    required Place pickup,
    required Place dropoff,
    required TripQuote quote,
    String service = 'ride',
    Map<String, dynamic>? parcel,
    String? deliveryCode,
  }) async {
    final uid = _uid;
    if (uid == null) {
      return _fallback.requestRide(
        pickup: pickup,
        dropoff: dropoff,
        quote: quote,
      );
    }

    final now = DateTime.now();
    final reference = _db.collection(FirebaseConfig.ridesCollection).doc();
    final parcelKind = parcel?['kind'] as String?;
    final parcelSize = parcel?['size'] as String?;
    final data = <String, dynamic>{
      'riderId': uid,
      'driverId': null,
      'pickup': placeToMap(pickup),
      'dropoff': placeToMap(dropoff),
      'status': RideStatus.searching.name,
      'distanceKm': quote.distanceKm,
      'durationMinutes': quote.durationMinutes,
      'fareEgp': quote.fareEgp,
      'minimumFareEgp': quote.minimumFareEgp,
      'service': service,
      if (parcelKind != null) 'parcelKind': parcelKind,
      if (parcelSize != null) 'parcelSize': parcelSize,
      'createdAt': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
      'statusHistory': [
        {
          'status': RideStatus.requested.name,
          'actor': uid,
          'at': now.toIso8601String(),
        },
        {
          'status': RideStatus.searching.name,
          'actor': uid,
          'at': now.toIso8601String(),
        },
      ],
    };

    // مستند الرحلة اللي أي حد داخل يقدر يشوفه (وقت البحث) فيه بيانات التوصيل
    // بس. اسم ورقم المستلم والملاحظات وكود التسليم في مستندين منفصلين تحت
    // private: التفاصيل يقراها الراكب والسائق المسند، والكود يقراه الراكب وحده
    // والسائق بيتحقق منه من غير ما يشوفه.
    final batch = _db.batch();
    batch.set(reference, data);
    if (parcel != null) {
      batch.set(reference.collection('private').doc('details'), {
        'recipientName': parcel['recipientName'],
        'recipientPhone': parcel['recipientPhone'],
        'notes': parcel['notes'] ?? '',
      });
    }
    if (deliveryCode != null) {
      batch.set(reference.collection('private').doc('code'), {
        'code': deliveryCode,
        'verified': false,
        'createdAt': FieldValue.serverTimestamp(),
      });
    }
    await batch.commit();

    return Ride(
      id: reference.id,
      pickup: pickup,
      dropoff: dropoff,
      status: RideStatus.searching,
      quote: quote,
      requestedAt: now,
    );
  }

  @override
  Future<List<Ride>> history() async {
    final uid = _uid;
    if (uid == null) return _fallback.history();
    try {
      // حقل واحد فقط في الاستعلام، والترتيب في الكود، فلا نحتاج فهرسا مركبا.
      final snapshot = await _db
          .collection(FirebaseConfig.ridesCollection)
          .where('riderId', isEqualTo: uid)
          .limit(20)
          .get();
      final rides = snapshot.docs.map(_rideFromDoc).toList()
        ..sort((a, b) => (b.requestedAt ?? DateTime(2000))
            .compareTo(a.requestedAt ?? DateTime(2000)));
      return rides;
    } catch (_) {
      return _fallback.history();
    }
  }

  @override
  Future<DriverProfile?> currentDriver() async {
    final uid = _uid;
    if (uid == null) return _fallback.currentDriver();
    try {
      final snapshot = await _db
          .collection(FirebaseConfig.ridesCollection)
          .where('riderId', isEqualTo: uid)
          .limit(10)
          .get();
      final active = snapshot.docs
          .map(_rideFromDoc)
          .where((ride) =>
              ride.status == RideStatus.assigned ||
              ride.status == RideStatus.driverArriving ||
              ride.status == RideStatus.inProgress)
          .toList();
      if (active.isEmpty) return null;
      final driverId = snapshot.docs
          .firstWhere((doc) => doc.id == active.first.id)
          .data()['driverId'] as String?;
      if (driverId == null) return null;
      final driverDoc = await _db
          .collection(FirebaseConfig.driversCollection)
          .doc(driverId)
          .get();
      final data = driverDoc.data();
      if (data == null) return null;
      return DriverProfile(
        id: driverId,
        name: (data['name'] as String?) ?? 'سائق',
        rating: ((data['rating'] as num?) ?? 5).toDouble(),
        vehicleModel: (data['vehicleModel'] as String?) ?? '',
        plate: (data['plate'] as String?) ?? '',
        isApproved: (data['status'] as String?) == 'approved',
        isOnline: (data['isOnline'] as bool?) ?? false,
      );
    } catch (_) {
      return _fallback.currentDriver();
    }
  }

  Ride _rideFromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data() ?? const <String, dynamic>{};
    return Ride(
      id: doc.id,
      pickup: placeFromMap(data['pickup']),
      dropoff: placeFromMap(data['dropoff']),
      status: rideStatusFromName(data['status']),
      quote: TripQuote(
        distanceKm: ((data['distanceKm'] as num?) ?? 0).toDouble(),
        durationMinutes: ((data['durationMinutes'] as num?) ?? 0).toInt(),
        fareEgp: (data['fareEgp'] as num?) ?? 0,
        minimumFareEgp: (data['minimumFareEgp'] as num?) ?? 0,
      ),
      requestedAt: (data['createdAt'] as Timestamp?)?.toDate(),
    );
  }
}
