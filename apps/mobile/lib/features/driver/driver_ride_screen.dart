import 'package:flutter/material.dart';

import '../../core/l10n_labels.dart';
import '../../core/money.dart';
import '../../l10n/generated/app_localizations.dart';
import '../../models/ride_status.dart';

/// شاشة الرحلة الجارية للسائق: خطوات الحالة والأرباح المتوقعة.
class DriverRideScreen extends StatefulWidget {
  const DriverRideScreen({super.key});

  @override
  State<DriverRideScreen> createState() => _DriverRideScreenState();
}

class _DriverRideScreenState extends State<DriverRideScreen> {
  RideStatus _status = RideStatus.assigned;

  void _advance() {
    setState(() {
      _status = _status == RideStatus.assigned
          ? RideStatus.driverArriving
          : _status == RideStatus.driverArriving
              ? RideStatus.inProgress
              : RideStatus.completed;
    });
  }

  String? _nextActionLabel(AppLocalizations l10n) {
    switch (_status) {
      case RideStatus.assigned:
        return l10n.arrivedAtPickup;
      case RideStatus.driverArriving:
        return l10n.startRide;
      case RideStatus.inProgress:
        return l10n.finishRide;
      default:
        return null;
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context);
    final nextAction = _nextActionLabel(l10n);
    return Scaffold(
      appBar: AppBar(title: Text(l10n.currentRideTitle)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(l10n.currentStatus, style: theme.textTheme.titleMedium),
                  const SizedBox(height: 4),
                  Text(
                    rideStatusLabel(l10n, _status),
                    style: theme.textTheme.headlineSmall
                        ?.copyWith(color: theme.colorScheme.primary),
                  ),
                  const SizedBox(height: 12),
                  Text(l10n.fareShown(Money.formatEgp(52))),
                  Text(l10n.commissionNote),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          for (final step in RideStatus.happyPath)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: Row(
                children: [
                  Icon(
                    RideStatus.happyPath.indexOf(step) <=
                            RideStatus.happyPath.indexOf(_status)
                        ? Icons.check_circle
                        : Icons.radio_button_unchecked,
                    size: 18,
                    color: theme.colorScheme.primary,
                  ),
                  const SizedBox(width: 8),
                  Flexible(child: Text(rideStatusLabel(l10n, step))),
                ],
              ),
            ),
          const SizedBox(height: 24),
          if (nextAction != null)
            FilledButton(onPressed: _advance, child: Text(nextAction))
          else
            Text(
              l10n.rideFinished,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium,
            ),
        ],
      ),
    );
  }
}
