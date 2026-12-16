import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

/// صور مستندات السائق وبياناتها.
///
/// كل صورة في مستند خاص لوحدها:
///   drivers/{uid}/private/license  → { photo }
///   drivers/{uid}/private/car      → { photo }
///   drivers/{uid}/private/info     → { licenseNumber, nationalId }
///
/// السبب: حد مستند Firestore ميجا واحدة، وصورتين في مستند واحد بيعدّوه بسهولة.
/// كل مستند هنا مقفول على صاحب الحساب والأدمن بقواعد السيرفر، ومافيش أي رابط عام.
class DriverDocumentStore {
  DriverDocumentStore({FirebaseFirestore? firestore, FirebaseAuth? auth})
      : _db = firestore ?? FirebaseFirestore.instance,
        _auth = auth ?? FirebaseAuth.instance;

  final FirebaseFirestore _db;
  final FirebaseAuth _auth;

  static const String _collection = 'drivers';
  static const String _private = 'private';
  static const String licenseDoc = 'license';
  static const String carDoc = 'car';
  static const String infoDoc = 'info';

  /// حد الصورة الواحدة بعد الضغط. ٤٨٠ كيلو بايت خام = ٦٤٠ ألف حرف Base64،
  /// وده أقل بمسافة آمنة من حد المستند (١,٠٤٨,٥٧٦ بايت) حتى مع اسم الحقل.
  static const int maxBytes = 480 * 1024;

  String? get uid => _auth.currentUser?.uid;

  DocumentReference<Map<String, dynamic>> _docRef(String driverId, String doc) =>
      _db
          .collection(_collection)
          .doc(driverId)
          .collection(_private)
          .doc(doc);

  Future<void> savePhoto({required bool isLicense, required File file}) async {
    final id = uid;
    if (id == null) throw StateError('يلزم تسجيل الدخول');
    final bytes = await file.readAsBytes();
    if (bytes.length > maxBytes) {
      throw StateError('الصورة كبيرة. جرب صورة أصغر.');
    }
    await _docRef(id, isLicense ? licenseDoc : carDoc).set({
      'photo': base64Encode(bytes),
      'bytes': bytes.length,
      'updatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }

  /// رقم الرخصة والرقم القومي في مستند منفصل صغير.
  Future<void> saveMetadata({
    required String licenseNumber,
    required String nationalId,
  }) async {
    final id = uid;
    if (id == null) throw StateError('يلزم تسجيل الدخول');
    await _docRef(id, infoDoc).set({
      'licenseNumber': licenseNumber,
      'nationalId': nationalId,
      'updatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }

  /// الصور المحفوظة لصاحب الحساب (Base64 جاهز للعرض).
  Future<({String? license, String? car})> loadOwnPhotos() async {
    final id = uid;
    if (id == null) return (license: null, car: null);
    return _load(id);
  }

  /// الأدمن يقرأ صور سائق معيّن، والقواعد هي اللي بتسمح له.
  Future<({String? license, String? car})> loadPhotosFor(String driverId) =>
      _load(driverId);

  Future<({String? license, String? car})> _load(String driverId) async {
    String? read(Map<String, dynamic>? data) {
      final value = data?['photo'];
      return value is String && value.isNotEmpty ? value : null;
    }

    try {
      final results = await Future.wait([
        _docRef(driverId, licenseDoc).get(),
        _docRef(driverId, carDoc).get(),
      ]);
      return (
        license: read(results[0].data()),
        car: read(results[1].data()),
      );
    } catch (_) {
      return (license: null, car: null);
    }
  }

  static Uint8List? decode(String? base64Text) {
    if (base64Text == null || base64Text.isEmpty) return null;
    try {
      return base64Decode(base64Text);
    } catch (_) {
      return null;
    }
  }
}
