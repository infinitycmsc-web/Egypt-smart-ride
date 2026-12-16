import 'package:flutter/material.dart';

import '../../core/design_system.dart';
import '../../core/l10n_labels.dart';
import '../../core/money.dart';
import '../../data/firebase_bootstrap.dart';
import '../../data/firestore_ride_service.dart';
import '../../data/repositories.dart';
import '../../l10n/generated/app_localizations.dart';
import '../../models/ride.dart';
import '../../models/ride_status.dart';

/// سجل رحلات الراكب: من Firestore لو Firebase شغال، وإلا من الطبقة التجريبية.
class RiderHistoryScreen extends StatefulWidget {
  const RiderHistoryScreen({super.key});

  @override
  State<RiderHistoryScreen> createState() => _RiderHistoryScreenState();
}

class _RiderHistoryScreenState extends State<RiderHistoryScreen> {
  late final Future<List<Ride>> _future = rideRepository.history();
  final FirestoreRideService _service = FirestoreRideService();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    if (FirebaseBootstrap.ready) {
      return Scaffold(
        appBar: AppBar(title: Text(l10n.historyTitle)),
        body: StreamBuilder<List<LiveRide>>(
          stream: _service.watchRiderRides(),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            }
            final rides = snapshot.data ?? const <LiveRide>[];
            if (rides.isEmpty) {
              return _empty(l10n.historyEmpty);
            }
            return ListView.separated(
              padding: const EdgeInsets.all(AppSpacing.md),
              itemCount: rides.length,
              separatorBuilder: (_, __) => const SizedBox(height: AppSpacing.sm),
              itemBuilder: (context, index) {
                final ride = rides[index];
                return Card(
                  child: Padding(
                    padding: const EdgeInsets.all(AppSpacing.md),
                    child: Row(
                      children: [
                        _statusDot(ride.status),
                        const SizedBox(width: AppSpacing.sm),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                ride.dropoff.label.isEmpty
                                    ? 'رحلة'
                                    : ride.dropoff.label,
                                style: AppType.section
                                    .copyWith(color: AppColors.ink),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                              const SizedBox(height: 2),
                              Text(
                                '${rideStatusLabel(l10n, ride.status)} · '
                                '${ride.distanceKm.toStringAsFixed(1)} كم',
                                style: AppType.caption
                                    .copyWith(color: AppColors.inkMuted),
                              ),
                            ],
                          ),
                        ),
                        Text(
                          Money.formatEgp(ride.fareEgp),
                          style: AppType.title.copyWith(color: AppColors.navy),
                        ),
                      ],
                    ),
                  ),
                );
              },
            );
          },
        ),
      );
    }
    return Scaffold(
      appBar: AppBar(title: Text(l10n.historyTitle)),
      body: FutureBuilder<List<Ride>>(
        future: _future,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          final rides = snapshot.data ?? const <Ride>[];
          if (rides.isEmpty) return _empty(l10n.historyEmpty);
          return ListView.separated(
            padding: const EdgeInsets.all(AppSpacing.md),
            itemCount: rides.length,
            separatorBuilder: (_, __) => const SizedBox(height: AppSpacing.sm),
            itemBuilder: (context, index) {
              final ride = rides[index];
              return Card(
                child: ListTile(
                  leading: const Icon(
                    Icons.local_taxi_outlined,
                    color: AppColors.navy,
                  ),
                  title: Text(
                    ride.dropoff.label,
                    style: AppType.section.copyWith(color: AppColors.ink),
                  ),
                  subtitle: Text(
                    l10n.tripSubtitle(
                      rideStatusLabel(l10n, ride.status),
                      ride.quote.distanceKm.toStringAsFixed(1),
                    ),
                    style: AppType.caption.copyWith(color: AppColors.inkMuted),
                  ),
                  trailing: Text(
                    Money.formatEgp(ride.quote.fareEgp),
                    style: AppType.title.copyWith(color: AppColors.navy),
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }

  Widget _empty(String message) => Center(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.receipt_long_outlined,
                size: 48,
                color: AppColors.inkMuted,
              ),
              const SizedBox(height: AppSpacing.md),
              Text(
                message,
                textAlign: TextAlign.center,
                style: AppType.body.copyWith(color: AppColors.inkMuted),
              ),
            ],
          ),
        ),
      );

  Widget _statusDot(RideStatus status) {
    final color = status == RideStatus.completed
        ? AppColors.success
        : status.isTerminal
            ? AppColors.danger
            : AppColors.blue;
    return Container(
      width: 10,
      height: 10,
      decoration: BoxDecoration(color: color, shape: BoxShape.circle),
    );
  }
}
