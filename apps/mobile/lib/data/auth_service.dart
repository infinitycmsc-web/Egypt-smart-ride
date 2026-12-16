import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/services.dart';
import 'package:google_sign_in/google_sign_in.dart';

/// الدخول والتسجيل.
///
/// الطريقة الأساسية: البريد وكلمة المرور (تعمل على أي نسخة APK).
/// التحقق بالهاتف متاح كذلك، لكنه قد يفشل على نسخة مثبتة يدويا خارج المتجر
/// بسبب Play Integrity؛ نعرض نص الخطأ كما هو ونكمل بالبريد.
class AuthService {
  AuthService({FirebaseAuth? auth}) : _auth = auth ?? FirebaseAuth.instance;

  final FirebaseAuth _auth;

  User? get currentUser => _auth.currentUser;
  Stream<User?> get changes => _auth.authStateChanges();

  Future<User> signIn({required String email, required String password}) async {
    final credential = await _auth.signInWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );
    return credential.user!;
  }

  Future<User> signUp({required String email, required String password}) async {
    final credential = await _auth.createUserWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );
    return credential.user!;
  }

  /// الدخول بحساب جوجل.
  ///
  /// لو الإيميل ده عنده حساب بكلمة مرور، بنحاول نربط الحسابين بدل ما نفشل:
  /// لو المستخدم داخل بالفعل، الربط مباشر. لو مش داخل، بنرجّع خطأ عربي يوضح
  /// إنه يسجل دخول بالبريد الأول وبعدها يقدر يربط جوجل.
  Future<User> signInWithGoogle() async {
    final GoogleSignInAccount? account;
    try {
      account = await GoogleSignIn(scopes: const ['email']).signIn();
    } on PlatformException catch (error) {
      throw GoogleSignInFailure(error.code, error.message ?? '');
    }
    if (account == null) throw const GoogleSignInCancelled();
    final auth = await account.authentication;
    final credential = GoogleAuthProvider.credential(
      idToken: auth.idToken,
      accessToken: auth.accessToken,
    );

    // لو فيه مستخدم داخل بالفعل: نربط بدل ما نعمل حساب تاني.
    final current = _auth.currentUser;
    if (current != null) {
      try {
        final linked = await current.linkWithCredential(credential);
        return linked.user!;
      } on FirebaseAuthException catch (error) {
        if (error.code == 'provider-already-linked' ||
            error.code == 'credential-already-in-use') {
          final result = await _auth.signInWithCredential(credential);
          return result.user!;
        }
        rethrow;
      }
    }
    final result = await _auth.signInWithCredential(credential);
    return result.user!;
  }

  Future<void> sendPasswordReset(String email) =>
      _auth.sendPasswordResetEmail(email: email.trim());

  Future<void> signOut() => _auth.signOut();

  /// يبدأ التحقق برقم الهاتف. يعيد نص الخطأ كما وصل من Firebase عند الفشل
  /// حتى نعرف هل السبب Play Integrity أم رقم غير صالح.
  Future<String?> startPhoneVerification({
    required String phoneNumber,
    required void Function(String verificationId, int? resendToken) onCodeSent,
    required void Function(String message) onFailed,
  }) async {
    try {
      await _auth.verifyPhoneNumber(
        phoneNumber: phoneNumber,
        timeout: const Duration(seconds: 60),
        verificationCompleted: (PhoneAuthCredential credential) async {
          await _auth.signInWithCredential(credential);
        },
        verificationFailed: (FirebaseAuthException error) {
          onFailed('${error.code}: ${error.message ?? ''}'.trim());
        },
        codeSent: onCodeSent,
        codeAutoRetrievalTimeout: (String verificationId) {},
      );
      return null;
    } on FirebaseAuthException catch (error) {
      final message = '${error.code}: ${error.message ?? ''}'.trim();
      onFailed(message);
      return message;
    } catch (error) {
      onFailed(error.toString());
      return error.toString();
    }
  }

  Future<User> confirmPhoneCode({
    required String verificationId,
    required String smsCode,
  }) async {
    final credential = PhoneAuthProvider.credential(
      verificationId: verificationId,
      smsCode: smsCode.trim(),
    );
    final result = await _auth.signInWithCredential(credential);
    return result.user!;
  }
}


/// المستخدم قفل نافذة اختيار حساب جوجل.
class GoogleSignInCancelled implements Exception {
  const GoogleSignInCancelled();
}

/// خطأ من إضافة جوجل نفسها (مش من Firebase)، وأشهره DEVELOPER_ERROR (10).
class GoogleSignInFailure implements Exception {
  const GoogleSignInFailure(this.code, this.message);

  final String code;
  final String message;

  bool get isDeveloperError => code == '10' || code == 'developer_error';

  @override
  String toString() => 'GoogleSignInFailure($code): $message';
}
