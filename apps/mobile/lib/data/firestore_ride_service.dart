import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';

import '../core/firebase_config.dart';
import '../models/place.dart';
import '../models/ride_status.dart';
import 'firestore_ride_repository.dart';

/// رحلة كما هي في Firestore، للقراءة الحية على الجهازين.
class LiveRide {
  const LiveRide({
    required this.id,
    required this.riderId,
    required this.driverId,
    required this.pickup,
    required this.dropoff,
    required this.status,
    required this.fareEgp,
    required this.distanceKm,
    required this.durationMinutes,
    this.driverName,
    this.vehicleModel,
    this.plate,
    this.createdAt,
    this.service = 'ride',
    this.parcelKind,
    this.parcelSize,
  });

  final String id;
  final String riderId;
  final String? driverId;
  final Place pickup;
  final Place dropoff;
  final RideStatus status;
  final num fareEgp;
  final double distanceKm;
  final int durationMinutes;
  final String? driverName;
  final String? vehicleModel;
  final String? plate;
  final DateTime? createdAt;
  final String service;

  /// نوع الطرد وحجمه: بيانات توصيل عادية، مش بيانات المستلم.
  final String? parcelKind;
  final String? parcelSize;

  bool get isParcel => service == 'parcel';

  bool get isActive => !status.isTerminal;

  factory LiveRide.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data() ?? const <String, dynamic>{};
    return LiveRide(
      id: doc.id,
      riderId: (data['riderId'] as String?) ?? '',
      driverId: data['driverId'] as String?,
      pickup: placeFromMap(data['pickup']),
      dropoff: placeFromMap(data['dropoff']),
      status: rideStatusFromName(data['status']),
      fareEgp: (data['fareEgp'] as num?) ?? 0,
      distanceKm: ((data['distanceKm'] as num?) ?? 0).toDouble(),
      durationMinutes: ((data['durationMinutes'] as num?) ?? 0).toInt(),
      driverName: data['driverName'] as String?,
      vehicleModel: data['vehicleModel'] as String?,
      plate: data['plate'] as String?,
      createdAt: (data['createdAt'] as Timestamp?)?.toDate(),
      service: (data['service'] as String?) ?? 'ride',
      parcelKind: data['parcelKind'] as String?,
      parcelSize: data['parcelSize'] as String?,
    );
  }
}

/// كل عمليات الرحلات الحية: طلب، عرض سعر من السائق، قبول، ثم خطوات الرحلة.
/// كل انتقال في الحالة يكتب من نفّذه ووقته داخل statusHistory.
class FirestoreRideService {
  FirestoreRideService({FirebaseFirestore? firestore, FirebaseAuth? auth})
      : _injectedDb = firestore,
        _injectedAuth = auth;

  final FirebaseFirestore? _injectedDb;
  final FirebaseAuth? _injectedAuth;

  /// لو Firebase مش متهيأ (وضع العرض التجريبي أو التيستات) الخدمة تفضل موجودة
  /// وترجع فاضي بدل ما ترمي استثناء يكسر الشاشة أول ما تتبني.
  bool get _ready {
    if (_injectedDb != null) return true;
    try {
      Firebase.app();
      return true;
    } catch (_) {
      return false;
    }
  }

  FirebaseFirestore get _db => _injectedDb ?? FirebaseFirestore.instance;
  FirebaseAuth get _auth => _injectedAuth ?? FirebaseAuth.instance;

  String? get uid => _ready ? _auth.currentUser?.uid : null;

  CollectionReference<Map<String, dynamic>> get _rides =>
      _db.collection(FirebaseConfig.ridesCollection);

  /// تفاصيل الطرد الخاصة (اسم المستلم ورقمه والملاحظات): القواعد بتسمح
  /// للراكب صاحب الطلب والسائق المسند بس بقراءتها.
  Stream<Map<String, dynamic>?> watchParcelDetails(String rideId) {
    if (!_ready) return Stream.value(null);
    return _db
        .collection(FirebaseConfig.ridesCollection)
        .doc(rideId)
        .collection('private')
        .doc('details')
        .snapshots()
        .map((doc) => doc.data());
  }

  /// السائق يتحقق من كود التسليم من غير ما يشوفه: القواعد بتقارن الكود اللي
  /// بيبعته بالكود المخزن، وأي كود غلط بيترفض من السيرفر نفسه.
  /// بترجع false لو الكود غلط، وترمي أي خطأ تاني.
  Future<bool> verifyDeliveryCode({
    required String rideId,
    required String code,
  }) async {
    final id = uid;
    if (id == null) throw StateError('يلزم تسجيل الدخول');
    try {
      await _db
          .collection(FirebaseConfig.ridesCollection)
          .doc(rideId)
          .collection('private')
          .doc('code')
          .set(<String, dynamic>{
        'code': code,
        'verified': true,
        'verifiedAt': FieldValue.serverTimestamp(),
        'verifiedBy': id,
      }, SetOptions(merge: true));
      return true;
    } on FirebaseException catch (error) {
      if (error.code == 'permission-denied') return false;
      rethrow;
    }
  }

  /// طلبات مفتوحة يراها السائق.
  Stream<List<LiveRide>> watchOpenRides() {
    if (!_ready) return Stream.value(const <LiveRide>[]);
    // استعلام على حقل واحد حتى لا نحتاج فهرسا مركبا، والترتيب في الكود.
    return _rides
        .where('status', whereIn: [
          RideStatus.searching.name,
          RideStatus.offered.name,
        ])
        .limit(30)
        .snapshots()
        .map((snapshot) {
      final rides = snapshot.docs.map(LiveRide.fromDoc).toList()
        ..sort((a, b) => (b.createdAt ?? DateTime(2000))
            .compareTo(a.createdAt ?? DateTime(2000)));
      return rides;
    });
  }

  /// الرحلة النشطة الحالية للراكب أو للسائق.
  Stream<LiveRide?> watchActiveRide({required bool asDriver}) {
    final id = uid;
    if (id == null) return Stream.value(null);
    return _rides
        .where(asDriver ? 'driverId' : 'riderId', isEqualTo: id)
        .limit(10)
        .snapshots()
        .map((snapshot) {
      final active = snapshot.docs
          .map(LiveRide.fromDoc)
          .where((ride) => ride.isActive)
          .toList()
        ..sort((a, b) => (b.createdAt ?? DateTime(2000))
            .compareTo(a.createdAt ?? DateTime(2000)));
      return active.isEmpty ? null : active.first;
    });
  }

  Stream<LiveRide?> watchRide(String rideId) => !_ready
      ? Stream.value(null)
      : _rides
      .doc(rideId)
      .snapshots()
      .map((doc) => doc.exists ? LiveRide.fromDoc(doc) : null);

  /// عرض سعر من السائق على طلب مفتوح.
  Future<void> sendOffer({required String rideId, required num fareEgp}) async {
    final id = uid;
    if (id == null) throw StateError('يلزم تسجيل الدخول');
    final batch = _db.batch();
    final rideRef = _rides.doc(rideId);
    batch.set(
      rideRef.collection(FirebaseConfig.offersSubcollection).doc(id),
      {
        'driverId': id,
        'fareEgp': fareEgp,
        'status': 'pending',
        'createdAt': FieldValue.serverTimestamp(),
      },
    );
    batch.update(rideRef, {
      'status': RideStatus.offered.name,
      'updatedAt': FieldValue.serverTimestamp(),
      'statusHistory': FieldValue.arrayUnion([
        {
          'status': RideStatus.offered.name,
          'actor': id,
          'at': DateTime.now().toIso8601String(),
        }
      ]),
    });
    await batch.commit();
  }

  /// قبول الرحلة من السائق مع بياناته الظاهرة للراكب.
  Future<void> acceptRide({
    required String rideId,
    required String driverName,
    required String vehicleModel,
    required String plate,
  }) async {
    final id = uid;
    if (id == null) throw StateError('يلزم تسجيل الدخول');
    await _transition(
      rideId: rideId,
      next: RideStatus.assigned,
      actor: id,
      extra: {
        'driverId': id,
        'driverName': driverName,
        'vehicleModel': vehicleModel,
        'plate': plate,
      },
      guard: (current) =>
          current == RideStatus.searching || current == RideStatus.offered,
    );
  }

  /// أي انتقال آخر (بدء التحرك، الوصول، بدء الرحلة، الإنهاء، الإلغاء).
  Future<void> moveTo({
    required String rideId,
    required RideStatus next,
    String? actor,
  }) =>
      _transition(
        rideId: rideId,
        next: next,
        actor: actor ?? uid ?? '',
        extra: const {},
        guard: (current) => current.canMoveTo(next),
      );

  Future<void> _transition({
    required String rideId,
    required RideStatus next,
    required String actor,
    required Map<String, dynamic> extra,
    required bool Function(RideStatus current) guard,
  }) async {
    final rideRef = _rides.doc(rideId);
    await _db.runTransaction((transaction) async {
      final snapshot = await transaction.get(rideRef);
      final current = rideStatusFromName(snapshot.data()?['status']);
      if (!guard(current)) {
        throw StateError('انتقال غير مسموح: ${current.name} إلى ${next.name}');
      }
      transaction.update(rideRef, {
        ...extra,
        'status': next.name,
        'updatedAt': FieldValue.serverTimestamp(),
        'statusHistory': FieldValue.arrayUnion([
          {
            'status': next.name,
            'actor': actor,
            'at': DateTime.now().toIso8601String(),
          }
        ]),
      });
    });
  }


  /// رحلات السائق (المقبولة والمنتهية) لحساب الأرباح.
  Stream<List<LiveRide>> watchDriverRides() {
    final id = uid;
    if (id == null) return Stream.value(const <LiveRide>[]);
    return _rides
        .where('driverId', isEqualTo: id)
        .limit(50)
        .snapshots()
        .map((snapshot) {
      final rides = snapshot.docs.map(LiveRide.fromDoc).toList()
        ..sort((a, b) => (b.createdAt ?? DateTime(2000))
            .compareTo(a.createdAt ?? DateTime(2000)));
      return rides;
    });
  }


  /// رحلات الراكب السابقة والحالية.
  Stream<List<LiveRide>> watchRiderRides() {
    final id = uid;
    if (id == null) return Stream.value(const <LiveRide>[]);
    return _rides
        .where('riderId', isEqualTo: id)
        .limit(50)
        .snapshots()
        .map((snapshot) {
      final rides = snapshot.docs.map(LiveRide.fromDoc).toList()
        ..sort((a, b) => (b.createdAt ?? DateTime(2000))
            .compareTo(a.createdAt ?? DateTime(2000)));
      return rides;
    });
  }

  /// تسجيل المستخدم بدوره بعد أول دخول.
  Future<void> ensureUserProfile({
    required String role,
    String? name,
    String? phone,
  }) async {
    final id = uid;
    if (id == null) return;
    final userRef = _db.collection(FirebaseConfig.usersCollection).doc(id);
    final snapshot = await userRef.get();
    if (!snapshot.exists) {
      // أول مرة للحساب: نزوّد عدّاد المسجلين مرة واحدة.
      try {
        await _db.collection('stats').doc('totals').set(
          {'users': FieldValue.increment(1)},
          SetOptions(merge: true),
        );
      } catch (_) {}
      await userRef.set({
        'role': role,
        'name': name ?? '',
        'phone': phone ?? _auth.currentUser?.phoneNumber ?? '',
        'email': _auth.currentUser?.email ?? '',
        'createdAt': FieldValue.serverTimestamp(),
      });
    }
  }

  /// السائق يرفع مستنداته، وتظل حالته pending حتى موافقة الإدارة.
  Future<void> submitDriverDocuments({
    required String name,
    required String vehicleModel,
    required String plate,
    required String licenseNumber,
    required String nationalId,
  }) async {
    final id = uid;
    if (id == null) throw StateError('يلزم تسجيل الدخول');
    await _db.collection(FirebaseConfig.driversCollection).doc(id).set({
      'name': name,
      'vehicleModel': vehicleModel,
      'plate': plate,
      'phone': _auth.currentUser?.phoneNumber ?? '',
      'email': _auth.currentUser?.email ?? '',
      'status': 'pending',
      'isOnline': false,
      'rating': 5,
      'updatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
    // رقم الرخصة والرقم القومي بيتحفظوا في المستند الخاص فقط، مش العام.
    await _db
        .collection(FirebaseConfig.driversCollection)
        .doc(id)
        .collection('private')
        .doc('info')
        .set({
      'licenseNumber': licenseNumber,
      'nationalId': nationalId,
      'updatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }

  Stream<String?> watchDriverStatus() {
    final id = uid;
    if (id == null) return Stream.value(null);
    return _db
        .collection(FirebaseConfig.driversCollection)
        .doc(id)
        .snapshots()
        .map((doc) => doc.data()?['status'] as String?);
  }


  /// بيانات السائق المسجلة (الاسم، السيارة، اللوحة، الحالة).
  Stream<Map<String, dynamic>?> watchDriverProfile() {
    final id = uid;
    if (id == null) return Stream.value(null);
    return _db
        .collection(FirebaseConfig.driversCollection)
        .doc(id)
        .snapshots()
        .map((doc) => doc.data());
  }

  Future<Map<String, dynamic>?> driverProfile() async {
    final id = uid;
    if (id == null) return null;
    final doc =
        await _db.collection(FirebaseConfig.driversCollection).doc(id).get();
    return doc.data();
  }

  Future<void> setDriverOnline(bool online) async {
    final id = uid;
    if (id == null) return;
    await _db
        .collection(FirebaseConfig.driversCollection)
        .doc(id)
        .set({'isOnline': online, 'updatedAt': FieldValue.serverTimestamp()},
            SetOptions(merge: true));
  }
}
