import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

/// صور مستندات السائق.
///
/// مافيش أي تخزين عام هنا: الصورة بتتحول Base64 وتتحفظ في مستند خاص تحت
/// drivers/{uid}/private/info، والقراءة مسموحة لصاحب الحساب والأدمن فقط
/// (القواعد هي اللي بتفرض ده على السيرفر). مافيش رابط، فمافيش حد يقدر
/// يوصل للصورة حتى لو خمّن المسار.
class DriverDocumentStore {
  DriverDocumentStore({FirebaseFirestore? firestore, FirebaseAuth? auth})
      : _db = firestore ?? FirebaseFirestore.instance,
        _auth = auth ?? FirebaseAuth.instance;

  final FirebaseFirestore _db;
  final FirebaseAuth _auth;

  static const String _collection = 'drivers';
  static const String _privateDoc = 'private';
  static const String _infoDoc = 'info';

  /// الحد اللي بنرفض فوقه الصورة، أدنى من حد مستند Firestore (1 ميجا).
  static const int maxBytes = 600 * 1024;

  String? get uid => _auth.currentUser?.uid;

  DocumentReference<Map<String, dynamic>> _infoRef(String driverId) => _db
      .collection(_collection)
      .doc(driverId)
      .collection(_privateDoc)
      .doc(_infoDoc);

  Future<void> savePhoto({required bool isLicense, required File file}) async {
    final id = uid;
    if (id == null) throw StateError('يلزم تسجيل الدخول');
    final bytes = await file.readAsBytes();
    if (bytes.length > maxBytes) {
      throw StateError('الصورة كبيرة. جرب صورة أصغر.');
    }
    await _infoRef(id).set({
      if (isLicense) 'licensePhoto': base64Encode(bytes),
      if (!isLicense) 'carPhoto': base64Encode(bytes),
      'updatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }

  /// الصور المحفوظة لصاحب الحساب (Base64 جاهز للعرض).
  Future<({String? license, String? car})> loadOwnPhotos() async {
    final id = uid;
    if (id == null) return (license: null, car: null);
    try {
      final doc = await _infoRef(id).get();
      final data = doc.data();
      return (
        license: data?['licensePhoto'] as String?,
        car: data?['carPhoto'] as String?,
      );
    } catch (_) {
      return (license: null, car: null);
    }
  }

  /// الأدمن يقرأ صور سائق معيّن، والقواعد هي اللي بتسمح له.
  Future<({String? license, String? car})> loadPhotosFor(String driverId) async {
    try {
      final doc = await _infoRef(driverId).get();
      final data = doc.data();
      return (
        license: data?['licensePhoto'] as String?,
        car: data?['carPhoto'] as String?,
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
