import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/app_config.dart';
import '../../core/design_system.dart';
import '../../core/locale_controller.dart';
import '../../data/admin_service.dart';
import '../../data/auth_service.dart';
import '../../data/firebase_bootstrap.dart';
import '../../l10n/generated/app_localizations.dart';
import '../admin/admin_screen.dart';

/// شاشة الحساب المشتركة بين الراكب والسائق: الهوية، اللغة، لوحة الإدارة، والخروج.
class AccountScreen extends StatelessWidget {
  const AccountScreen({super.key, this.role = AppRole.rider});

  final AppRole role;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final languageCode = Localizations.localeOf(context).languageCode;
    final roleName = role == AppRole.rider ? l10n.roleRider : l10n.roleDriver;
    final signedInPhone =
        FirebaseBootstrap.ready ? (AuthService().currentUser?.phoneNumber ?? '') : '';
    final phoneLabel = signedInPhone.isEmpty
        ? 'مش مربوط — الدخول برقم الهاتف من شاشة الدخول'
        : signedInPhone;

    return Scaffold(
      appBar: AppBar(title: Text(l10n.accountTitle)),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.md),
        children: [
          if (FirebaseBootstrap.ready)
            StreamBuilder<User?>(
              stream: AuthService().changes,
              builder: (context, snapshot) {
                final user = snapshot.data;
                final identity = user?.email?.isNotEmpty == true
                    ? user!.email!
                    : (user?.phoneNumber?.isNotEmpty == true
                        ? user!.phoneNumber!
                        : l10n.demoAccount);
                return Card(
                  color: AppColors.navy,
                  child: Padding(
                    padding: const EdgeInsets.all(AppSpacing.lg),
                    child: Row(
                      children: [
                        const CircleAvatar(
                          radius: 26,
                          backgroundColor: AppColors.yellow,
                          child: Icon(
                            Icons.person,
                            color: AppColors.navyDark,
                            size: 30,
                          ),
                        ),
                        const SizedBox(width: AppSpacing.md),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                identity,
                                style: AppType.section
                                    .copyWith(color: Colors.white),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                textDirection: TextDirection.ltr,
                              ),
                              const SizedBox(height: 2),
                              Text(
                                l10n.roleLabel(roleName),
                                style: AppType.caption
                                    .copyWith(color: Colors.white70),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            )
          else
            Card(
              child: ListTile(
                leading: const CircleAvatar(
                  child: Icon(Icons.person_outline),
                ),
                title: Text(l10n.demoAccount),
                subtitle: Text(l10n.roleLabel(roleName)),
              ),
            ),
          if (FirebaseBootstrap.ready)
            StreamBuilder<bool>(
              stream: AdminService().watchIsAdmin(),
              builder: (context, snapshot) {
                if (snapshot.data != true) {
                  return const SizedBox.shrink();
                }
                return Padding(
                  padding: const EdgeInsets.only(top: AppSpacing.md),
                  child: Card(
                    color: AppColors.navyLight,
                    child: ListTile(
                      leading: const Icon(
                        Icons.admin_panel_settings,
                        color: AppColors.yellow,
                      ),
                      title: Text(
                        'لوحة الإدارة',
                        style: AppType.section.copyWith(color: Colors.white),
                      ),
                      subtitle: Text(
                        'اعتماد السائقين ومتابعة الرحلات',
                        style: AppType.caption.copyWith(color: Colors.white70),
                      ),
                      trailing: const Icon(
                        Icons.chevron_left,
                        color: Colors.white,
                      ),
                      onTap: () => Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => const AdminScreen(),
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          const SizedBox(height: AppSpacing.md),
          Card(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.md,
                AppSpacing.md,
                AppSpacing.md,
                AppSpacing.lg,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(Icons.language, color: AppColors.navy),
                      const SizedBox(width: AppSpacing.sm),
                      Text(
                        l10n.language,
                        style: AppType.section.copyWith(color: AppColors.ink),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.md),
                  SegmentedButton<String>(
                    segments: [
                      ButtonSegment(
                        value: 'ar',
                        label: Text(l10n.languageArabic),
                      ),
                      ButtonSegment(
                        value: 'en',
                        label: Text(l10n.languageEnglish),
                      ),
                    ],
                    selected: {languageCode},
                    onSelectionChanged: (selection) =>
                        localeController.setLanguage(selection.first),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          Card(
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(
                    Icons.verified_user_outlined,
                    color: AppColors.navy,
                  ),
                  title: Text(
                    'رقم الهاتف',
                    style: AppType.body.copyWith(color: AppColors.ink),
                  ),
                  subtitle: Text(
                    phoneLabel,
                    textDirection: TextDirection.rtl,
                    style: AppType.caption.copyWith(color: AppColors.inkMuted),
                  ),
                  onTap: () => _showPhoneInfo(context, phoneLabel),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(
                    Icons.shield_outlined,
                    color: AppColors.navy,
                  ),
                  title: Text(
                    'سياسة الخصوصية',
                    style: AppType.body.copyWith(color: AppColors.ink),
                  ),
                  subtitle: Text(
                    'اقرأ اللي بنحفظه ومين يشوفه',
                    style: AppType.caption.copyWith(color: AppColors.inkMuted),
                  ),
                  onTap: () => _showPrivacy(context),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(
                    Icons.support_agent,
                    color: AppColors.navy,
                  ),
                  title: Text(
                    'الدعم',
                    style: AppType.body.copyWith(color: AppColors.ink),
                  ),
                  subtitle: Text(
                    supportEmail,
                    textDirection: TextDirection.ltr,
                    style: AppType.caption.copyWith(color: AppColors.inkMuted),
                  ),
                  onTap: () => _copySupport(context),
                ),
              ],
            ),
          ),
          if (FirebaseBootstrap.ready) ...[
            const SizedBox(height: AppSpacing.md),
            Card(
              child: ListTile(
                leading: const Icon(Icons.logout, color: AppColors.danger),
                title: Text(
                  'تسجيل الخروج',
                  style: AppType.body.copyWith(color: AppColors.danger),
                ),
                onTap: () => AuthService().signOut(),
              ),
            ),
          ],
          const SizedBox(height: AppSpacing.lg),
          Text(
            l10n.versionLabel,
            textAlign: TextAlign.center,
            style: AppType.caption.copyWith(color: AppColors.inkMuted),
          ),
        ],
      ),
    );
  }

  static const String supportEmail = 'infinitycmsc@gmail.com';

  void _showPhoneInfo(BuildContext context, String phoneLabel) {
    showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('رقم الهاتف'),
        content: Text(
          phoneLabel.startsWith('مش مربوط')
              ? 'الدخول برقم الهاتف متاح من شاشة الدخول: سجّل خروج، وبعدها اختار '
                  '«الدخول برقم الهاتف» واكتب رقمك.\n\n'
                  'لو التطبيق متثبت يدويًا (مش من Play) ممكن جوجل تطلب تحقق '
                  'Play Integrity، وساعتها التحقق بالهاتف مش هيكمل. أرقام '
                  'الاختبار في المشروع بتشتغل من غير التحقق ده.'
              : 'الرقم المسجل على الحساب: $phoneLabel',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('تمام'),
          ),
        ],
      ),
    );
  }

  void _showPrivacy(BuildContext context) {
    showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('سياسة الخصوصية'),
        content: const SingleChildScrollView(
          child: Text(
            'بنجمع إيه:'
            '\n• البريد الإلكتروني أو رقم الهاتف اللي بتسجل بيه.'
            '\n• بيانات الرحلات: نقطة الانطلاق والوصول، السعر، وحالة الرحلة.'
            '\n• لو سايق: الاسم، نوع العربية، اللوحة، رقم الرخصة والرقم القومي، '
            'وصورتي الرخصة والعربية.'
            '\n\nفين بتتحفظ: كلها في Firebase (Google) جوه مشروع Smart Ride EG. '
            'صور المستندات بتتحفظ في مستندات خاصة، يقراها صاحب الحساب والإدارة بس، '
            'ومالهاش روابط عامة على الإنترنت.'
            '\n\nمين يشوفها: انت، والإدارة للاعتماد والدعم. الرحلات يشوفها طرفا '
            'الرحلة بس.'
            '\n\nمش بنبيع بياناتك ولا بنشاركها مع طرف تالت.'
            '\n\nحذف الحساب والبيانات: ابعت من بريدك المسجل على '
            'infinitycmsc@gmail.com ونمسح بياناتك.'
            '\n\nآخر تحديث: ديسمبر ٢٠٢٦.',
            style: TextStyle(height: 1.6),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('تمام'),
          ),
        ],
      ),
    );
  }

  Future<void> _copySupport(BuildContext context) async {
    await Clipboard.setData(const ClipboardData(text: supportEmail));
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('اتنسخ إيميل الدعم: $supportEmail')),
    );
  }

}
