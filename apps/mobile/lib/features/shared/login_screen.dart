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
  String? _errorDetail;
  bool _suggestSignUp = false;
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
      if (!mounted) return;
      setState(() {
        _error = _arabicAuthError(error);
        _errorDetail = '${error.code}: ${error.message ?? ''}'.trim();
        _suggestSignUp = !_isSignUp &&
            (error.code == 'invalid-credential' ||
                error.code == 'user-not-found' ||
                error.code == 'wrong-password');
      });
    } catch (error) {
      debugPrint('sign-in failed: $error');
      if (!mounted) return;
      setState(() {
        _error = 'حصلت مشكلة غير متوقعة. جرب تاني.';
        _errorDetail = error.toString();
        _suggestSignUp = false;
      });
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _googleSignIn() async {
    setState(() {
      _busy = true;
      _error = null;
      _errorDetail = null;
    });
    try {
      await widget.auth.signInWithGoogle();
    } on GoogleSignInCancelled {
      // المستخدم قفل نافذة اختيار الحساب: مافيش رسالة، مافيش خطأ.
    } on GoogleSignInFailure catch (error) {
      if (!mounted) return;
      setState(() {
        _error = error.isDeveloperError
            ? 'الدخول بجوجل مش متاح على النسخة دي دلوقتي (DEVELOPER_ERROR). جرب بالبريد، وهنراجع إعداد الشهادة.'
            : 'مقدرناش نكمل بحساب جوجل. جرب تاني.';
        _errorDetail = 'google: ${error.code} ${error.message}'.trim();
      });
    } on FirebaseAuthException catch (error) {
      if (!mounted) return;
      setState(() {
        _error = _arabicAuthError(error);
        _errorDetail = '${error.code}: ${error.message ?? ''}'.trim();
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _error = 'حصلت مشكلة في الدخول بجوجل. جرب تاني.';
        _errorDetail = error.toString();
      });
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _resetPassword() async {
    final email = _email.text.trim();
    if (email.isEmpty) {
      setState(() {
        _error = 'اكتب بريدك فوق الأول، وبعدها نبعتلك رابط إعادة تعيين كلمة المرور.';
        _errorDetail = null;
        _suggestSignUp = false;
      });
      return;
    }
    setState(() {
      _busy = true;
      _error = null;
      _errorDetail = null;
      _suggestSignUp = false;
    });
    try {
      await widget.auth.sendPasswordReset(email);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('بعتنا رابط إعادة تعيين كلمة المرور على بريدك.'),
        ),
      );
    } on FirebaseAuthException catch (error) {
      if (!mounted) return;
      setState(() {
        _error = _arabicAuthError(error);
        _errorDetail = '${error.code}: ${error.message ?? ''}'.trim();
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _error = 'مقدرناش نبعت رابط إعادة التعيين. جرب تاني.';
        _errorDetail = error.toString();
      });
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
          _error = 'مقدرناش نبعت كود التحقق. جرب تاني، أو ادخل بالبريد.';
          _errorDetail = message;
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
      if (!mounted) return;
      setState(() {
        _error = _arabicAuthError(error);
        _errorDetail = '${error.code}: ${error.message ?? ''}'.trim();
      });
    } catch (error) {
      debugPrint('phone sign-in failed: $error');
      if (!mounted) return;
      setState(() {
        _error = 'مش قادر أكمل التحقق بالهاتف. جرب بالبريد.';
        _errorDetail = error.toString();
      });
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  /// رسالة عربية واضحة لكل حالة خطأ من Firebase، بدون أكواد إنجليزي على الشاشة.
  String _arabicAuthError(FirebaseAuthException error) {
    switch (error.code) {
      case 'invalid-credential':
      case 'user-not-found':
      case 'wrong-password':
        return 'البريد أو كلمة المرور غير صحيحة. لو ماعندكش حساب، اضغط "ليس لدي حساب، أسجل الآن" تحت.';
      case 'email-already-in-use':
        return 'البريد ده مسجل بالفعل. سجل الدخول بدل إنشاء حساب جديد.';
      case 'weak-password':
        return 'كلمة المرور ضعيفة. استخدم 6 حروف أو أرقام على الأقل.';
      case 'invalid-email':
        return 'صيغة البريد الإلكتروني غير صحيحة.';
      case 'too-many-requests':
        return 'محاولات كتير في وقت قصير. استنى شوية وجرب تاني.';
      case 'network-request-failed':
        return 'مفيش اتصال بالإنترنت. اتأكد من الشبكة وجرب تاني.';
      case 'operation-not-allowed':
        return 'الدخول بالبريد مش مفعّل حاليا. جرب برقم الهاتف.';
      case 'invalid-verification-code':
        return 'كود التحقق غير صحيح.';
      case 'missing-password':
        return 'اكتب كلمة المرور.';
      case 'account-exists-with-different-credential':
        return 'الإيميل ده مسجل عندنا بكلمة مرور. سجّل دخول بالبريد وكلمة المرور، وبعدها اربط جوجل من الحساب.';
      case 'credential-already-in-use':
        return 'حساب جوجل ده مربوط بحساب تاني. سجّل دخول بالحساب الأصلي واربطه من هناك.';
      case 'provider-already-linked':
        return 'جوجل مربوط بالحساب ده بالفعل.';
      default:
        return 'حصلت مشكلة في تسجيل الدخول. جرب تاني بعد شوية.';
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
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                _error!,
                                style: AppType.body.copyWith(
                                  color: AppColors.danger,
                                ),
                              ),
                              if (_suggestSignUp) ...[
                                const SizedBox(height: AppSpacing.xs),
                                TextButton(
                                  onPressed: _busy
                                      ? null
                                      : () => setState(() {
                                            _isSignUp = true;
                                            _error = null;
                                            _errorDetail = null;
                                            _suggestSignUp = false;
                                          }),
                                  style: TextButton.styleFrom(
                                    padding: EdgeInsets.zero,
                                    minimumSize: const Size(0, 32),
                                  ),
                                  child: const Text('اعمل حساب جديد بنفس البريد'),
                                ),
                              ],
                              if (_errorDetail != null)
                                ExpansionTile(
                                  tilePadding: EdgeInsets.zero,
                                  childrenPadding: EdgeInsets.zero,
                                  title: Text(
                                    'تفاصيل تقنية',
                                    style: AppType.caption.copyWith(
                                      color: AppColors.inkMuted,
                                    ),
                                  ),
                                  children: [
                                    Text(
                                      _errorDetail!,
                                      textDirection: TextDirection.ltr,
                                      style: AppType.caption.copyWith(
                                        color: AppColors.inkMuted,
                                      ),
                                    ),
                                  ],
                                ),
                            ],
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
                      if (!_phoneMode) ...[
                        const SizedBox(height: AppSpacing.sm),
                        Row(
                          children: [
                            const Expanded(child: Divider()),
                            Padding(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: AppSpacing.sm),
                              child: Text(
                                'أو',
                                style: AppType.caption
                                    .copyWith(color: AppColors.inkMuted),
                              ),
                            ),
                            const Expanded(child: Divider()),
                          ],
                        ),
                        const SizedBox(height: AppSpacing.sm),
                        OutlinedButton.icon(
                          onPressed: _busy ? null : _googleSignIn,
                          icon: const Icon(Icons.g_mobiledata, size: 28),
                          label: Text(
                            _isSignUp ? 'إنشاء حساب بجوجل' : 'المتابعة بجوجل',
                          ),
                        ),
                      ],
                      const SizedBox(height: AppSpacing.sm),
                      if (!_phoneMode)
                        TextButton(
                          onPressed: _busy
                              ? null
                              : () => setState(() {
                                    _isSignUp = !_isSignUp;
                                    _error = null;
                                    _errorDetail = null;
                                    _suggestSignUp = false;
                                  }),
                          child: Text(_isSignUp
                              ? 'لدي حساب بالفعل'
                              : 'ليس لدي حساب، أسجل الآن'),
                        ),
                      if (!_phoneMode && !_isSignUp)
                        TextButton(
                          onPressed: _busy ? null : _resetPassword,
                          child: const Text('نسيت كلمة المرور'),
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
                      const SizedBox(height: AppSpacing.md),
                      // المونوجرام وحده: الاسم الإنجليزي بيتقري صغير على الموبايل،
                      // فسايبينه للأيقونة والمتجر، وهنا الشعار نفسه بحجم واضح.
                      const Center(child: SmartRideLogo(size: 60)),
                      const SizedBox(height: AppSpacing.xs),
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
