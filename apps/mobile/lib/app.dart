import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import 'core/app_config.dart';
import 'core/design_system.dart';
import 'core/locale_controller.dart';
import 'core/theme.dart';
import 'data/auth_service.dart';
import 'data/firebase_bootstrap.dart';
import 'data/firestore_ride_service.dart';
import 'data/usage_service.dart';
import 'features/driver/driver_shell.dart';
import 'features/rider/rider_shell.dart';
import 'features/shared/login_screen.dart';
import 'l10n/generated/app_localizations.dart';

/// جذر التطبيق. نفس الكود يخدم الراكب والسائق، والدور يحدد الشاشات.
/// لو Firebase جاهز، الدخول مطلوب قبل الشاشات؛ ولو لم يكن جاهزا يعمل التطبيق
/// بوضع العرض التجريبي كما هو.
class SmartRideApp extends StatefulWidget {
  const SmartRideApp({super.key, required this.role});

  final AppRole role;

  @override
  State<SmartRideApp> createState() => _SmartRideAppState();
}

class _SmartRideAppState extends State<SmartRideApp> {
  @override
  void initState() {
    super.initState();
    localeController.load();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: localeController,
      builder: (context, _) {
        return MaterialApp(
          onGenerateTitle: (context) => AppLocalizations.of(context).appTitle,
          debugShowCheckedModeBanner: false,
          locale: localeController.locale,
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          theme: buildAppTheme(),
          home: FirebaseBootstrap.ready
              ? AuthGate(role: widget.role)
              : _shellFor(widget.role),
        );
      },
    );
  }
}

Widget _shellFor(AppRole role) =>
    role == AppRole.rider ? const RiderShell() : const DriverShell();

/// بوابة الدخول: تعرض شاشة الدخول حتى يسجل المستخدم، ثم شاشات دوره.
class AuthGate extends StatefulWidget {
  const AuthGate({super.key, required this.role});

  final AppRole role;

  @override
  State<AuthGate> createState() => _AuthGateState();
}

class _AuthGateState extends State<AuthGate> {
  final AuthService _auth = AuthService();
  final FirestoreRideService _service = FirestoreRideService();
  final UsageService _usage = UsageService();
  String? _profiledFor;

  void _ensureProfile(User user) {
    if (_profiledFor == user.uid) return;
    _profiledFor = user.uid;
    _service.ensureUserProfile(role: widget.role.name).catchError((Object error) {
      debugPrint('ensureUserProfile failed: $error');
    });
    // عدّاد الفتح: مرة واحدة لكل جلسة بعد تسجيل الدخول.
    _usage.recordOpen();
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: _auth.changes,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: NavyGradientBackground(
              child: Center(
                child: SmartRideLogo(size: 96),
              ),
            ),
          );
        }
        final user = snapshot.data;
        if (user == null) {
          return LoginScreen(role: widget.role, auth: _auth);
        }
        _ensureProfile(user);
        return _shellFor(widget.role);
      },
    );
  }
}
