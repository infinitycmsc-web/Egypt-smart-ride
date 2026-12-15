import 'package:flutter/material.dart';

import '../../core/money.dart';
import '../../l10n/generated/app_localizations.dart';
import '../shared/demo_banner.dart';
import '../shared/placeholder_map.dart';
import 'driver_ride_screen.dart';

/// شاشة السائق: حالة الاستقبال والطلب الحالي.
class DriverHomeScreen extends StatefulWidget {
  const DriverHomeScreen({super.key});

  @override
  State<DriverHomeScreen> createState() => _DriverHomeScreenState();
}

class _DriverHomeScreenState extends State<DriverHomeScreen> {
  bool _online = false;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(l10n.driverRequestsTitle)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const DemoBanner(),
          const SizedBox(height: 16),
          Card(
            child: SwitchListTile(
              value: _online,
              onChanged: (value) => setState(() => _online = value),
              title: Text(_online ? l10n.online : l10n.offline),
              subtitle: Text(_online ? l10n.onlineSubtitle : l10n.offlineSubtitle),
              secondary: Icon(
                _online ? Icons.wifi_tethering : Icons.wifi_tethering_off,
                color: _online ? theme.colorScheme.primary : theme.colorScheme.outline,
              ),
            ),
          ),
          const SizedBox(height: 16),
          PlaceholderMap(height: 180, caption: l10n.mapArea),
          const SizedBox(height: 16),
          Text(l10n.demoRequest, style: theme.textTheme.titleMedium),
          const SizedBox(height: 8),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(l10n.distanceLine('4.2', '12')),
                      Text(
                        Money.formatEgp(52),
                        style: theme.textTheme.titleMedium
                            ?.copyWith(fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text('${l10n.pickup}: ${l10n.pickupDemo}'),
                  Text('${l10n.destination}: ${l10n.destinationDemo}'),
                  const SizedBox(height: 12),
                  FilledButton(
                    onPressed: _online
                        ? () => Navigator.of(context).push(
                              MaterialPageRoute<void>(
                                builder: (_) => const DriverRideScreen(),
                              ),
                            )
                        : null,
                    child: Text(l10n.acceptRequest),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
