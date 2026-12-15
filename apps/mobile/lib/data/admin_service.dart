import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../core/firebase_config.dart';
import 'firestore_ride_service.dart';

/// طلب اعتماد سائق كما يراه الأدمن.
class DriverApplication {
  const DriverApplication({
    required this.id,
    required this.name,
    required this.phone,
    required this.email,
    required this.vehicleModel,
    required this.plate,
    required this.licenseNumber,
    required this.nationalId,
    required this.status,
    this.licensePhotoUrl,
    this.carPhotoUrl,
    this.submittedAt,
  });

  final String id;
  final String name;
  final String phone;
  final String email;
  final String vehicleModel;
  final String plate;
  final String licenseNumber;
  final String nationalId;
  final String status;
  final String? licensePhotoUrl;
  final String? carPhotoUrl;
  final DateTime? submittedAt;

  bool get hasBothPhotos =>
      (licensePhotoUrl?.isNotEmpty ?? false) &&
      (carPhotoUrl?.isNotEmpty ?? false);

  factory DriverApplication.fromDoc(
      DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data() ?? const <String, dynamic>{};
    return DriverApplication(
      id: doc.id,
      name: (data['name'] as String?) ?? '',
      phone: (data['phone'] as String?) ?? '',
      email: (data['email'] as String?) ?? '',
      vehicleModel: (data['vehicleModel'] as String?) ?? '',
      plate: (data['plate'] as String?) ?? '',
      licenseNumber: (data['licenseNumber'] as String?) ?? '',
      nationalId: (data['nationalId'] as String?) ?? '',
      status: (data['status'] as String?) ?? 'pending',
      licensePhotoUrl: data['licensePhotoUrl'] as String?,
      carPhotoUrl: data['carPhotoUrl'] as String?,
      submittedAt: (data['updatedAt'] as Timestamp?)?.toDate(),
    );
  }
}

/// عمليات لوحة الإدارة: اعتماد السائقين ومتابعة الرحلات.
/// الحماية الحقيقية في قواعد Firestore: تعديل حالة السائق وحقول الإدارة
/// مسموح للأدمن فقط.
class AdminService {
  AdminService({FirebaseFirestore? firestore, FirebaseAuth? auth})
      : _db = firestore ?? FirebaseFirestore.instance,
        _auth = auth ?? FirebaseAuth.instance;

  final FirebaseFirestore _db;
  final FirebaseAuth _auth;

  String? get uid => _auth.currentUser?.uid;

  /// هل الحساب الحالي أدمن؟ الدور مخزّن في مستند المستخدم، والقواعد تمنع
  /// المستخدم من تغيير دوره بنفسه.
  Stream<bool> watchIsAdmin() {
    final id = uid;
    if (id == null) return Stream.value(false);
    return _db
        .collection(FirebaseConfig.usersCollection)
        .doc(id)
        .snapshots()
        .map((doc) => doc.data()?['role'] == 'admin');
  }

  /// طلبات السائقين المنتظرة للاعتماد.
  Stream<List<DriverApplication>> watchPendingDrivers() {
    return _db
        .collection(FirebaseConfig.driversCollection)
        .where('status', isEqualTo: 'pending')
        .limit(50)
        .snapshots()
        .map((snapshot) {
      final list = snapshot.docs.map(DriverApplication.fromDoc).toList()
        ..sort((a, b) => (b.submittedAt ?? DateTime(2000))
            .compareTo(a.submittedAt ?? DateTime(2000)));
      return list;
    });
  }

  /// اعتماد أو رفض سائق، مع تسجيل من قرر ومتى.
  Future<void> decideDriver({
    required String driverId,
    required bool approve,
    String? note,
  }) async {
    final admin = uid;
    if (admin == null) throw StateError('يلزم تسجيل الدخول');
    await _db
        .collection(FirebaseConfig.driversCollection)
        .doc(driverId)
        .set({
      'status': approve ? 'approved' : 'rejected',
      'decisionBy': admin,
      'decisionAt': FieldValue.serverTimestamp(),
      if (note != null && note.isNotEmpty) 'decisionNote': note,
    }, SetOptions(merge: true));
  }

  /// الرحلات الجارية الآن.
  Stream<List<LiveRide>> watchLiveRides() {
    return _db
        .collection(FirebaseConfig.ridesCollection)
        .where('status', whereIn: [
          'searching',
          'offered',
          'assigned',
          'driverArriving',
          'inProgress',
        ])
        .limit(50)
        .snapshots()
        .map((snapshot) {
      final rides = snapshot.docs.map(LiveRide.fromDoc).toList()
        ..sort((a, b) => (b.createdAt ?? DateTime(2000))
            .compareTo(a.createdAt ?? DateTime(2000)));
      return rides;
    });
  }
}
