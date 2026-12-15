import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';

import '../core/app_config.dart';
import '../core/firebase_config.dart';

/// تشغيل Firebase مرة واحدة عند الإقلاع.
///
/// لو فشل التشغيل (شبكة، إعدادات) لا يسقط التطبيق: يعمل بوضع العرض التجريبي
/// وتظهر رسالة في الشاشة تشرح السبب.
class FirebaseBootstrap {
  const FirebaseBootstrap._();

  static bool ready = false;
  static String? errorMessage;

  static Future<void> init(AppRole role) async {
    if (ready) return;
    try {
      await Firebase.initializeApp(
        options: FirebaseConfig.optionsFor(role),
      );
      ready = true;
      errorMessage = null;
      debugPrint('Firebase ready: ${FirebaseConfig.projectId} (${role.name})');
    } catch (error) {
      ready = false;
      errorMessage = error.toString();
      debugPrint('Firebase init failed: $error');
    }
  }
}
