import 'package:flutter/material.dart';

import '../../core/app_config.dart';
import '../../core/design_system.dart';
import '../../core/locale_controller.dart';
import '../../data/admin_service.dart';
import '../../data/auth_service.dart';
import '../../data/firebase_bootstrap.dart';
import '../../l10n/generated/app_localizations.dart';
import '../admin/admin_screen.dart';

/// شاشة الحساب المشتركة بين الراكب والسائق، وفيها مبدل اللغة.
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
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: ListTile(
              leading: const CircleAvatar(child: Icon(Icons.person_outline)),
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
                  padding: const EdgeInsets.only(top: 16),
                  child: Card(
                    color: AppColors.navy,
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
          const SizedBox(height: 16),
          Card(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(Icons.language),
                      const SizedBox(width: 8),
                      Text(l10n.language),
                    ],
                  ),
                  const SizedBox(height: 12),
                  SegmentedButton<String>(
                    segments: [
                      ButtonSegment(value: 'ar', label: Text(l10n.languageArabic)),
                      ButtonSegment(value: 'en', label: Text(l10n.languageEnglish)),
                    ],
                    selected: {languageCode},
                    onSelectionChanged: (selection) =>
                        localeController.setLanguage(selection.first),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          Card(
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.verified_user_outlined),
                  title: Text(l10n.verifyPhone),
                  subtitle: Text(l10n.verifyPhoneLater),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.shield_outlined),
                  title: Text(l10n.privacyPolicy),
                  subtitle: Text(l10n.privacyPolicyLater),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.support_agent),
                  title: Text(l10n.supportTitle),
                  subtitle: Text(l10n.supportLater),
                ),
              ],
            ),
          ),
          if (FirebaseBootstrap.ready) ...[
            const SizedBox(height: 16),
            Card(
              child: ListTile(
                leading: const Icon(Icons.logout, color: AppColors.danger),
                title: const Text('تسجيل الخروج'),
                onTap: () => AuthService().signOut(),
              ),
            ),
          ],
          const SizedBox(height: 16),
          Text(
            l10n.versionLabel,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodySmall,
          ),
        ],
      ),
    );
  }
}
