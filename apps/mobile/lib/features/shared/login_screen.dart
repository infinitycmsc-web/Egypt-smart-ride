import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../../core/app_config.dart';
import '../../core/design_system.dart';
import '../../data/auth_service.dart';

/// شاشة الدخول: بريد وكلمة مرور كطريقة أساسية، وتحقق بالهاتف كخيار ثان.
/// أي خطأ من Firebase يظهر بنصه كما وصل، بلا تجميل.
class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key, required this.role, required this.auth});

  final AppRole role;
  final AuthService auth;

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _phone = TextEditingController();
  final _code = TextEditingController();

  bool _isSignUp = false;
  bool _busy = false;
  bool _phoneMode = false;
  String? _error;
  String? _verificationId;

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    _phone.dispose();
    _code.dispose();
    super.dispose();
  }

  Future<void> _submitEmail() async {
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      if (_isSignUp) {
        await widget.auth.signUp(email: _email.text, password: _password.text);
      } else {
        await widget.auth.signIn(email: _email.text, password: _password.text);
      }
    } on FirebaseAuthException catch (error) {
      setState(() => _error = '${error.code}: ${error.message ?? ''}'.trim());
    } catch (error) {
      setState(() => _error = error.toString());
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _startPhone() async {
    setState(() {
      _busy = true;
      _error = null;
    });
    await widget.auth.startPhoneVerification(
      phoneNumber: _phone.text.trim(),
      onCodeSent: (verificationId, _) {
        if (!mounted) return;
        setState(() {
          _verificationId = verificationId;
          _busy = false;
        });
      },
      onFailed: (message) {
        if (!mounted) return;
        setState(() {
          _error = message;
          _busy = false;
        });
      },
    );
    if (mounted && _verificationId == null) {
      setState(() => _busy = false);
    }
  }

  Future<void> _confirmCode() async {
    final verificationId = _verificationId;
    if (verificationId == null) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await widget.auth.confirmPhoneCode(
        verificationId: verificationId,
        smsCode: _code.text,
      );
    } on FirebaseAuthException catch (error) {
      setState(() => _error = '${error.code}: ${error.message ?? ''}'.trim());
    } catch (error) {
      setState(() => _error = error.toString());
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDriver = widget.role == AppRole.driver;
    return Scaffold(
      body: NavyGradientBackground(
        child: SafeArea(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(
                AppSpacing.lg, AppSpacing.xl, AppSpacing.lg, AppSpacing.lg),
            children: [
              const Center(child: SmartRideLogo(size: 84)),
              const SizedBox(height: AppSpacing.md),
              Text(
                'مصر للتنقل الذكي',
                textAlign: TextAlign.center,
                style: AppType.title.copyWith(color: Colors.white),
              ),
              const SizedBox(height: AppSpacing.xs),
              Text(
                isDriver ? 'تطبيق السائق' : 'تطبيق الراكب',
                textAlign: TextAlign.center,
                style: AppType.caption.copyWith(color: Colors.white70),
              ),
              const SizedBox(height: AppSpacing.xl),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(AppSpacing.lg),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        _phoneMode
                            ? 'الدخول برقم الهاتف'
                            : (_isSignUp ? 'حساب جديد' : 'تسجيل الدخول'),
                        style: AppType.section.copyWith(color: AppColors.ink),
                      ),
                      const SizedBox(height: AppSpacing.md),
                      if (_phoneMode) ..._phoneFields() else ..._emailFields(),
                      if (_error != null) ...[
                        const SizedBox(height: AppSpacing.md),
                        Container(
                          padding: const EdgeInsets.all(AppSpacing.sm),
                          decoration: BoxDecoration(
                            color: AppColors.danger.withValues(alpha: 0.08),
                            borderRadius:
                                BorderRadius.circular(AppSpacing.radiusButton),
                          ),
                          child: Text(
                            _error!,
                            style: AppType.caption.copyWith(
                              color: AppColors.danger,
                            ),
                          ),
                        ),
                      ],
                      const SizedBox(height: AppSpacing.md),
                      FilledButton(
                        onPressed: _busy
                            ? null
                            : (_phoneMode
                                ? (_verificationId == null
                                    ? _startPhone
                                    : _confirmCode)
                                : _submitEmail),
                        child: _busy
                            ? const SizedBox(
                                height: 22,
                                width: 22,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2.4,
                                  color: AppColors.navyDark,
                                ),
                              )
                            : Text(
                                _phoneMode
                                    ? (_verificationId == null
                                        ? 'أرسل الكود'
                                        : 'تأكيد الكود')
                                    : (_isSignUp ? 'إنشاء الحساب' : 'دخول'),
                              ),
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      if (!_phoneMode)
                        TextButton(
                          onPressed: _busy
                              ? null
                              : () => setState(() {
                                    _isSignUp = !_isSignUp;
                                    _error = null;
                                  }),
                          child: Text(_isSignUp
                              ? 'لدي حساب بالفعل'
                              : 'ليس لدي حساب، أسجل الآن'),
                        ),
                      TextButton(
                        onPressed: _busy
                            ? null
                            : () => setState(() {
                                  _phoneMode = !_phoneMode;
                                  _error = null;
                                  _verificationId = null;
                                }),
                        child: Text(_phoneMode
                            ? 'الدخول بالبريد الإلكتروني'
                            : 'الدخول برقم الهاتف'),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  List<Widget> _emailFields() => [
        TextField(
          controller: _email,
          keyboardType: TextInputType.emailAddress,
          textDirection: TextDirection.ltr,
          decoration: const InputDecoration(hintText: 'البريد الإلكتروني'),
        ),
        const SizedBox(height: AppSpacing.sm),
        TextField(
          controller: _password,
          obscureText: true,
          textDirection: TextDirection.ltr,
          decoration: const InputDecoration(hintText: 'كلمة المرور'),
        ),
      ];

  List<Widget> _phoneFields() => [
        TextField(
          controller: _phone,
          keyboardType: TextInputType.phone,
          textDirection: TextDirection.ltr,
          decoration: const InputDecoration(hintText: '+2010xxxxxxxx'),
        ),
        if (_verificationId != null) ...[
          const SizedBox(height: AppSpacing.sm),
          TextField(
            controller: _code,
            keyboardType: TextInputType.number,
            textDirection: TextDirection.ltr,
            decoration: const InputDecoration(hintText: 'كود التحقق'),
          ),
        ],
      ];
}
