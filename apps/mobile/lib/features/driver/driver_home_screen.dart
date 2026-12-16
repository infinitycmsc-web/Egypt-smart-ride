import 'package:flutter/material.dart';

import '../../core/design_system.dart';
import '../../core/money.dart';
import '../../data/firebase_bootstrap.dart';
import '../../data/firestore_ride_service.dart';
import '../../l10n/generated/app_localizations.dart';
import '../shared/demo_banner.dart';
import '../shared/placeholder_map.dart';
import 'driver_documents_screen.dart';
import 'driver_live_ride_screen.dart';

/// شاشة السائق: حالة الاستقبال، والطلبات المفتوحة الحقيقية من Firestore.
class DriverHomeScreen extends StatefulWidget {
  const DriverHomeScreen({super.key});

  @override
  State<DriverHomeScreen> createState() => _DriverHomeScreenState();
}

class _DriverHomeScreenState extends State<DriverHomeScreen> {
  final FirestoreRideService _service = FirestoreRideService();
  bool _online = false;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    // حالة الاستقبال مايصحّش تفضل مفتوحة من تشغيل قديم: نبدأ أوفلاين،
    // والسائق يفعّلها بنفسه لما يكون جاهز فعلا.
    if (FirebaseBootstrap.ready) {
      _service.setDriverOnline(false).catchError((Object error) {
        debugPrint('reset online failed: $error');
      });
    }
  }

  Future<void> _toggleOnline(bool value) async {
    setState(() => _online = value);
    if (!FirebaseBootstrap.ready) return;
    try {
      await _service.setDriverOnline(value);
    } catch (error) {
      if (mounted) {
        setState(() => _online = !value);
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(error.toString())));
      }
    }
  }

  Future<void> _accept(LiveRide ride, Map<String, dynamic>? profile) async {
    setState(() => _busy = true);
    try {
      await _service.acceptRide(
        rideId: ride.id,
        driverName: (profile?['name'] as String?) ?? 'سائق',
        vehicleModel: (profile?['vehicleModel'] as String?) ?? '',
        plate: (profile?['plate'] as String?) ?? '',
      );
      if (!mounted) return;
      await Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (_) => DriverLiveRideScreen(rideId: ride.id),
        ),
      );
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
    final l10n = AppLocalizations.of(context);
    if (!FirebaseBootstrap.ready) {
      return _demoHome(context, l10n);
    }
    return StreamBuilder<Map<String, dynamic>?>(
      stream: _service.watchDriverProfile(),
      builder: (context, profileSnapshot) {
        final profile = profileSnapshot.data;
        final status = profile?['status'] as String?;
        final approved = status == 'approved';
        if (profile != null && profile['isOnline'] is bool) {
          _online = profile['isOnline'] as bool;
        }
        return Scaffold(
          appBar: AppBar(title: Text(l10n.driverRequestsTitle)),
          body: ListView(
            padding: const EdgeInsets.all(AppSpacing.md),
            children: [
              if (status == null || !approved)
                Card(
                  color: AppColors.yellow.withValues(alpha: 0.14),
                  child: ListTile(
                    leading: const Icon(Icons.badge_outlined,
                        color: AppColors.navy),
                    title: Text(
                      status == 'pending'
                          ? 'مستنداتك تحت المراجعة'
                          : 'لازم ترفع مستنداتك الأول',
                      style: AppType.section.copyWith(color: AppColors.ink),
                    ),
                    subtitle: Text(
                      'الطلبات بتظهر للسائق بعد اعتماد الإدارة',
                      style: AppType.caption
                          .copyWith(color: AppColors.inkMuted),
                    ),
                    trailing: TextButton(
                      onPressed: () => Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => const DriverDocumentsScreen(),
                        ),
                      ),
                      child: const Text('المستندات'),
                    ),
                  ),
                ),
              if (approved)
                StreamBuilder<LiveRide?>(
                  stream: _service.watchActiveRide(asDriver: true),
                  builder: (context, activeSnapshot) {
                    final active = activeSnapshot.data;
                    if (active == null) return const SizedBox.shrink();
                    return Padding(
                      padding: const EdgeInsets.only(bottom: AppSpacing.md),
                      child: Card(
                        color: AppColors.yellow,
                        child: ListTile(
                          leading: const Icon(
                            Icons.local_taxi,
                            color: AppColors.navyDark,
                          ),
                          title: Text(
                            'عندك رحلة شغالة',
                            style: AppType.section
                                .copyWith(color: AppColors.navyDark),
                          ),
                          subtitle: Text(
                            active.dropoff.label,
                            style: AppType.caption
                                .copyWith(color: AppColors.navyDark),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          trailing: const Icon(
                            Icons.chevron_left,
                            color: AppColors.navyDark,
                          ),
                          onTap: () => Navigator.of(context).push(
                            MaterialPageRoute<void>(
                              builder: (_) =>
                                  DriverLiveRideScreen(rideId: active.id),
                            ),
                          ),
                        ),
                      ),
                    );
                  },
                ),
              const SizedBox(height: AppSpacing.md),
              Card(
                child: SwitchListTile(
                  value: _online,
                  onChanged: approved ? _toggleOnline : null,
                  title: Text(_online ? l10n.online : l10n.offline),
                  subtitle: Text(
                    _online ? l10n.onlineSubtitle : l10n.offlineSubtitle,
                  ),
                  secondary: Icon(
                    _online ? Icons.wifi_tethering : Icons.wifi_tethering_off,
                    color: _online ? AppColors.success : AppColors.inkMuted,
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              const PlaceholderMap(height: 150, caption: 'خريطة المنطقة'),
              const SizedBox(height: AppSpacing.md),
              Text(
                'طلبات مفتوحة',
                style: AppType.section.copyWith(color: AppColors.ink),
              ),
              const SizedBox(height: AppSpacing.sm),
              if (!approved)
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(AppSpacing.md),
                    child: Text(
                      'بعد الاعتماد هتلاقي طلبات الركاب هنا لحظة بلحظة.',
                      style: AppType.body.copyWith(color: AppColors.inkMuted),
                    ),
                  ),
                )
              else if (!_online)
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(AppSpacing.md),
                    child: Text(
                      'فعّل الاستقبال عشان تشوف الطلبات.',
                      style: AppType.body.copyWith(color: AppColors.inkMuted),
                    ),
                  ),
                )
              else
                StreamBuilder<List<LiveRide>>(
                  stream: _service.watchOpenRides(),
                  builder: (context, ridesSnapshot) {
                    final rides = ridesSnapshot.data ?? const <LiveRide>[];
                    if (ridesSnapshot.connectionState ==
                        ConnectionState.waiting) {
                      return const Center(child: CircularProgressIndicator());
                    }
                    if (rides.isEmpty) {
                      return Card(
                        child: Padding(
                          padding: const EdgeInsets.all(AppSpacing.md),
                          child: Text(
                            'مفيش طلبات دلوقتي. سيبك من الشاشة دي مفتوحة والطلب هيظهر لوحده.',
                            style: AppType.body
                                .copyWith(color: AppColors.inkMuted),
                          ),
                        ),
                      );
                    }
                    return Column(
                      children: [
                        for (final ride in rides)
                          Card(
                            child: Padding(
                              padding: const EdgeInsets.all(AppSpacing.md),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      Text(
                                        '${ride.distanceKm.toStringAsFixed(1)} كم · ${ride.durationMinutes} دقيقة',
                                        style: AppType.caption.copyWith(
                                          color: AppColors.inkMuted,
                                        ),
                                      ),
                                      Text(
                                        Money.formatEgp(ride.fareEgp),
                                        style: AppType.title.copyWith(
                                          color: AppColors.navy,
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: AppSpacing.sm),
                                  Text(ride.pickup.label, style: AppType.body),
                                  Text(
                                    ride.dropoff.label,
                                    style: AppType.body.copyWith(
                                      color: AppColors.inkMuted,
                                    ),
                                  ),
                                  const SizedBox(height: AppSpacing.md),
                                  FilledButton(
                                    onPressed: _busy
                                        ? null
                                        : () => _accept(ride, profile),
                                    child: Text(l10n.acceptRequest),
                                  ),
                                ],
                              ),
                            ),
                          ),
                      ],
                    );
                  },
                ),
            ],
          ),
        );
      },
    );
  }

  /// نفس الشاشة القديمة بالوضع التجريبي لو Firebase لم يشتغل.
  Widget _demoHome(BuildContext context, AppLocalizations l10n) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(l10n.driverRequestsTitle)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const DemoBanner(),
          const SizedBox(height: 16),
          PlaceholderMap(height: 180, caption: l10n.mapArea),
          const SizedBox(height: 16),
          Text(l10n.demoRequest, style: theme.textTheme.titleMedium),
          const SizedBox(height: 8),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Text(
                'الوضع التجريبي: Firebase لم يشتغل، والطلبات مش حقيقية.',
                style: theme.textTheme.bodySmall,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
