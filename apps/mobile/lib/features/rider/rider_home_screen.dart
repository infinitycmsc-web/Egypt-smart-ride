import 'package:flutter/material.dart';

import '../../core/design_system.dart';
import '../../l10n/generated/app_localizations.dart';
import '../shared/demo_banner.dart';
import '../shared/live_map_card.dart';
import 'rider_request_screen.dart';

/// الشاشة الرئيسية للراكب: هوية كحلي/أصفر وخريطة وحجز سريع.
class RiderHomeScreen extends StatelessWidget {
  const RiderHomeScreen({super.key});

  void _openBooking(BuildContext context) {
    Navigator.of(context).push(MaterialPageRoute<void>(
      builder: (_) => const RiderRequestScreen(),
    ));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      backgroundColor: AppColors.surfaceMuted,
      appBar: AppBar(
        title: Text(l10n.appTitle),
        backgroundColor: AppColors.surfaceMuted,
        foregroundColor: AppColors.navy,
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        children: [
          const DemoBanner(),
          const SizedBox(height: 16),
          Row(
            children: [
              const Expanded(
                child: Text('مشوارك يبدأ من هنا',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800, color: AppColors.ink)),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
                decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20)),
                child: const Row(children: [
                  Icon(Icons.location_on_outlined, size: 15, color: AppColors.navy),
                  SizedBox(width: 4),
                  Text('مصر', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: AppColors.navy)),
                ]),
              ),
            ],
          ),
          const SizedBox(height: 12),
          ClipRRect(
            borderRadius: BorderRadius.circular(22),
            child: const LiveMapCard(height: 220),
          ),
          const SizedBox(height: 14),
          Material(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
            child: InkWell(
              borderRadius: BorderRadius.circular(20),
              onTap: () => _openBooking(context),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    Container(
                      width: 44, height: 44,
                      decoration: BoxDecoration(color: AppColors.surfaceMuted, borderRadius: BorderRadius.circular(14)),
                      child: const Icon(Icons.search_rounded, color: AppColors.navy, size: 25),
                    ),
                    const SizedBox(width: 12),
                    Expanded(child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(l10n.whereTo, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: AppColors.ink)),
                        const SizedBox(height: 3),
                        Text(l10n.whereToSubtitle, style: const TextStyle(fontSize: 12, color: AppColors.inkMuted)),
                      ],
                    )),
                    const Icon(Icons.arrow_forward_ios_rounded, size: 16, color: AppColors.navy),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 20),
          const Text('اختصاراتك', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800, color: AppColors.ink)),
          const SizedBox(height: 10),
          Row(children: const [
            _Shortcut(icon: Icons.home_rounded, label: 'المنزل'),
            SizedBox(width: 9),
            _Shortcut(icon: Icons.work_rounded, label: 'العمل'),
            SizedBox(width: 9),
            _Shortcut(icon: Icons.emergency_rounded, label: 'الطوارئ'),
          ]),
          const SizedBox(height: 20),
          const Text('طريقة التسعير', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800, color: AppColors.ink)),
          const SizedBox(height: 10),
          Row(children: const [
            Expanded(child: _FareOption(icon: Icons.price_check_rounded, title: 'سعر ثابت', detail: 'التكلفة واضحة قبل الرحلة')),
            SizedBox(width: 10),
            Expanded(child: _FareOption(icon: Icons.handshake_rounded, title: 'اقترح سعرك', detail: 'اتفق مع السائق')),
          ]),
        ],
      ),
    );
  }
}

class _Shortcut extends StatelessWidget {
  const _Shortcut({required this.icon, required this.label});
  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) => Expanded(
    child: Container(
      padding: const EdgeInsets.symmetric(vertical: 13, horizontal: 5),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(15), border: Border.all(color: AppColors.line)),
      child: Column(children: [
        Icon(icon, color: AppColors.navy, size: 21),
        const SizedBox(height: 6),
        Text(label, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: AppColors.ink)),
      ]),
    ),
  );
}

class _FareOption extends StatelessWidget {
  const _FareOption({required this.icon, required this.title, required this.detail});
  final IconData icon;
  final String title;
  final String detail;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(13),
    decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(18), border: Border.all(color: AppColors.line)),
    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Container(
        width: 36, height: 36,
        decoration: BoxDecoration(color: const Color(0xFFFFF4D3), borderRadius: BorderRadius.circular(11)),
        child: Icon(icon, color: AppColors.navy, size: 21),
      ),
      const SizedBox(height: 9),
      Text(title, style: const TextStyle(fontWeight: FontWeight.w800, color: AppColors.ink)),
      const SizedBox(height: 3),
      Text(detail, style: const TextStyle(fontSize: 10, color: AppColors.inkMuted)),
    ]),
  );
}
