import 'package:flutter/material.dart';

import '../../core/l10n_labels.dart';
import '../../core/money.dart';
import '../../l10n/generated/app_localizations.dart';
import '../../models/ride.dart';
import '../../models/ride_status.dart';

/// متابعة الرحلة: حالة الرحلة والسائق وأزرار المشاركة والطوارئ.
class RiderTrackingScreen extends StatelessWidget {
  const RiderTrackingScreen({super.key, required this.ride});

  final Ride ride;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context);
    final driver = ride.driver;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.trackingTitle)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(l10n.rideStatus, style: theme.textTheme.titleMedium),
                  const SizedBox(height: 4),
                  Text(
                    rideStatusLabel(l10n, ride.status),
                    style: theme.textTheme.headlineSmall
                        ?.copyWith(color: theme.colorScheme.primary),
                  ),
                  const SizedBox(height: 12),
                  for (final step in RideStatus.happyPath)
                    _StatusRow(
                      label: rideStatusLabel(l10n, step),
                      done: RideStatus.happyPath.indexOf(step) <=
                          RideStatus.happyPath.indexOf(ride.status),
                    ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          if (driver != null)
            Card(
              child: ListTile(
                leading: const CircleAvatar(child: Icon(Icons.person)),
                title: Text(
                  driver.name.isEmpty ? l10n.demoDriverName : driver.name,
                ),
                subtitle: Text(
                  '${driver.vehicleModel} · ${driver.plate} · ${driver.rating}',
                ),
                trailing: Text(
                  Money.formatEgp(ride.quote.fareEgp),
                  style: theme.textTheme.titleMedium,
                ),
              ),
            ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () => _notReady(context, l10n.shareRide),
                  icon: const Icon(Icons.share_outlined),
                  label: Text(l10n.shareRide),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () => _notReady(context, l10n.callDriver),
                  icon: const Icon(Icons.call_outlined),
                  label: Text(l10n.callDriver),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          FilledButton.tonalIcon(
            onPressed: () => _notReady(context, l10n.emergency),
            icon: const Icon(Icons.emergency_outlined),
            label: Text(l10n.emergency),
          ),
          const SizedBox(height: 16),
          Text(
            l10n.trackingNote,
            textAlign: TextAlign.center,
            style: theme.textTheme.bodySmall,
          ),
        ],
      ),
    );
  }

  void _notReady(BuildContext context, String action) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(AppLocalizations.of(context).actionNotReady(action)),
      ),
    );
  }
}

class _StatusRow extends StatelessWidget {
  const _StatusRow({required this.label, required this.done});

  final String label;
  final bool done;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Icon(
            done ? Icons.check_circle : Icons.radio_button_unchecked,
            size: 18,
            color: done ? scheme.primary : scheme.outline,
          ),
          const SizedBox(width: 8),
          Flexible(child: Text(label)),
        ],
      ),
    );
  }
}
