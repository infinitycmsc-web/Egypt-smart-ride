import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

/// عدّاد استخدام حقيقي ورخيص:
/// مستند واحد لكل يوم فيه عدد الفتحات، ومستند لكل زائر داخل اليوم
/// (عدد الزوار الفريدين = عدد مستندات الزوار)، ومستند إجمالي للمسجلين.
///
/// كل الكتابات من العميل بلا قراءة: زيادة فقط، فالقواعد تسمح بها لأي
/// مستخدم داخل، والقراءة تبقى للأدمن وحده.
class UsageService {
  UsageService({FirebaseFirestore? firestore, FirebaseAuth? auth})
      : _db = firestore ?? FirebaseFirestore.instance,
        _auth = auth ?? FirebaseAuth.instance;

  final FirebaseFirestore _db;
  final FirebaseAuth _auth;

  static const String _usage = 'usage';
  static const String _stats = 'stats';

  String? get uid => _auth.currentUser?.uid;

  static String dayId(DateTime date) {
    final m = date.month.toString().padLeft(2, '0');
    final d = date.day.toString().padLeft(2, '0');
    return '${date.year}-$m-$d';
  }

  /// يُنادى مرة عند فتح التطبيق بعد تسجيل الدخول:
  /// يزوّد فتحات اليوم بمقدار واحد، ويسجّل الزائر في مستنده الخاص (مرة واحدة).
  Future<void> recordOpen() async {
    final id = uid;
    if (id == null) return;
    final day = dayId(DateTime.now());
    final dayRef = _db.collection(_usage).doc(day);
    try {
      await dayRef.set(
        {
          'date': day,
          'opens': FieldValue.increment(1),
          'updatedAt': FieldValue.serverTimestamp(),
        },
        SetOptions(merge: true),
      );
      await dayRef.collection('visitors').doc(id).set(
        {'at': FieldValue.serverTimestamp()},
        SetOptions(merge: true),
      );
    } catch (error) {
      // العدّاد مايوقفش التطبيق أبدا.
      // ignore: avoid_print
      print('usage record failed: $error');
    }
  }

  /// إجمالي عدد المسجلين، يزيد مرة واحدة عند إنشاء مستند المستخدم.
  Future<void> countNewUser() async {
    try {
      await _db.collection(_stats).doc('totals').set(
        {'users': FieldValue.increment(1)},
        SetOptions(merge: true),
      );
    } catch (error) {
      // ignore: avoid_print
      print('user count failed: $error');
    }
  }

  /// أرقام الأيام السبعة الأخيرة للوحة الإدارة (للأدمن فقط).
  Stream<UsageSnapshot> watchSummary() {
    final now = DateTime.now();
    final days = List<DateTime>.generate(
      7,
      (i) =>
          DateTime(now.year, now.month, now.day).subtract(Duration(days: 6 - i)),
    );
    final ids = days.map(dayId).toList();
    return _db
        .collection(_usage)
        .where(FieldPath.documentId, whereIn: ids)
        .snapshots()
        .asyncMap((snapshot) async {
      int totalUsers = 0;
      try {
        final totals = await _db.collection(_stats).doc('totals').get();
        totalUsers = ((totals.data()?['users'] as num?) ?? 0).toInt();
      } catch (_) {}
      final byId = <String, DayUsage>{};
      for (final doc in snapshot.docs) {
        final data = doc.data();
        int visitors = 0;
        try {
          final visitorDocs = await _db
              .collection(_usage)
              .doc(doc.id)
              .collection('visitors')
              .get();
          visitors = visitorDocs.docs.length;
        } catch (_) {}
        byId[doc.id] = DayUsage(
          dayId: doc.id,
          opens: ((data['opens'] as num?) ?? 0).toInt(),
          uniqueVisitors: visitors,
        );
      }
      return UsageSnapshot(
        totalUsers: totalUsers,
        days: [
          for (final id in ids)
            byId[id] ?? DayUsage(dayId: id, opens: 0, uniqueVisitors: 0),
        ],
      );
    });
  }
}

class DayUsage {
  const DayUsage({
    required this.dayId,
    required this.opens,
    required this.uniqueVisitors,
  });

  final String dayId;
  final int opens;
  final int uniqueVisitors;

  String get shortLabel => dayId.substring(5).replaceAll('-', '/');
}

class UsageSnapshot {
  const UsageSnapshot({required this.totalUsers, required this.days});

  final int totalUsers;
  final List<DayUsage> days;

  DayUsage get today => days.last;
  int get weekOpens => days.fold(0, (sum, day) => sum + day.opens);
  int get weekVisitors => days.fold(0, (sum, day) => sum + day.uniqueVisitors);
  int get maxOpens => days.fold(1, (max, day) => day.opens > max ? day.opens : max);
}
