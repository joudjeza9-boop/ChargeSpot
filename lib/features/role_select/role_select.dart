import 'package:flutter/material.dart';

import 'package:charge_spot/features/admin/admin_colors.dart';
import '../admin/auth/admin_sign_in_screen.dart';
import '../auth/auth_screen.dart';

enum UserRole { driver, admin }

/// Shown after Onboarding, before Sign In / Sign Up.
/// The user picks Driver or Admin, then goes to the matching sign-in screen.
class RoleSelectScreen extends StatefulWidget {
  const RoleSelectScreen({super.key});

  @override
  State<RoleSelectScreen> createState() => _RoleSelectScreenState();
}

class _RoleSelectScreenState extends State<RoleSelectScreen> {
  UserRole? _selected;

  void _continue() {
    if (_selected == null) return;
    final Widget next =
        _selected == UserRole.driver ? const AuthScreen() : const AdminSignInScreen();
    Navigator.of(context).push(MaterialPageRoute(builder: (_) => next));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AdminColors.background,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 32, 20, 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Icon(Icons.bolt, size: 56, color: AdminColors.accent),
              const SizedBox(height: 8),
              const Text(
                'Chargify',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: AdminColors.text,
                  fontSize: 32,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 40),
              const Text(
                'Who are you?',
                style: TextStyle(
                  color: AdminColors.text,
                  fontSize: 24,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 6),
              const Text(
                'Choose how you want to continue.',
                style: TextStyle(color: AdminColors.muted, fontSize: 14),
              ),
              const SizedBox(height: 24),
              _RoleCard(
                icon: Icons.directions_car_filled_outlined,
                title: 'Driver',
                subtitle: 'Find stations, book chargers and track your charging sessions.',
                selected: _selected == UserRole.driver,
                onTap: () => setState(() => _selected = UserRole.driver),
              ),
              const SizedBox(height: 14),
              _RoleCard(
                icon: Icons.admin_panel_settings_outlined,
                title: 'Administrator',
                subtitle: 'Manage charging stations, chargers and user accounts.',
                selected: _selected == UserRole.admin,
                onTap: () => setState(() => _selected = UserRole.admin),
              ),
              const Spacer(),
              SizedBox(
                height: 52,
                child: ElevatedButton(
                  onPressed: _selected == null ? null : _continue,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AdminColors.accent,
                    foregroundColor: AdminColors.accentDark,
                    disabledBackgroundColor: AdminColors.surface2,
                    disabledForegroundColor: AdminColors.muted,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(26),
                    ),
                    textStyle: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  child: const Text('Continue'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _RoleCard extends StatelessWidget {
  const _RoleCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.selected,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: selected ? AdminColors.surface2 : AdminColors.surface,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: selected ? AdminColors.accent : AdminColors.border,
              width: selected ? 1.5 : 1,
            ),
          ),
          child: Row(
            children: [
              Container(
                width: 52,
                height: 52,
                decoration: BoxDecoration(
                  color: AdminColors.background,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(
                  icon,
                  size: 28,
                  color: selected ? AdminColors.accent : AdminColors.muted,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        color: AdminColors.text,
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      subtitle,
                      style: const TextStyle(
                        color: AdminColors.muted,
                        fontSize: 12.5,
                        height: 1.4,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Icon(
                selected ? Icons.check_circle : Icons.radio_button_unchecked,
                color: selected ? AdminColors.accent : AdminColors.border,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
