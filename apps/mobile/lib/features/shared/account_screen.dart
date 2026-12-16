import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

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
                    l10n.verifyPhone,
                    style: AppType.body.copyWith(color: AppColors.ink),
                  ),
                  subtitle: Text(
                    l10n.verifyPhoneLater,
                    style: AppType.caption.copyWith(color: AppColors.inkMuted),
                  ),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(
                    Icons.shield_outlined,
                    color: AppColors.navy,
                  ),
                  title: Text(
                    l10n.privacyPolicy,
                    style: AppType.body.copyWith(color: AppColors.ink),
                  ),
                  subtitle: Text(
                    l10n.privacyPolicyLater,
                    style: AppType.caption.copyWith(color: AppColors.inkMuted),
                  ),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(
                    Icons.support_agent,
                    color: AppColors.navy,
                  ),
                  title: Text(
                    l10n.supportTitle,
                    style: AppType.body.copyWith(color: AppColors.ink),
                  ),
                  subtitle: Text(
                    l10n.supportLater,
                    style: AppType.caption.copyWith(color: AppColors.inkMuted),
                  ),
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
}
