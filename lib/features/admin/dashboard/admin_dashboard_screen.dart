import '../stations/stations_screen.dart';
import '../analytics_screen.dart';
import '../user_accounts_screen.dart';
import 'package:flutter/material.dart';

import 'package:charge_spot/features/admin/admin_colors.dart';

/// Admin Dashboard (admin screen 02) - Administrative Summary Statistics (S21).
/// The numbers below are sample data; replace them with values from your backend.
class AdminDashboardScreen extends StatefulWidget {
  const AdminDashboardScreen({super.key, this.adminName = 'Admin'});

  /// Name of the signed-in admin (pass it from your sign-in result).
  final String adminName;

  @override
  State<AdminDashboardScreen> createState() => _AdminDashboardScreenState();
}

class _AdminDashboardScreenState extends State<AdminDashboardScreen> {
  int _tab = 0;

  String get _initials {
    final name = widget.adminName.trim();
    if (name.isEmpty) return 'AD';
    return name.length == 1
        ? name.toUpperCase()
        : name.substring(0, 2).toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AdminColors.background,
      body: SafeArea(
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 900),
            child: SizedBox(
              width: double.infinity,
                          child: _tab == 0
                  ? _dashboard()
                  : _tab == 1
                      ? const StationsScreen()
                      : _tab == 2
                          ? const AnalyticsScreen()
                          : const UserAccountsScreen(),
            ),
          ),
        ),
      ),
      // Keep the navigation bar in the normal Scaffold slot.
      bottomNavigationBar: Container(
        decoration: const BoxDecoration(
          border: Border(
            top: BorderSide(color: AdminColors.border),
          ),
        ),
        child: BottomNavigationBar(
          currentIndex: _tab,
          onTap: (index) => setState(() => _tab = index),
          type: BottomNavigationBarType.fixed,
          backgroundColor: AdminColors.surface,
          selectedItemColor: AdminColors.accent,
          unselectedItemColor: AdminColors.muted,
          selectedFontSize: 11,
          unselectedFontSize: 11,
          items: const [
            BottomNavigationBarItem(
              icon: Icon(Icons.home_outlined),
              label: 'Dashboard',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.location_on_outlined),
              label: 'Stations',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.bar_chart),
              label: 'Analytics',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.people_outline),
              label: 'Users',
            ),
          ],
        ),
      ),
    );
  }

  // Placeholder for the other tabs until their screens are connected.
  Widget _comingSoon() {
    return const Center(
      child: Text(
        'Coming soon',
        style: TextStyle(
          color: AdminColors.muted,
          fontSize: 16,
        ),
      ),
    );
  }

  Widget _dashboard() {
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
      children: [
        // Header
        Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Admin Dashboard',
                    style: TextStyle(
                      color: AdminColors.muted,
                      fontSize: 13,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    'Welcome back, ${widget.adminName}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: AdminColors.text,
                      fontSize: 22,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
            Container(
              width: 44,
              height: 44,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: AdminColors.surface2,
                shape: BoxShape.circle,
                border: Border.all(color: AdminColors.accent),
              ),
              child: Text(
                _initials,
                style: const TextStyle(
                  color: AdminColors.accent,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 18),

        // Summary statistics (S21)
        GridView.count(
          crossAxisCount: 2,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          mainAxisSpacing: 12,
          crossAxisSpacing: 12,
          childAspectRatio: 1.55,
          children: const [
            _StatCard(
              icon: Icons.location_on_outlined,
              value: '24',
              label: 'Active Stations',
            ),
            _StatCard(
              icon: Icons.power_outlined,
              value: '112',
              label: 'Total Chargers',
            ),
            _StatCard(
              icon: Icons.schedule,
              value: '86',
              label: 'Reservations Today',
            ),
            _StatCard(
              icon: Icons.bar_chart,
              value: 'SAR 3,420',
              label: 'Revenue Today',
              color: AdminColors.green,
            ),
          ],
        ),
        const SizedBox(height: 16),

        // Quick actions
        Row(
          children: [
            _QuickAction(
              icon: Icons.add,
              label: 'Add Station',
              onTap: () {},
            ),
            const SizedBox(width: 10),
            _QuickAction(
              icon: Icons.location_on_outlined,
              label: 'Stations',
              onTap: () => setState(() => _tab = 1),
            ),
            const SizedBox(width: 10),
            _QuickAction(
              icon: Icons.bar_chart,
              label: 'Analytics',
              onTap: () => setState(() => _tab = 2),
            ),
            const SizedBox(width: 10),
            _QuickAction(
              icon: Icons.people_outline,
              label: 'Users',
              onTap: () => setState(() => _tab = 3),
            ),
          ],
        ),
        const SizedBox(height: 16),

        // Charger status
        const _ChargerStatusCard(
          available: 71,
          occupied: 36,
          outOfService: 5,
        ),
        const SizedBox(height: 18),

        // Needs attention
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              'Needs Attention',
              style: TextStyle(
                color: AdminColors.text,
                fontSize: 15,
                fontWeight: FontWeight.w600,
              ),
            ),
            TextButton(
              onPressed: () => setState(() => _tab = 1),
              child: const Text(
                'View all',
                style: TextStyle(color: AdminColors.accent),
              ),
            ),
          ],
        ),
        const _AttentionTile(
          title: 'Granada Mall · CCS2 #2',
          subtitle: 'Connector fault reported · 25 min ago',
        ),
      ],
    );
  }
}

BoxDecoration _cardDecoration() {
  return BoxDecoration(
    color: AdminColors.surface,
    borderRadius: BorderRadius.circular(14),
    border: Border.all(color: AdminColors.border),
  );
}

class _StatCard extends StatelessWidget {
  const _StatCard({
    required this.icon,
    required this.value,
    required this.label,
    this.color = AdminColors.accent,
  });

  final IconData icon;
  final String value;
  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: _cardDecoration(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Icon(icon, color: color, size: 20),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              value,
              style: const TextStyle(
                color: AdminColors.text,
                fontSize: 22,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: AdminColors.muted,
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }
}

class _QuickAction extends StatelessWidget {
  const _QuickAction({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Material(
        color: AdminColors.surface,
        borderRadius: BorderRadius.circular(14),
        child: InkWell(
          borderRadius: BorderRadius.circular(14),
          onTap: onTap,
          child: Container(
            height: 76,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: AdminColors.border),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(icon, color: AdminColors.accent, size: 22),
                const SizedBox(height: 6),
                Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: AdminColors.text,
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _ChargerStatusCard extends StatelessWidget {
  const _ChargerStatusCard({
    required this.available,
    required this.occupied,
    required this.outOfService,
  });

  final int available;
  final int occupied;
  final int outOfService;

  Widget _legend(int count, String label, Color color) {
    return Text.rich(
      TextSpan(
        children: [
          TextSpan(
            text: '$count ',
            style: TextStyle(
              color: color,
              fontWeight: FontWeight.w700,
            ),
          ),
          TextSpan(text: label),
        ],
      ),
      style: const TextStyle(
        color: AdminColors.muted,
        fontSize: 12,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: _cardDecoration(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Charger Status',
            style: TextStyle(
              color: AdminColors.text,
              fontSize: 15,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 12),
          ClipRRect(
            borderRadius: BorderRadius.circular(5),
            child: SizedBox(
              height: 10,
              child: Row(
                children: [
                  Expanded(
                    flex: available,
                    child: Container(color: AdminColors.green),
                  ),
                  const SizedBox(width: 2),
                  Expanded(
                    flex: occupied,
                    child: Container(color: AdminColors.accent),
                  ),
                  const SizedBox(width: 2),
                  Expanded(
                    flex: outOfService,
                    child: Container(color: AdminColors.red),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _legend(available, 'Available', AdminColors.green),
              _legend(occupied, 'Occupied', AdminColors.accent),
              _legend(outOfService, 'Out of Service', AdminColors.red),
            ],
          ),
        ],
      ),
    );
  }
}

class _AttentionTile extends StatelessWidget {
  const _AttentionTile({
    required this.title,
    required this.subtitle,
  });

  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 14,
        vertical: 12,
      ),
      decoration: _cardDecoration(),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: AdminColors.surface2,
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Icon(
              Icons.warning_amber_rounded,
              color: AdminColors.orange,
              size: 22,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    color: AdminColors.text,
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: const TextStyle(
                    color: AdminColors.muted,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
          const Icon(
            Icons.chevron_right,
            color: AdminColors.muted,
          ),
        ],
      ),
    );
  }
}
