import 'package:flutter/material.dart';

import '../../core/ai/ai_chat_screen.dart';
import '../../core/ai/ride_ai.dart';
import '../../core/design_system.dart';
import '../shared/account_screen.dart';
import 'rider_history_screen.dart';
import 'rider_home_screen.dart';

/// الهيكل الرئيسي لتطبيق الراكب.
class RiderShell extends StatefulWidget {
  const RiderShell({super.key});

  @override
  State<RiderShell> createState() => _RiderShellState();
}

class _RiderShellState extends State<RiderShell> {
  int _index = 0;

  static const List<Widget> _pages = [
    RiderHomeScreen(),
    RiderHistoryScreen(),
    AccountScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(index: _index, children: _pages),
      // مساعد الرحلة: شاشة واحدة بتخدم الراكب، والأسئلة عن السعر والحجز.
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => Navigator.of(context).push(
          MaterialPageRoute<void>(
            builder: (_) => AiChatScreen(config: RideAi.config()),
          ),
        ),
        backgroundColor: AppColors.yellow,
        foregroundColor: AppColors.navy,
        icon: const Icon(Icons.auto_awesome_rounded, size: 18),
        label: const Text(
          'مساعد',
          style: TextStyle(
            fontFamily: AppType.fontFamily,
            fontWeight: FontWeight.w700,
            fontSize: 12.5,
          ),
        ),
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (value) => setState(() => _index = value),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.local_taxi_outlined),
            selectedIcon: Icon(Icons.local_taxi),
            label: 'الرحلة',
          ),
          NavigationDestination(
            icon: Icon(Icons.receipt_long_outlined),
            selectedIcon: Icon(Icons.receipt_long),
            label: 'رحلاتي',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline),
            selectedIcon: Icon(Icons.person),
            label: 'حسابي',
          ),
        ],
      ),
    );
  }
}
