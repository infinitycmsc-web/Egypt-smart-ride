import 'package:firebase_core/firebase_core.dart';

import 'app_config.dart';

/// إعدادات مشروع Firebase الخاص بتطبيق مصر للتنقل الذكي.
///
/// المشروع منفصل تماما عن مشروع متعثر، وخطة Spark بدون أي تفعيل للدفع.
/// نمرر الإعدادات بالكود بدل ملف google-services.json حتى يبقى البناء في CI
/// بلا ملفات سرية إضافية.
class FirebaseConfig {
  const FirebaseConfig._();

  static const String projectId = 'smart-ride-eg';
  static const String senderId = '737707430179';
  static const String apiKey = 'AIzaSyCDQn3ppJoZh__vhMavVxLy0J9g1THE250';
  static const String storageBucket = 'smart-ride-eg.firebasestorage.app';

  static const String riderAppId = '1:737707430179:android:cd886734ee926ebb34fc96';
  static const String driverAppId = '1:737707430179:android:6f449500b993255934fc96';

  static String appIdFor(AppRole role) =>
      role == AppRole.rider ? riderAppId : driverAppId;

  static FirebaseOptions optionsFor(AppRole role) => FirebaseOptions(
        apiKey: apiKey,
        appId: appIdFor(role),
        messagingSenderId: senderId,
        projectId: projectId,
        storageBucket: storageBucket,
      );

  /// أسماء المجموعات في Firestore، في مكان واحد.
  static const String usersCollection = 'users';
  static const String driversCollection = 'drivers';
  static const String ridesCollection = 'rides';
  static const String offersSubcollection = 'offers';
}
