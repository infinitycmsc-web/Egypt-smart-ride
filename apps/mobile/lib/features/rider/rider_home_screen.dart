import 'package:flutter/material.dart';

import '../../l10n/generated/app_localizations.dart';
import '../shared/demo_banner.dart';
import '../shared/placeholder_map.dart';
import 'rider_request_screen.dart';

/// شاشة الراكب الرئيسية: الخريطة والوجهة والوصول السريع.
class RiderHomeScreen extends StatelessWidget {
  const RiderHomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(l10n.appTitle)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const DemoBanner(),
          const SizedBox(height: 16),
          PlaceholderMap(height: 220, caption: l10n.mapYourLocation),
          const SizedBox(height: 16),
          Card(
            child: ListTile(
              leading: const Icon(Icons.search),
              title: Text(l10n.whereTo),
              subtitle: Text(l10n.whereToSubtitle),
              trailing: const Icon(Icons.chevron_left),
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => const RiderRequestScreen(),
                ),
              ),
            ),
          ),
          const SizedBox(height: 16),
          Text(l10n.shortcuts, style: theme.textTheme.titleMedium),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              Chip(
                avatar: const Icon(Icons.home_outlined, size: 18),
                label: Text(l10n.shortcutHome),
              ),
              Chip(
                avatar: const Icon(Icons.work_outline, size: 18),
                label: Text(l10n.shortcutWork),
              ),
              Chip(
                avatar: const Icon(Icons.emergency_outlined, size: 18),
                label: Text(l10n.shortcutEmergency),
              ),
            ],
          ),
          const SizedBox(height: 24),
          Text(l10n.pricingTitle, style: theme.textTheme.titleMedium),
          const SizedBox(height: 8),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(l10n.pricingFixed),
                  const SizedBox(height: 8),
                  Text(l10n.pricingNegotiation),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
