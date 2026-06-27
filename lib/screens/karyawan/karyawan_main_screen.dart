import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/worker_dashboard_provider.dart';
import 'worker_dashboard_page.dart';
import 'worker_history_page.dart';
import 'worker_profile_page.dart';

class KaryawanMainScreen extends StatefulWidget {
  const KaryawanMainScreen({super.key});

  @override
  State<KaryawanMainScreen> createState() => _KaryawanMainScreenState();
}

class _KaryawanMainScreenState extends State<KaryawanMainScreen> {
  int _selectedIndex = 0;

  final List<Widget> _pages = [
    const WorkerDashboardPage(),
    const Center(child: Text('Pesanan Page (Belum diimplementasi)')),
    const WorkerHistoryPage(),
    const WorkerProfilePage(),
  ];

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      body: IndexedStack(
        index: _selectedIndex,
        children: _pages,
      ),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 10,
              offset: const Offset(0, -5),
            ),
          ],
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildNavItem(0, Icons.home_outlined, Icons.home, 'DASHBOARD'),
                _buildNavItem(1, Icons.list_alt_outlined, Icons.list_alt, 'PESANAN'),
                _buildNavItem(2, Icons.history_outlined, Icons.history, 'RIWAYAT'),
                _buildNavItem(3, Icons.person_outline, Icons.person, 'PROFIL'),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildNavItem(int index, IconData unselectedIcon, IconData selectedIcon, String label) {
    final isSelected = _selectedIndex == index;
    final activeColor = const Color(0xFF06B6D4); // Cyan
    final inactiveColor = Colors.grey[400]!;
    final textActiveColor = const Color(0xFF0B214D); // Dark blue text

    return GestureDetector(
      onTap: () => _onItemTapped(index),
      behavior: HitTestBehavior.opaque,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            decoration: BoxDecoration(
              color: isSelected ? activeColor.withOpacity(0.15) : Colors.transparent,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Icon(
              isSelected ? selectedIcon : unselectedIcon,
              color: isSelected ? activeColor : inactiveColor,
              size: 24,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: TextStyle(
              color: isSelected ? textActiveColor : inactiveColor,
              fontSize: 10,
              fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
              letterSpacing: 0.5,
            ),
          ),
        ],
      ),
    );
  }
}
