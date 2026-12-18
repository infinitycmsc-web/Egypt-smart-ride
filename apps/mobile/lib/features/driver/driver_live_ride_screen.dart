import 'package:flutter/material.dart';

import '../../core/design_system.dart';
import '../../core/money.dart';
import '../../data/firestore_ride_service.dart';
import '../../models/parcel.dart';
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

  /// تأكيد تسليم الطرد: السائق يكتب الكود اللي معاه المستلم.
  Future<void> _confirmDelivery(LiveRide ride) async {
    final controller = TextEditingController();
    final code = await showDialog<String>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('كود التسليم'),
        content: TextField(
          controller: controller,
          keyboardType: TextInputType.number,
          textDirection: TextDirection.ltr,
          decoration: const InputDecoration(hintText: '٦ أرقام'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('إلغاء'),
          ),
          FilledButton(
            onPressed: () =>
                Navigator.of(dialogContext).pop(controller.text.trim()),
            child: const Text('تسليم'),
          ),
        ],
      ),
    );
    if (code == null || code.isEmpty) return;
    setState(() => _busy = true);
    var ok = false;
    try {
      // الكود بيتقارن في قواعد Firestore نفسها؛ السائق ما بيشوفوش أبدا.
      ok = await _service.verifyDeliveryCode(
        rideId: ride.id,
        code: code,
      );
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(error.toString())));
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
    if (!ok) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('الكود غلط. اتأكد من المستلم.')),
        );
      }
      return;
    }
    await _moveTo(RideStatus.completed);
  }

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
                      if (ride.isParcel) ...[
                        const Divider(height: 24),
                        Text(
                          'طرد · '
                          '${ParcelKindLabel.fromName(ride.parcelKind).label('ar')}'
                          ' · '
                          '${ParcelSizeLabel.fromName(ride.parcelSize).label('ar')}',
                          style: AppType.section.copyWith(color: AppColors.navy),
                        ),
                        // اسم المستلم ورقمه في مستند خاص يقراه الراكب
                        // والسائق المسند بس، مش في مستند الرحلة العام.
                        StreamBuilder<Map<String, dynamic>?>(
                          stream: _service.watchParcelDetails(ride.id),
                          builder: (context, snapshot) {
                            final details = snapshot.data;
                            if (details == null) {
                              return const Padding(
                                padding: EdgeInsets.only(top: AppSpacing.xs),
                                child: Text(
                                  'بيانات المستلم بتتحمّل…',
                                  style: TextStyle(fontSize: 12),
                                ),
                              );
                            }
                            final name =
                                (details['recipientName'] as String?) ?? '';
                            final phone =
                                (details['recipientPhone'] as String?) ?? '';
                            final notes = (details['notes'] as String?) ?? '';
                            return Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const SizedBox(height: AppSpacing.xs),
                                Text('المستلم: $name', style: AppType.body),
                                Text(
                                  phone,
                                  textDirection: TextDirection.ltr,
                                  style: AppType.body,
                                ),
                                if (notes.isNotEmpty) ...[
                                  const SizedBox(height: AppSpacing.xs),
                                  Text(
                                    'ملاحظات: $notes',
                                    style: AppType.caption.copyWith(
                                      color: AppColors.inkMuted,
                                    ),
                                  ),
                                ],
                              ],
                            );
                          },
                        ),
                      ],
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
                  onPressed: _busy
                      ? null
                      : (ride.isParcel && next == RideStatus.completed
                          ? () => _confirmDelivery(ride)
                          : () => _moveTo(next)),
                  child: Text(
                    ride.isParcel && next == RideStatus.completed
                        ? 'تسليم الطرد للمستلم'
                        : (_nextLabels[next] ?? 'الخطوة التالية'),
                  ),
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
