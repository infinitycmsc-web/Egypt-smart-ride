import 'package:flutter/material.dart';

import '../../core/money.dart';
import '../../l10n/generated/app_localizations.dart';

/// أرباح السائق: ملخص اليوم وسجل مبسط.
class DriverEarningsScreen extends StatelessWidget {
  const DriverEarningsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(l10n.earningsTitle)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(l10n.todayEarnings, style: theme.textTheme.titleMedium),
                  const SizedBox(height: 4),
                  Text(
                    Money.formatEgp(0),
                    style: theme.textTheme.headlineMedium
                        ?.copyWith(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 4),
                  Text(l10n.earningsNote, style: theme.textTheme.bodySmall),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          Card(
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.receipt_long_outlined),
                  title: Text(l10n.tripLog),
                  subtitle: Text(l10n.tripLogEmpty),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.account_balance_wallet_outlined),
                  title: Text(l10n.wallet),
                  subtitle: Text(l10n.walletLater),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
