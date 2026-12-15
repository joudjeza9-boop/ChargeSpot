import 'package:flutter/material.dart';
import '../auth/auth_screen.dart'; // kCyan, kFieldBg, kBorder

const kUsersBg = Color(0xFF04141A);
const kUsersMuted = Color(0xFF9FBCC4);
const kGreen = Color(0xFF34D399);
const kRed = Color(0xFFF87171);

class AppUser {
  final String name;
  final String email;
  final String role; // Driver or Admin
  bool suspended;
  AppUser(this.name, this.email, this.role, {this.suspended = false});

  String get initials {
    final parts = name.split(' ');
    return (parts[0][0] + parts[1][0]).toUpperCase();
  }
}

class UserAccountsScreen extends StatefulWidget {
  const UserAccountsScreen({super.key});

  @override
  State<UserAccountsScreen> createState() => _UserAccountsScreenState();
}

class _UserAccountsScreenState extends State<UserAccountsScreen> {
  // Demo data
  final users = [
    AppUser('Faisal Alharbi', 'faisal.h@email.com', 'Driver'),
    AppUser('Lama Alqahtani', 'lama.q@email.com', 'Driver'),
    AppUser('Omar Alshehri', 'omar.s@email.com', 'Admin'),
    AppUser('Reem Alotaibi', 'reem.o@email.com', 'Driver', suspended: true),
  ];

  final filters = ['All', 'Drivers', 'Admins', 'Suspended'];
  int selected = 0;
  String search = '';

  List<AppUser> get shown {
    return users.where((u) {
      final f = filters[selected];
      if (f == 'Drivers' && u.role != 'Driver') return false;
      if (f == 'Admins' && u.role != 'Admin') return false;
      if (f == 'Suspended' && !u.suspended) return false;
      final q = search.toLowerCase();
      return u.name.toLowerCase().contains(q) || u.email.toLowerCase().contains(q);
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kUsersBg,
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            const Text('User Accounts',
                style: TextStyle(color: Colors.white, fontSize: 28, fontWeight: FontWeight.bold)),
            const SizedBox(height: 16),

            // Search
            TextField(
              onChanged: (v) => setState(() => search = v),
              style: const TextStyle(color: Colors.white),
              decoration: InputDecoration(
                hintText: 'Search by name or email',
                hintStyle: const TextStyle(color: kUsersMuted),
                prefixIcon: const Icon(Icons.search, color: kUsersMuted),
                filled: true,
                fillColor: kFieldBg,
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(24),
                  borderSide: const BorderSide(color: kBorder),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(24),
                  borderSide: const BorderSide(color: kCyan),
                ),
              ),
            ),
            const SizedBox(height: 12),

            // All / Drivers / Admins / Suspended
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: List.generate(filters.length, (i) {
                  final on = i == selected;
                  return Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: GestureDetector(
                      onTap: () => setState(() => selected = i),
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                        decoration: BoxDecoration(
                          color: on ? kCyan : kFieldBg,
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(color: on ? kCyan : kBorder),
                        ),
                        child: Text(filters[i],
                            style: TextStyle(
                                color: on ? kUsersBg : Colors.white,
                                fontWeight: FontWeight.w600)),
                      ),
                    ),
                  );
                }),
              ),
            ),
            const SizedBox(height: 16),

            // User cards
            for (final u in shown) _userCard(u),
          ],
        ),
      ),
    );
  }

  Widget _userCard(AppUser u) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: kFieldBg,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: kBorder),
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 22,
            backgroundColor: kBorder,
            child: Text(u.initials,
                style: const TextStyle(color: kCyan, fontWeight: FontWeight.bold)),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(u.name,
                    style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                Text(u.email, style: const TextStyle(color: kUsersMuted, fontSize: 12)),
                const SizedBox(height: 6),
                Row(
                  children: [
                    _tag(u.role, u.role == 'Admin' ? kCyan : kUsersMuted),
                    const SizedBox(width: 6),
                    _tag(u.suspended ? 'Suspended' : 'Active', u.suspended ? kRed : kGreen),
                  ],
                ),
              ],
            ),
          ),

          // ••• menu: Suspend / Activate
          PopupMenuButton<String>(
            icon: const Icon(Icons.more_horiz, color: Colors.white),
            color: kFieldBg,
            onSelected: (_) => setState(() => u.suspended = !u.suspended),
            itemBuilder: (_) => [
              PopupMenuItem(
                value: 'toggle',
                child: Text(u.suspended ? 'Activate' : 'Suspend',
                    style: TextStyle(color: u.suspended ? kGreen : kRed)),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _tag(String text, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: color),
      ),
      child: Text(text, style: TextStyle(color: color, fontSize: 11)),
    );
  }
}