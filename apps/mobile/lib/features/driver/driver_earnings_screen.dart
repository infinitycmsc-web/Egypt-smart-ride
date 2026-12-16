import 'package:flutter/material.dart';

import '../../core/design_system.dart';
import '../../core/money.dart';
import '../../data/firebase_bootstrap.dart';
import '../../data/firestore_ride_service.dart';
import '../../l10n/generated/app_localizations.dart';
import '../../models/ride_status.dart';

/// أرباح السائق: ملخص اليوم من رحلات Firestore الحقيقية.
class DriverEarningsScreen extends StatefulWidget {
  const DriverEarningsScreen({super.key});

  @override
  State<DriverEarningsScreen> createState() => _DriverEarningsScreenState();
}

class _DriverEarningsScreenState extends State<DriverEarningsScreen> {
  final FirestoreRideService _service = FirestoreRideService();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    if (!FirebaseBootstrap.ready) {
      return Scaffold(
        appBar: AppBar(title: Text(l10n.earningsTitle)),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: Text(
              'الأرباح بتتحسب من الرحلات الحقيقية. Firebase مش شغال دلوقتي.',
              textAlign: TextAlign.center,
              style: AppType.body.copyWith(color: AppColors.inkMuted),
            ),
          ),
        ),
      );
    }
    return Scaffold(
      appBar: AppBar(title: Text(l10n.earningsTitle)),
      body: StreamBuilder<List<LiveRide>>(
        stream: _service.watchDriverRides(),
        builder: (context, snapshot) {
          final rides = snapshot.data ?? const <LiveRide>[];
          final now = DateTime.now();
          final today = rides.where((ride) {
            final at = ride.createdAt;
            return ride.status == RideStatus.completed &&
                at != null &&
                at.year == now.year &&
                at.month == now.month &&
                at.day == now.day;
          }).toList();
          final todayTotal =
              today.fold<num>(0, (sum, ride) => sum + ride.fareEgp);
          final allCompleted =
              rides.where((ride) => ride.status == RideStatus.completed).length;
          return ListView(
            padding: const EdgeInsets.all(AppSpacing.md),
            children: [
              Card(
                color: AppColors.navy,
                child: Padding(
                  padding: const EdgeInsets.all(AppSpacing.lg),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        l10n.todayEarnings,
                        style: AppType.body.copyWith(color: Colors.white70),
                      ),
                      const SizedBox(height: AppSpacing.xs),
                      Text(
                        Money.formatEgp(todayTotal),
                        style: AppType.fare.copyWith(color: AppColors.yellow),
                      ),
                      const SizedBox(height: AppSpacing.xs),
                      Text(
                        '${today.length} رحلة النهاردة · $allCompleted رحلة مكتملة',
                        style: AppType.caption.copyWith(color: Colors.white70),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              Text(
                l10n.tripLog,
                style: AppType.section.copyWith(color: AppColors.ink),
              ),
              const SizedBox(height: AppSpacing.sm),
              if (rides.isEmpty)
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(AppSpacing.md),
                    child: Text(
                      l10n.tripLogEmpty,
                      style: AppType.body.copyWith(color: AppColors.inkMuted),
                    ),
                  ),
                )
              else
                for (final ride in rides.take(20))
                  Card(
                    margin: const EdgeInsets.only(bottom: AppSpacing.sm),
                    child: ListTile(
                      leading: Icon(
                        ride.status == RideStatus.completed
                            ? Icons.check_circle
                            : Icons.timelapse,
                        color: ride.status == RideStatus.completed
                            ? AppColors.success
                            : AppColors.blue,
                      ),
                      title: Text(
                        ride.dropoff.label.isEmpty
                            ? 'رحلة'
                            : ride.dropoff.label,
                        style: AppType.body.copyWith(color: AppColors.ink),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      subtitle: Text(
                        '${ride.distanceKm.toStringAsFixed(1)} كم',
                        style:
                            AppType.caption.copyWith(color: AppColors.inkMuted),
                      ),
                      trailing: Text(
                        Money.formatEgp(ride.fareEgp),
                        style: AppType.title.copyWith(color: AppColors.navy),
                      ),
                    ),
                  ),
            ],
          );
        },
      ),
    );
  }
}
