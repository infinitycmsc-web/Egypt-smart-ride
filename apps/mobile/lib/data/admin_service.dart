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
    this.licensePhoto,
    this.carPhoto,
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
  /// الصور بتوصل من المستند الخاص (drivers/{uid}/private/info) كـBase64،
  /// مافيش أي رابط عام للصورة.
  final String? licensePhoto;
  final String? carPhoto;
  final DateTime? submittedAt;

  bool get hasBothPhotos =>
      (licensePhoto?.isNotEmpty ?? false) && (carPhoto?.isNotEmpty ?? false);

  factory DriverApplication.fromDoc(
    DocumentSnapshot<Map<String, dynamic>> doc, {
    Map<String, dynamic>? privateData,
    String? licensePhoto,
    String? carPhoto,
  }) {
    final data = doc.data() ?? const <String, dynamic>{};
    return DriverApplication(
      id: doc.id,
      name: (data['name'] as String?) ?? '',
      phone: (data['phone'] as String?) ?? '',
      email: (data['email'] as String?) ?? '',
      vehicleModel: (data['vehicleModel'] as String?) ?? '',
      plate: (data['plate'] as String?) ?? '',
      licenseNumber: (privateData?['licenseNumber'] as String?) ?? '',
      nationalId: (privateData?['nationalId'] as String?) ?? '',
      status: (data['status'] as String?) ?? 'pending',
      licensePhoto: licensePhoto,
      carPhoto: carPhoto,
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
        .asyncMap((snapshot) async {
      final list = <DriverApplication>[];
      for (final doc in snapshot.docs) {
        Map<String, dynamic>? privateData;
        String? licensePhoto;
        String? carPhoto;
        try {
          final results = await Future.wait([
            doc.reference.collection('private').doc('info').get(),
            doc.reference.collection('private').doc('license').get(),
            doc.reference.collection('private').doc('car').get(),
          ]);
          privateData = results[0].data();
          licensePhoto = results[1].data()?['photo'] as String?;
          carPhoto = results[2].data()?['photo'] as String?;
        } catch (_) {}
        list.add(DriverApplication.fromDoc(
          doc,
          privateData: privateData,
          licensePhoto: licensePhoto,
          carPhoto: carPhoto,
        ));
      }
      list.sort((a, b) => (b.submittedAt ?? DateTime(2000))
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
