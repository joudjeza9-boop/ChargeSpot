
import 'package:flutter/material.dart';
import '../../core/user_session.dart';
import '../auth/auth_screen.dart' show kCyan, kFieldBg, kBorder;
import '../vehicles/vehicles_screen.dart';
import '../payment/payment_methods_screen.dart';

// ======================= Profile & Settings (13) =======================

class ProfileScreen extends StatefulWidget {
  final String name;
  final String email;

  /// ربط خيار My Vehicles بواجهة ١٤
  final VoidCallback? onMyVehicles;

  const ProfileScreen({
    super.key,
  this.name='',
   this.email='',
    this.onMyVehicles,
  });

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  bool _notifications = true;

  void _soon(String what) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('$what - coming soon')),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 24, 20, 24),
      children: [
        // صورة المستخدم
        const Align(
          alignment: Alignment.centerLeft,
          child: CircleAvatar(
            radius: 36,
            backgroundColor: kCyan,
            child: CircleAvatar(
              radius: 33,
              backgroundColor: kFieldBg,
              child: Icon(Icons.person, size: 40, color: Colors.white70),
            ),
          ),
        ),
        const SizedBox(height: 12),
        Text(
          UserSession.current?.name ?? widget.name,
          style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 4),
        Text(UserSession.current?.email ?? widget.email, style: const TextStyle(color: Colors.white70)),
        const SizedBox(height: 20),

        // الخيارات
        _item(
          Icons.directions_car_outlined,
          'My Vehicles',
          onTap: widget.onMyVehicles ?? () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const VehiclesScreen())),
        ),
        _item(
          Icons.credit_card_outlined,
          'Payment Methods',
          onTap: () => Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => const PaymentMethodsScreen())),
        ),
        _item(Icons.location_on_outlined, 'Saved Stations'),
        _item(
          Icons.notifications_outlined,
          'Notifications',
          onTap: () => setState(() => _notifications = !_notifications),
          trailing: Switch(
            value: _notifications,
            activeTrackColor: kCyan,
            activeThumbColor: Colors.white,
            onChanged: (v) => setState(() => _notifications = v),
          ),
        ),
        _item(Icons.settings_outlined, 'Settings'),
      ],
    );
  }

  Widget _item(IconData icon, String title,
      {VoidCallback? onTap, Widget? trailing}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Material(
        color: kFieldBg,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: const BorderSide(color: kBorder),
        ),
        clipBehavior: Clip.antiAlias,
        child: ListTile(
          leading: Icon(icon, color: Colors.white70, size: 22),
          title: Text(title, style: const TextStyle(fontSize: 14)),
          trailing: trailing ??
              const Icon(Icons.chevron_right, color: Colors.white70),
          onTap: onTap ?? () => _soon(title),
        ),
      ),
    );
  }
}
