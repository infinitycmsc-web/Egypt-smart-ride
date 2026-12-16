import 'dart:async';

import 'package:flutter/material.dart';

import '../../core/design_system.dart';
import '../../core/l10n_labels.dart';
import '../../core/money.dart';
import '../../data/firestore_ride_service.dart';
import '../../l10n/generated/app_localizations.dart';
import '../../models/ride_status.dart';

/// متابعة الرحلة الحقيقية من Firestore: الحالة تتحدث لحظيا على الجهاز،
/// وبيانات السائق تظهر بمجرد قبوله.
class RiderLiveTrackingScreen extends StatefulWidget {
  const RiderLiveTrackingScreen({super.key, required this.rideId});

  final String rideId;

  @override
  State<RiderLiveTrackingScreen> createState() => _RiderLiveTrackingScreenState();
}

class _RiderLiveTrackingScreenState extends State<RiderLiveTrackingScreen> {
  final FirestoreRideService _service = FirestoreRideService();
  bool _cancelling = false;
  Timer? _ticker;

  @override
  void initState() {
    super.initState();
    // مؤشر بسيط بيحدّث الشاشة كل 20 ثانية عشان رسالة "مفيش سائق" تظهر
    // لو الطلب قعد فترة من غير قبول.
    _ticker = Timer.periodic(const Duration(seconds: 20), (_) {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _ticker?.cancel();
    super.dispose();
  }

  Future<void> _cancel() async {
    setState(() => _cancelling = true);
    try {
      await _service.moveTo(
        rideId: widget.rideId,
        next: RideStatus.cancelled,
      );
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(error.toString())));
      }
    } finally {
      if (mounted) setState(() => _cancelling = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(l10n.trackingTitle)),
      body: StreamBuilder<LiveRide?>(
        stream: _service.watchRide(widget.rideId),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          final ride = snapshot.data;
          if (ride == null) {
            return Center(
              child: Text(l10n.actionNotReady(l10n.trackingTitle)),
            );
          }
          return ListView(
            padding: const EdgeInsets.all(AppSpacing.md),
            children: [
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(AppSpacing.md),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        l10n.rideStatus,
                        style: AppType.section.copyWith(color: AppColors.ink),
                      ),
                      const SizedBox(height: AppSpacing.xs),
                      Text(
                        rideStatusLabel(l10n, ride.status),
                        style: AppType.title.copyWith(color: AppColors.navy),
                      ),
                      const SizedBox(height: AppSpacing.md),
                      for (final step in RideStatus.happyPath)
                        _Step(
                          label: rideStatusLabel(l10n, step),
                          done: RideStatus.happyPath.indexOf(step) <=
                              RideStatus.happyPath.indexOf(ride.status),
                        ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(AppSpacing.md),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(ride.pickup.label, style: AppType.body),
                      const SizedBox(height: AppSpacing.xs),
                      Text(
                        ride.dropoff.label,
                        style: AppType.body.copyWith(color: AppColors.inkMuted),
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      Text(
                        '${ride.distanceKm.toStringAsFixed(1)} كم · '
                        '${ride.durationMinutes} دقيقة',
                        style: AppType.caption.copyWith(
                          color: AppColors.inkMuted,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      Text(
                        Money.formatEgp(ride.fareEgp),
                        style: AppType.fare.copyWith(
                          color: AppColors.navy,
                          fontSize: 28,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              if (ride.driverId != null)
                Card(
                  child: ListTile(
                    leading: const CircleAvatar(
                      backgroundColor: AppColors.navy,
                      child: Icon(Icons.person, color: Colors.white),
                    ),
                    title: Text(ride.driverName ?? 'السائق'),
                    subtitle: Text(
                      '${ride.vehicleModel ?? ''} · ${ride.plate ?? ''}',
                    ),
                    trailing: const Icon(Icons.call_outlined),
                  ),
                )
              else
                Card(
                  child: ListTile(
                    leading: Icon(
                      _waitedTooLong(ride) ? Icons.info_outline : Icons.search,
                      color: _waitedTooLong(ride)
                          ? AppColors.danger
                          : AppColors.blue,
                    ),
                    title: Text(
                      _waitedTooLong(ride)
                          ? 'مفيش سائق قبل الطلب لسه'
                          : 'بندور على سائق قريب',
                      style: AppType.body,
                    ),
                    subtitle: Text(
                      _waitedTooLong(ride)
                          ? 'الطلب لسه مفتوح. لو مش عايز تستنى، الغي الطلب وجرب تاني بعد شوية.'
                          : 'أول سائق يقبل الطلب هتشوف بياناته وعربيته هنا',
                      style: AppType.caption.copyWith(
                        color: _waitedTooLong(ride)
                            ? AppColors.danger
                            : AppColors.inkMuted,
                      ),
                    ),
                  ),
                ),
              const SizedBox(height: AppSpacing.lg),
              if (!ride.status.isTerminal)
                OutlinedButton(
                  onPressed: _cancelling ? null : _cancel,
                  child: Text(_cancelling ? '...' : 'إلغاء الرحلة'),
                ),
            ],
          );
        },
      ),
    );
  }
}

/// هل الطلب قعد أكتر من ٣ دقايق من غير قبول؟
bool _waitedTooLong(LiveRide ride) {
  final created = ride.createdAt;
  if (created == null) return false;
  final waiting = ride.status == RideStatus.searching ||
      ride.status == RideStatus.offered;
  return waiting && DateTime.now().difference(created).inMinutes >= 3;
}

class _Step extends StatelessWidget {
  const _Step({required this.label, required this.done});

  final String label;
  final bool done;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Icon(
            done ? Icons.check_circle : Icons.radio_button_unchecked,
            size: 18,
            color: done ? AppColors.success : AppColors.line,
          ),
          const SizedBox(width: AppSpacing.sm),
          Flexible(child: Text(label, style: AppType.body)),
        ],
      ),
    );
  }
}
