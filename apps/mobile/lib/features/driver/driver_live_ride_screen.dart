import 'package:flutter/material.dart';

import '../../core/design_system.dart';
import '../../core/money.dart';
import '../../data/firestore_ride_service.dart';
import '../../models/ride_status.dart';

/// رحلة السائق الحقيقية: يحرك حالتها خطوة بخطوة، وكل خطوة تتسجل في Firestore.
class DriverLiveRideScreen extends StatefulWidget {
  const DriverLiveRideScreen({super.key, required this.rideId});

  final String rideId;

  @override
  State<DriverLiveRideScreen> createState() => _DriverLiveRideScreenState();
}

class _DriverLiveRideScreenState extends State<DriverLiveRideScreen> {
  final FirestoreRideService _service = FirestoreRideService();
  bool _busy = false;

  static const Map<RideStatus, String> _labels = {
    RideStatus.assigned: 'اتقبلت الرحلة',
    RideStatus.driverArriving: 'في الطريق للراكب',
    RideStatus.inProgress: 'الرحلة بدأت',
    RideStatus.completed: 'الرحلة خلصت',
    RideStatus.cancelled: 'ملغية',
  };

  static const Map<RideStatus, String> _nextLabels = {
    RideStatus.driverArriving: 'بدأت التحرك للراكب',
    RideStatus.inProgress: 'وصلت وبدأت الرحلة',
    RideStatus.completed: 'أنهيت الرحلة',
  };

  Future<void> _moveTo(RideStatus next) async {
    setState(() => _busy = true);
    try {
      await _service.moveTo(rideId: widget.rideId, next: next);
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(error.toString())));
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('الرحلة الحالية')),
      body: StreamBuilder<LiveRide?>(
        stream: _service.watchRide(widget.rideId),
        builder: (context, snapshot) {
          final ride = snapshot.data;
          if (ride == null) {
            return const Center(child: CircularProgressIndicator());
          }
          final next = _nextFor(ride.status);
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
                        _labels[ride.status] ?? ride.status.name,
                        style: AppType.title.copyWith(color: AppColors.navy),
                      ),
                      const SizedBox(height: AppSpacing.md),
                      Text(ride.pickup.label, style: AppType.body),
                      Text(
                        ride.dropoff.label,
                        style: AppType.body.copyWith(color: AppColors.inkMuted),
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      Text(
                        '${ride.distanceKm.toStringAsFixed(1)} كم · '
                        '${ride.durationMinutes} دقيقة',
                        style: AppType.caption
                            .copyWith(color: AppColors.inkMuted),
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
              if (ride.status == RideStatus.cancelled)
                Card(
                  color: AppColors.danger.withValues(alpha: 0.1),
                  child: ListTile(
                    leading: const Icon(
                      Icons.cancel_outlined,
                      color: AppColors.danger,
                    ),
                    title: Text(
                      'الراكب لغى الرحلة',
                      style: AppType.section.copyWith(color: AppColors.danger),
                    ),
                    subtitle: Text(
                      'مش محتاج تعمل حاجة، وترجع للطلبات لما تكون جاهز.',
                      style: AppType.caption
                          .copyWith(color: AppColors.inkMuted),
                    ),
                    trailing: TextButton(
                      onPressed: () => Navigator.of(context).maybePop(),
                      child: const Text('رجوع'),
                    ),
                  ),
                ),
              const SizedBox(height: AppSpacing.lg),
              if (next != null)
                FilledButton(
                  onPressed: _busy ? null : () => _moveTo(next),
                  child: Text(_nextLabels[next] ?? 'الخطوة التالية'),
                ),
              const SizedBox(height: AppSpacing.sm),
              if (!ride.status.isTerminal)
                OutlinedButton(
                  onPressed: _busy
                      ? null
                      : () => _moveTo(RideStatus.cancelled),
                  child: const Text('إلغاء'),
                ),
            ],
          );
        },
      ),
    );
  }

  RideStatus? _nextFor(RideStatus status) {
    switch (status) {
      case RideStatus.assigned:
        return RideStatus.driverArriving;
      case RideStatus.driverArriving:
        return RideStatus.inProgress;
      case RideStatus.inProgress:
        return RideStatus.completed;
      default:
        return null;
    }
  }
}
