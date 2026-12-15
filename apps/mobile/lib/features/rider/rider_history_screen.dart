import 'package:flutter/material.dart';

import '../../core/l10n_labels.dart';
import '../../core/money.dart';
import '../../data/repositories.dart';
import '../../l10n/generated/app_localizations.dart';
import '../../models/ride.dart';

/// سجل رحلات الراكب.
class RiderHistoryScreen extends StatefulWidget {
  const RiderHistoryScreen({super.key});

  @override
  State<RiderHistoryScreen> createState() => _RiderHistoryScreenState();
}

class _RiderHistoryScreenState extends State<RiderHistoryScreen> {
  late final Future<List<Ride>> _future = rideRepository.history();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(l10n.historyTitle)),
      body: FutureBuilder<List<Ride>>(
        future: _future,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          final rides = snapshot.data ?? const <Ride>[];
          if (rides.isEmpty) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Text(
                  l10n.historyEmpty,
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodyMedium,
                ),
              ),
            );
          }
          return ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: rides.length,
            separatorBuilder: (_, __) => const SizedBox(height: 8),
            itemBuilder: (context, index) {
              final ride = rides[index];
              return Card(
                child: ListTile(
                  leading: const Icon(Icons.local_taxi_outlined),
                  title: Text(l10n.destinationDemo),
                  subtitle: Text(l10n.tripSubtitle(
                    rideStatusLabel(l10n, ride.status),
                    ride.quote.distanceKm.toString(),
                  )),
                  trailing: Text(Money.formatEgp(ride.quote.fareEgp)),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
