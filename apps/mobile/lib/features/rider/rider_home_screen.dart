import 'package:flutter/material.dart';

import '../../l10n/generated/app_localizations.dart';
import '../shared/demo_banner.dart';
import '../shared/live_map_card.dart';
import 'rider_request_screen.dart';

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
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(18, 12, 18, 28),
          children: [
            Row(
              children: [
                Container(
                  width: 46, height: 46,
                  decoration: BoxDecoration(color: const Color(0xFF102B62), borderRadius: BorderRadius.circular(15)),
                  child: const Icon(Icons.local_taxi_rounded, color: Color(0xFFFFC928), size: 27),
                ),
                const SizedBox(width: 11),
                const Expanded(child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('أهلاً بيك 👋', style: TextStyle(fontSize: 13, color: Color(0xFF667085))),
                    Text('مشوارك علينا', style: TextStyle(fontSize: 19, fontWeight: FontWeight.w900, color: Color(0xFF102B62))),
                  ],
                )),
                IconButton.filledTonal(
                  onPressed: () {},
                  style: IconButton.styleFrom(backgroundColor: Colors.white, foregroundColor: const Color(0xFF102B62)),
                  icon: const Icon(Icons.notifications_none_rounded),
                ),
              ],
            ),
            const SizedBox(height: 16),
            const DemoBanner(),
            const SizedBox(height: 18),
            const Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('حدد مشوارك', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w900, color: Color(0xFF172B4D))),
                Text('القاهرة ومصر كلها', style: TextStyle(fontSize: 11, color: Color(0xFF667085))),
              ],
            ),
            const SizedBox(height: 12),
            ClipRRect(
              borderRadius: BorderRadius.circular(24),
              child: const LiveMapCard(height: 205),
            ),
            const SizedBox(height: 14),
            Material(
              color: Colors.white,
              borderRadius: BorderRadius.circular(22),
              child: InkWell(
                borderRadius: BorderRadius.circular(22),
                onTap: () => _openBooking(context),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    children: [
                      Column(
                        children: [
                          Container(width: 11, height: 11, decoration: const BoxDecoration(color: Color(0xFF16A36A), shape: BoxShape.circle)),
                          Container(width: 2, height: 24, color: const Color(0xFFD5DCE7)),
                          const Icon(Icons.location_on_rounded, color: Color(0xFFE9A900), size: 18),
                        ],
                      ),
                      const SizedBox(width: 13),
                      const Expanded(child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('مكان الركوب', style: TextStyle(fontSize: 11, color: Color(0xFF98A2B3))),
                          SizedBox(height: 3),
                          Text('حدد موقعك الحالي', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700)),
                          Divider(height: 18),
                          Text('رايح فين؟', style: TextStyle(fontSize: 11, color: Color(0xFF98A2B3))),
                          SizedBox(height: 3),
                          Text('اكتب وجهتك', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700)),
                        ],
                      )),
                      const Icon(Icons.arrow_forward_ios_rounded, size: 17, color: Color(0xFF102B62)),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: 14),
            FilledButton.icon(
              onPressed: () => _openBooking(context),
              icon: const Icon(Icons.search_rounded),
              label: Text(l10n.whereTo),
            ),
            const SizedBox(height: 22),
            const Text('اختار طريقة حساب الرحلة', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w900, color: Color(0xFF172B4D))),
            const SizedBox(height: 10),
            Row(
              children: const [
                Expanded(child: _FareCard(icon: Icons.price_check_rounded, title: 'سعر ثابت', subtitle: 'اعرف التكلفة قبل ما تتحرك', color: Color(0xFFEAF1FF))),
                SizedBox(width: 10),
                Expanded(child: _FareCard(icon: Icons.handshake_outlined, title: 'اقترح سعرك', subtitle: 'اتفق مع السائق على السعر', color: Color(0xFFFFF5D6))),
              ],
            ),
            const SizedBox(height: 20),
            const Text('وجهاتك السريعة', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w900, color: Color(0xFF172B4D))),
            const SizedBox(height: 10),
            const Row(
              children: [
                _QuickPlace(icon: Icons.home_outlined, label: 'البيت'),
                SizedBox(width: 10),
                _QuickPlace(icon: Icons.work_outline_rounded, label: 'الشغل'),
                SizedBox(width: 10),
                _QuickPlace(icon: Icons.star_outline_rounded, label: 'المفضلة'),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _FareCard extends StatelessWidget {
  const _FareCard({required this.icon, required this.title, required this.subtitle, required this.color});
  final IconData icon;
  final String title;
  final String subtitle;
  final Color color;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(13),
    decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20), border: Border.all(color: const Color(0xFFE8EDF4))),
    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Container(width: 38, height: 38, decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(12)), child: Icon(icon, color: const Color(0xFF102B62))),
      const SizedBox(height: 10),
      Text(title, style: const TextStyle(fontWeight: FontWeight.w900, color: Color(0xFF172B4D))),
      const SizedBox(height: 4),
      Text(subtitle, style: const TextStyle(fontSize: 10, height: 1.4, color: Color(0xFF667085))),
    ]),
  );
}

class _QuickPlace extends StatelessWidget {
  const _QuickPlace({required this.icon, required this.label});
  final IconData icon;
  final String label;
  @override
  Widget build(BuildContext context) => Expanded(child: Container(
    padding: const EdgeInsets.symmetric(vertical: 13),
    decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(15), border: Border.all(color: const Color(0xFFE8EDF4))),
    child: Column(children: [Icon(icon, color: const Color(0xFF155EEF)), const SizedBox(height: 5), Text(label, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700))]),
  ));
}
