import 'package:flutter/material.dart';

import '../../core/design_system.dart';
import '../../core/money.dart';
import '../../data/admin_service.dart';
import '../../data/driver_document_store.dart';
import '../../data/firestore_ride_service.dart';
import '../../data/usage_service.dart';
import '../../models/ride_status.dart';

/// لوحة الإدارة: اعتماد السائقين ومتابعة الرحلات الجارية.
/// تظهر فقط لحساب دوره admin، والقواعد تفرض نفس القيد على مستوى الخادم.
class AdminScreen extends StatefulWidget {
  const AdminScreen({super.key});

  @override
  State<AdminScreen> createState() => _AdminScreenState();
}

class _AdminScreenState extends State<AdminScreen> {
  final AdminService _service = AdminService();
  String? _busyDriverId;

  Future<void> _decide(DriverApplication driver, bool approve) async {
    setState(() => _busyDriverId = driver.id);
    try {
      await _service.decideDriver(driverId: driver.id, approve: approve);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            approve
                ? 'اتعتمد ${driver.name.isEmpty ? 'السائق' : driver.name}'
                : 'اترفض ${driver.name.isEmpty ? 'السائق' : driver.name}',
          ),
        ),
      );
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('مقدرناش نحفظ القرار: $error')));
    } finally {
      if (mounted) setState(() => _busyDriverId = null);
    }
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<bool>(
      stream: _service.watchIsAdmin(),
      builder: (context, adminSnapshot) {
        if (adminSnapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }
        if (adminSnapshot.data != true) {
          return Scaffold(
            appBar: AppBar(title: const Text('لوحة الإدارة')),
            body: const Center(
              child: Padding(
                padding: EdgeInsets.all(AppSpacing.lg),
                child: Text(
                  'الشاشة دي للحسابات الإدارية بس.',
                  textAlign: TextAlign.center,
                ),
              ),
            ),
          );
        }
        return DefaultTabController(
          length: 3,
          child: Scaffold(
            appBar: AppBar(
              title: const Text('لوحة الإدارة'),
              bottom: const TabBar(
                indicatorColor: AppColors.yellow,
                labelColor: Colors.white,
                unselectedLabelColor: Colors.white70,
                tabs: [
                  Tab(text: 'اعتماد السائقين'),
                  Tab(text: 'الرحلات'),
                  Tab(text: 'الزوار'),
                ],
              ),
            ),
            body: TabBarView(
              children: [
                _DriversQueue(
                  service: _service,
                  busyDriverId: _busyDriverId,
                  onDecide: _decide,
                ),
                _LiveRides(service: _service),
                const _UsagePanel(),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _DriversQueue extends StatelessWidget {
  const _DriversQueue({
    required this.service,
    required this.busyDriverId,
    required this.onDecide,
  });

  final AdminService service;
  final String? busyDriverId;
  final Future<void> Function(DriverApplication driver, bool approve) onDecide;

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<List<DriverApplication>>(
      stream: service.watchPendingDrivers(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        if (snapshot.hasError) {
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.lg),
              child: Text(
                'مقدرناش نقرأ الطلبات: ${snapshot.error}',
                textAlign: TextAlign.center,
              ),
            ),
          );
        }
        final drivers = snapshot.data ?? const <DriverApplication>[];
        if (drivers.isEmpty) {
          return ListView(
            padding: const EdgeInsets.all(AppSpacing.md),
            children: [
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(AppSpacing.md),
                  child: Text(
                    'مفيش سائقين مستنيين اعتماد دلوقتي.',
                    style: AppType.body.copyWith(color: AppColors.inkMuted),
                  ),
                ),
              ),
            ],
          );
        }
        return ListView.builder(
          padding: const EdgeInsets.all(AppSpacing.md),
          itemCount: drivers.length,
          itemBuilder: (context, index) {
            final driver = drivers[index];
            final busy = busyDriverId == driver.id;
            return Card(
              margin: const EdgeInsets.only(bottom: AppSpacing.md),
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.md),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const CircleAvatar(
                          backgroundColor: AppColors.navy,
                          child: Icon(Icons.person, color: Colors.white),
                        ),
                        const SizedBox(width: AppSpacing.sm),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                driver.name.isEmpty ? 'سائق جديد' : driver.name,
                                style: AppType.section
                                    .copyWith(color: AppColors.ink),
                              ),
                              Text(
                                driver.phone.isNotEmpty
                                    ? driver.phone
                                    : (driver.email.isNotEmpty
                                        ? driver.email
                                        : 'من غير رقم'),
                                style: AppType.caption
                                    .copyWith(color: AppColors.inkMuted),
                              ),
                            ],
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: AppSpacing.sm,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.yellow.withValues(alpha: 0.2),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            'قيد المراجعة',
                            style: AppType.caption
                                .copyWith(color: AppColors.navy),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.md),
                    _row('العربية', driver.vehicleModel),
                    _row('اللوحة', driver.plate),
                    _row('رخصة القيادة', driver.licenseNumber),
                    _row('الرقم القومي', driver.nationalId),
                    const SizedBox(height: AppSpacing.sm),
                    Row(
                      children: [
                        Expanded(
                          child: _photo(
                            context,
                            label: 'رخصة القيادة',
                            base64Data: driver.licensePhoto,
                          ),
                        ),
                        const SizedBox(width: AppSpacing.sm),
                        Expanded(
                          child: _photo(
                            context,
                            label: 'صورة العربية',
                            base64Data: driver.carPhoto,
                          ),
                        ),
                      ],
                    ),
                    if (!driver.hasBothPhotos)
                      Padding(
                        padding: const EdgeInsets.only(top: AppSpacing.sm),
                        child: Text(
                          'الصور ناقصة، مينفعش نعتمد قبل ما تكتمل.',
                          style: AppType.caption
                              .copyWith(color: AppColors.danger),
                        ),
                      ),
                    const SizedBox(height: AppSpacing.md),
                    Row(
                      children: [
                        Expanded(
                          child: FilledButton(
                            onPressed: busy || !driver.hasBothPhotos
                                ? null
                                : () => onDecide(driver, true),
                            child: Text(busy ? '...' : 'اعتماد'),
                          ),
                        ),
                        const SizedBox(width: AppSpacing.sm),
                        Expanded(
                          child: OutlinedButton(
                            onPressed:
                                busy ? null : () => onDecide(driver, false),
                            style: OutlinedButton.styleFrom(
                              foregroundColor: AppColors.danger,
                              side: const BorderSide(color: AppColors.danger),
                            ),
                            child: const Text('رفض'),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  /// صورة المستند، وتفتح بالحجم الكامل لما تتضغط.
  Widget _photo(
    BuildContext context, {
    required String label,
    required String? base64Data,
  }) {
    final bytes = DriverDocumentStore.decode(base64Data);
    final hasPhoto = bytes != null;
    return InkWell(
      onTap: hasPhoto
          ? () => showDialog<void>(
                context: context,
                builder: (_) => Dialog(
                  child: InteractiveViewer(
                    child: Image.memory(bytes!, fit: BoxFit.contain),
                  ),
                ),
              )
          : null,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: AspectRatio(
              aspectRatio: 4 / 3,
              child: hasPhoto
                  ? Image.memory(bytes!, fit: BoxFit.cover)
                  : Container(
                      color: AppColors.surfaceMuted,
                      child: const Icon(
                        Icons.image_not_supported_outlined,
                        color: AppColors.inkMuted,
                      ),
                    ),
            ),
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            label,
            style: AppType.caption.copyWith(color: AppColors.inkMuted),
          ),
        ],
      ),
    );
  }

  Widget _row(String label, String value) => Padding(
        padding: const EdgeInsets.only(bottom: AppSpacing.xs),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              width: 110,
              child: Text(
                label,
                style: AppType.caption.copyWith(color: AppColors.inkMuted),
              ),
            ),
            Expanded(
              child: Text(
                value.isEmpty ? '—' : value,
                style: AppType.body.copyWith(color: AppColors.ink),
              ),
            ),
          ],
        ),
      );
}

class _LiveRides extends StatelessWidget {
  const _LiveRides({required this.service});

  final AdminService service;

  static const Map<RideStatus, String> _labels = {
    RideStatus.searching: 'بيدور على سائق',
    RideStatus.offered: 'فيه عرض سعر',
    RideStatus.assigned: 'اتقبلت',
    RideStatus.driverArriving: 'السائق في الطريق',
    RideStatus.inProgress: 'جارية',
  };

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<List<LiveRide>>(
      stream: service.watchLiveRides(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        if (snapshot.hasError) {
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.lg),
              child: Text(
                'مقدرناش نقرأ الرحلات: ${snapshot.error}',
                textAlign: TextAlign.center,
              ),
            ),
          );
        }
        final rides = snapshot.data ?? const <LiveRide>[];
        if (rides.isEmpty) {
          return ListView(
            padding: const EdgeInsets.all(AppSpacing.md),
            children: [
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(AppSpacing.md),
                  child: Text(
                    'مفيش رحلات جارية دلوقتي.',
                    style: AppType.body.copyWith(color: AppColors.inkMuted),
                  ),
                ),
              ),
            ],
          );
        }
        return ListView.builder(
          padding: const EdgeInsets.all(AppSpacing.md),
          itemCount: rides.length,
          itemBuilder: (context, index) {
            final ride = rides[index];
            return Card(
              margin: const EdgeInsets.only(bottom: AppSpacing.sm),
              child: ListTile(
                title: Text(
                  _labels[ride.status] ?? ride.status.name,
                  style: AppType.section.copyWith(color: AppColors.ink),
                ),
                subtitle: Text(
                  '${ride.pickup.label} → ${ride.dropoff.label}\n'
                  'الراكب: ${_short(ride.riderId)} · '
                  'السائق: ${ride.driverName ?? _short(ride.driverId)}',
                  style: AppType.caption.copyWith(color: AppColors.inkMuted),
                ),
                isThreeLine: true,
                trailing: Text(
                  Money.formatEgp(ride.fareEgp),
                  style: AppType.title.copyWith(color: AppColors.navy),
                ),
              ),
            );
          },
        );
      },
    );
  }

  String _short(String? id) {
    if (id == null || id.isEmpty) return '—';
    return id.length <= 6 ? id : id.substring(0, 6);
  }
}


/// أرقام الاستخدام: إجمالي المسجلين، فتحات النهاردة، الزوار الفريدين،
/// وشريط بسيط لآخر سبعة أيام.
class _UsagePanel extends StatefulWidget {
  const _UsagePanel();

  @override
  State<_UsagePanel> createState() => _UsagePanelState();
}

class _UsagePanelState extends State<_UsagePanel> {
  final UsageService _usage = UsageService();

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<UsageSnapshot>(
      stream: _usage.watchSummary(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }
        if (snapshot.hasError) {
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.lg),
              child: Text(
                'مقدرناش نقرأ الأرقام: ${snapshot.error}',
                textAlign: TextAlign.center,
              ),
            ),
          );
        }
        final data = snapshot.data;
        if (data == null) {
          return const Center(child: CircularProgressIndicator());
        }
        return ListView(
          padding: const EdgeInsets.all(AppSpacing.md),
          children: [
            Row(
              children: [
                Expanded(
                  child: _metric(
                    'إجمالي المسجلين',
                    data.totalUsers.toString(),
                    AppColors.navy,
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: _metric(
                    'فتحات النهاردة',
                    data.today.opens.toString(),
                    AppColors.yellowDark,
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: _metric(
                    'زوار النهاردة',
                    data.today.uniqueVisitors.toString(),
                    AppColors.teal,
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.md),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.md),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'آخر ٧ أيام',
                      style: AppType.section.copyWith(color: AppColors.ink),
                    ),
                    Text(
                      '${data.weekOpens} فتحة · ${data.weekVisitors} زائر فريد',
                      style: AppType.caption
                          .copyWith(color: AppColors.inkMuted),
                    ),
                    const SizedBox(height: AppSpacing.md),
                    SizedBox(
                      height: 120,
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          for (final day in data.days)
                            Expanded(
                              child: Padding(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 3,
                                ),
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.end,
                                  children: [
                                    Text(
                                      day.opens.toString(),
                                      style: AppType.caption.copyWith(
                                        color: AppColors.inkMuted,
                                        fontSize: 10,
                                      ),
                                    ),
                                    const SizedBox(height: 2),
                                    Container(
                                      height: 4 +
                                          (80 *
                                              (day.opens / data.maxOpens)),
                                      decoration: BoxDecoration(
                                        color: day.dayId == data.today.dayId
                                            ? AppColors.yellow
                                            : AppColors.navy,
                                        borderRadius:
                                            BorderRadius.circular(4),
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      day.shortLabel,
                                      style: AppType.caption.copyWith(
                                        color: AppColors.inkMuted,
                                        fontSize: 10,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _metric(String label, String value, Color color) => Card(
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.sm,
            vertical: AppSpacing.md,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                value,
                style: AppType.title.copyWith(color: color, fontSize: 24),
              ),
              const SizedBox(height: 2),
              Text(
                label,
                style: AppType.caption.copyWith(color: AppColors.inkMuted),
              ),
            ],
          ),
        ),
      );
}
