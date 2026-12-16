import 'package:flutter/material.dart';

import '../../core/design_system.dart';
import '../../core/l10n_labels.dart';
import '../../data/firebase_bootstrap.dart';
import '../../data/firestore_ride_service.dart';
import '../../l10n/generated/app_localizations.dart';
import '../shared/live_map_card.dart';
import 'rider_live_tracking_screen.dart';
import 'rider_request_screen.dart';

/// الشاشة الرئيسية للراكب بهوية RideEgypt الكحلية والصفراء.
class RiderHomeScreen extends StatefulWidget {
  const RiderHomeScreen({super.key});

  @override
  State<RiderHomeScreen> createState() => _RiderHomeScreenState();
}

class _RiderHomeScreenState extends State<RiderHomeScreen> {
  int _vehicleIndex = 1;
  bool _fixedFare = true;

  static const _vehicles = <_VehicleOption>[
    _VehicleOption('بريميوم', 'راحة وفخامة', Icons.directions_car_filled, 'حسب المسافة'),
    _VehicleOption('اقتصادية', 'اختيار عملي', Icons.directions_car, 'حسب المسافة'),
    _VehicleOption('ميني فان', 'مساحة أكبر', Icons.airport_shuttle, 'حسب المسافة'),
  ];

  Future<void> _openBooking() async {
    await Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => const RiderRequestScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.surfaceMuted,
      body: SafeArea(
        bottom: false,
        child: CustomScrollView(
          slivers: [
            SliverToBoxAdapter(child: _buildHeader()),
            SliverToBoxAdapter(child: _buildActiveRide()),
            SliverToBoxAdapter(child: _buildMapAndSearch()),
            SliverToBoxAdapter(child: _buildShortcuts()),
            SliverToBoxAdapter(child: _buildRideOptions()),
            SliverToBoxAdapter(child: _buildBookingButton()),
            const SliverToBoxAdapter(child: SizedBox(height: 22)),
          ],
        ),
      ),
    );
  }

  /// شريط الرحلة الجارية: يرجّعه لمتابعة رحلته لو خرج من الشاشة أو قفل التطبيق.
  Widget _buildActiveRide() {
    if (!FirebaseBootstrap.ready) return const SizedBox.shrink();
    final service = FirestoreRideService();
    final l10n = AppLocalizations.of(context);
    return StreamBuilder<LiveRide?>(
      stream: service.watchActiveRide(asDriver: false),
      builder: (context, snapshot) {
        final ride = snapshot.data;
        if (ride == null) return const SizedBox.shrink();
        return Padding(
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 0),
          child: Material(
            color: AppColors.yellow,
            borderRadius: BorderRadius.circular(AppSpacing.radiusCard),
            child: InkWell(
              borderRadius: BorderRadius.circular(AppSpacing.radiusCard),
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => RiderLiveTrackingScreen(rideId: ride.id),
                ),
              ),
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.md),
                child: Row(
                  children: [
                    const Icon(Icons.local_taxi, color: AppColors.navyDark),
                    const SizedBox(width: AppSpacing.sm),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'عندك رحلة جارية',
                            style: AppType.section
                                .copyWith(color: AppColors.navyDark),
                          ),
                          Text(
                            rideStatusLabel(l10n, ride.status),
                            style: AppType.caption
                                .copyWith(color: AppColors.navyDark),
                          ),
                        ],
                      ),
                    ),
                    Text(
                      'تابع',
                      style: AppType.section
                          .copyWith(color: AppColors.navyDark),
                    ),
                    const Icon(
                      Icons.chevron_left,
                      color: AppColors.navyDark,
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildHeader() {
    return Container(
      padding: const EdgeInsets.fromLTRB(18, 12, 18, 18),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topRight,
          end: Alignment.bottomLeft,
          colors: [AppColors.navyLight, AppColors.navy, AppColors.navyDark],
        ),
        borderRadius: BorderRadius.vertical(bottom: Radius.circular(28)),
      ),
      child: Row(
        children: [
          Container(
            width: 46,
            height: 46,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: .14),
              shape: BoxShape.circle,
              border: Border.all(color: Colors.white24),
            ),
            child: const Icon(Icons.person_rounded, color: Colors.white, size: 28),
          ),
          const SizedBox(width: 12),
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Text.rich(
                  TextSpan(children: [
                    TextSpan(text: 'Ride', style: TextStyle(color: Colors.white)),
                    TextSpan(text: 'Egypt', style: TextStyle(color: AppColors.yellow)),
                  ]),
                  style: TextStyle(fontSize: 25, fontWeight: FontWeight.w900, height: 1.1),
                ),
                SizedBox(height: 4),
                Text('رحلتك.. أسهل وأسرع', style: TextStyle(color: Colors.white70, fontSize: 12)),
              ],
            ),
          ),
          IconButton(
            tooltip: 'الإشعارات',
            onPressed: () {},
            icon: const Icon(Icons.notifications_none_rounded, color: Colors.white, size: 28),
          ),
        ],
      ),
    );
  }

  Widget _buildMapAndSearch() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(14, 14, 14, 0),
      child: SizedBox(
        height: 390,
        child: Stack(
          children: [
            Positioned.fill(
              child: ClipRRect(
                borderRadius: BorderRadius.circular(24),
                child: const LiveMapCard(height: 390),
              ),
            ),
            Positioned(
              top: 12,
              left: 12,
              right: 12,
              child: Material(
                color: Colors.white,
                elevation: 5,
                shadowColor: AppColors.navy.withValues(alpha: .12),
                borderRadius: BorderRadius.circular(20),
                child: Column(
                  children: [
                    _locationRow(
                      icon: Icons.near_me_rounded,
                      iconColor: AppColors.blue,
                      title: 'موقعي الحالي',
                      subtitle: 'تحديد موقع الانطلاق',
                      onTap: _openBooking,
                    ),
                    const Padding(
                      padding: EdgeInsets.symmetric(horizontal: 16),
                      child: Divider(height: 1),
                    ),
                    _locationRow(
                      icon: Icons.location_on_rounded,
                      iconColor: AppColors.danger,
                      title: 'إلى أين؟',
                      subtitle: 'اختار وجهتك',
                      onTap: _openBooking,
                    ),
                  ],
                ),
              ),
            ),
            Positioned(
              bottom: 14,
              right: 14,
              child: FloatingActionButton.small(
                heroTag: 'home-map-location',
                backgroundColor: Colors.white,
                foregroundColor: AppColors.navy,
                elevation: 4,
                onPressed: _openBooking,
                child: const Icon(Icons.my_location_rounded),
              ),
            ),
            Positioned(
              bottom: 18,
              left: 16,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 7),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: .94),
                  borderRadius: BorderRadius.circular(30),
                ),
                child: const Row(
                  children: [
                    Icon(Icons.shield_outlined, color: AppColors.success, size: 16),
                    SizedBox(width: 5),
                    Text('رحلة آمنة', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700)),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _locationRow({
    required IconData icon,
    required Color iconColor,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(18),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
        child: Row(
          children: [
            Icon(icon, color: iconColor, size: 25),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w800, color: AppColors.ink)),
                  const SizedBox(height: 2),
                  Text(subtitle, style: const TextStyle(fontSize: 11, color: AppColors.inkMuted)),
                ],
              ),
            ),
            const Icon(Icons.chevron_left_rounded, color: AppColors.inkMuted),
          ],
        ),
      ),
    );
  }

  Widget _buildShortcuts() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(14, 14, 14, 4),
      child: Row(
        children: [
          _shortcut(Icons.home_rounded, 'المنزل'),
          const SizedBox(width: 8),
          _shortcut(Icons.work_rounded, 'العمل'),
          const SizedBox(width: 8),
          _shortcut(Icons.star_rounded, 'المفضلة'),
          const SizedBox(width: 8),
          _shortcut(Icons.grid_view_rounded, 'المزيد'),
        ],
      ),
    );
  }

  Widget _shortcut(IconData icon, String label) {
    return Expanded(
      child: Material(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        child: InkWell(
          onTap: _openBooking,
          borderRadius: BorderRadius.circular(16),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 3),
            child: Column(
              children: [
                Icon(icon, color: AppColors.navy, size: 23),
                const SizedBox(height: 5),
                Text(label, maxLines: 1, overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: AppColors.ink)),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildRideOptions() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(14, 14, 14, 0),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(24),
          boxShadow: const [BoxShadow(color: Color(0x0A0A2342), blurRadius: 16, offset: Offset(0, 5))],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text('اختار نوع الرحلة', textAlign: TextAlign.right,
                style: TextStyle(fontSize: 17, fontWeight: FontWeight.w900, color: AppColors.ink)),
            const SizedBox(height: 12),
            Row(
              children: List.generate(_vehicles.length, (index) {
                final item = _vehicles[index];
                final selected = _vehicleIndex == index;
                return Expanded(
                  child: Padding(
                    padding: EdgeInsets.only(left: index == 0 ? 0 : 6, right: index == 2 ? 0 : 6),
                    child: InkWell(
                      onTap: () => setState(() => _vehicleIndex = index),
                      borderRadius: BorderRadius.circular(17),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 160),
                        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 5),
                        decoration: BoxDecoration(
                          color: selected ? const Color(0xFFFFFBEB) : AppColors.surfaceMuted,
                          borderRadius: BorderRadius.circular(17),
                          border: Border.all(color: selected ? AppColors.yellowDark : AppColors.line, width: selected ? 2 : 1),
                        ),
                        child: Column(
                          children: [
                            Icon(item.icon, color: AppColors.navy, size: 34),
                            const SizedBox(height: 7),
                            Text(item.name, maxLines: 1, overflow: TextOverflow.ellipsis,
                                style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w900, color: AppColors.ink)),
                            const SizedBox(height: 3),
                            Text(item.priceLabel, style: const TextStyle(fontSize: 10, color: AppColors.inkMuted)),
                          ],
                        ),
                      ),
                    ),
                  ),
                );
              }),
            ),
            const SizedBox(height: 14),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
              decoration: BoxDecoration(color: AppColors.surfaceMuted, borderRadius: BorderRadius.circular(30)),
              child: Row(
                children: [
                  Expanded(child: _fareChoice('سعر ثابت', true)),
                  const SizedBox(width: 8),
                  Expanded(child: _fareChoice('اقترح سعر', false)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _fareChoice(String label, bool fixed) {
    final selected = _fixedFare == fixed;
    return InkWell(
      onTap: () => setState(() => _fixedFare = fixed),
      borderRadius: BorderRadius.circular(24),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 9, horizontal: 4),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(selected ? Icons.radio_button_checked : Icons.radio_button_off,
                color: selected ? AppColors.yellowDark : AppColors.inkMuted, size: 19),
            const SizedBox(width: 6),
            Flexible(child: Text(label, style: TextStyle(fontSize: 12, fontWeight: FontWeight.w800,
                color: selected ? AppColors.navy : AppColors.inkMuted))),
          ],
        ),
      ),
    );
  }

  Widget _buildBookingButton() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(14, 14, 14, 0),
      child: SizedBox(
        height: 58,
        child: FilledButton(
          onPressed: _openBooking,
          style: FilledButton.styleFrom(
            backgroundColor: AppColors.yellow,
            foregroundColor: AppColors.navyDark,
            elevation: 2,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
          ),
          child: const Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.local_taxi_rounded, size: 27),
              SizedBox(width: 12),
              Text('احجز الرحلة', style: TextStyle(fontSize: 19, fontWeight: FontWeight.w900)),
              SizedBox(width: 12),
              Icon(Icons.arrow_forward_rounded, size: 22),
            ],
          ),
        ),
      ),
    );
  }
}

class _VehicleOption {
  const _VehicleOption(this.name, this.description, this.icon, this.priceLabel);

  final String name;
  final String description;
  final IconData icon;
  final String priceLabel;
}
