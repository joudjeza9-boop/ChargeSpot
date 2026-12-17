
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:charge_spot/features/admin/admin_colors.dart';
import 'stations_screen.dart';
import 'edit_station_screen.dart';

/// Station Details (admin screen 05) - charger ports of one station.
/// The ports are sample data built from the station's numbers.
class ChargerPort {
  ChargerPort(this.type, this.number, this.power, this.status);
  String type; // CCS2 or Type 2
  int number;
  int power; // kW
  String status; // Available, Occupied, Out of Service
}

class StationDetailsScreen extends StatefulWidget {
  const StationDetailsScreen({super.key, required this.station});
  final Station station;

  @override
  State<StationDetailsScreen> createState() => _StationDetailsScreenState();
}

class _StationDetailsScreenState extends State<StationDetailsScreen> {
  final statuses = ['Available', 'Occupied', 'Out of Service'];
  late List<ChargerPort> ports;

  @override
  void initState() {
    super.initState();
    // Build demo ports from the station numbers
    final s = widget.station;
    ports = List.generate(s.total, (i) {
      final isType2 = (i + 1) % 3 == 0;
      String status;
      if (i < s.available) {
        status = 'Available';
      } else if (s.status == 'Maintenance' && i == s.total - 1) {
        status = 'Out of Service';
      } else {
        status = 'Occupied';
      }
      return ChargerPort(isType2 ? 'Type 2' : 'CCS2', i + 1, isType2 ? 22 : 150, status);
    });
  }

  int count(String status) => ports.where((p) => p.status == status).length;

  // Keep the station card numbers in sync
  void _sync() {
    widget.station.available = count('Available');
    widget.station.total = ports.length;
  }

  Color _portColor(String status) {
    switch (status) {
      case 'Available':
        return AdminColors.green;
      case 'Occupied':
        return AdminColors.accent;
      default:
        return AdminColors.red;
    }
  }

  Color _stationColor(String status) {
    switch (status) {
      case 'Active':
        return AdminColors.green;
      case 'Maintenance':
        return AdminColors.orange;
      default:
        return AdminColors.muted;
    }
  }

  // Pencil: open Edit Station, then pass its result back to the Stations list
  Future<void> _edit() async {
    final result = await Navigator.of(context).push<dynamic>(
      MaterialPageRoute(builder: (_) => EditStationScreen(station: widget.station)),
    );
    if (result != null && mounted) Navigator.pop(context, result);
  }

  // S29 - simulated IoT sensor update: changes the status of one random port
  void _simulateSensor() {
    if (ports.isEmpty) return;
    final rnd = Random();
    final p = ports[rnd.nextInt(ports.length)];
    final options = statuses.where((st) => st != p.status).toList();
    final newStatus = options[rnd.nextInt(options.length)];
    setState(() {
      p.status = newStatus;
      _sync();
    });
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Sensor update: Port #${p.number} is now $newStatus')),
    );
  }

  // Register Charger Port dialog
  Future<void> _registerPort() async {
    String type = 'CCS2';
    final port = await showDialog<ChargerPort>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (dialogContext, setDialog) => AlertDialog(
          backgroundColor: AdminColors.surface,
          title: const Text('Register Charger Port', style: TextStyle(color: AdminColors.text)),
          content: DropdownButton<String>(
            value: type,
            isExpanded: true,
            dropdownColor: AdminColors.surface2,
            style: const TextStyle(color: AdminColors.text),
            items: const [
              DropdownMenuItem(value: 'CCS2', child: Text('CCS2 · Up to 150 kW')),
              DropdownMenuItem(value: 'Type 2', child: Text('Type 2 · Up to 22 kW')),
            ],
            onChanged: (v) => setDialog(() => type = v!),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () => Navigator.pop(
                dialogContext,
                ChargerPort(type, ports.length + 1, type == 'CCS2' ? 150 : 22, 'Available'),
              ),
              child: const Text('Register'),
            ),
          ],
        ),
      ),
    );
    if (port != null) {
      setState(() {
        ports.add(port);
        _sync();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = widget.station;
    return Scaffold(
      backgroundColor: AdminColors.background,
      appBar: AppBar(
        backgroundColor: AdminColors.background,
        foregroundColor: AdminColors.text,
        centerTitle: true,
        title: const Text('Station Details', style: TextStyle(fontWeight: FontWeight.bold)),
        leading: IconButton(
          icon: const Icon(Icons.chevron_left, color: AdminColors.accent),
          onPressed: () => Navigator.pop(context),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.edit_outlined, color: AdminColors.accent),
            onPressed: _edit,
          ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: ListView(
                padding: const EdgeInsets.all(20),
                children: [
                  // Station card
                  _box(Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(s.name,
                                style: const TextStyle(
                                    color: AdminColors.text,
                                    fontSize: 20,
                                    fontWeight: FontWeight.bold)),
                          ),
                          _tag(s.status, _stationColor(s.status)),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          const Icon(Icons.location_on_outlined, color: AdminColors.muted, size: 16),
                          const SizedBox(width: 4),
                          Text('${s.location} · SAR ${s.price} / kWh',
                              style: const TextStyle(color: AdminColors.muted)),
                        ],
                      ),
                    ],
                  )),
                  const SizedBox(height: 12),

                  // Available / Occupied / Out of Service
                  Row(
                    children: [
                      _stat(count('Available'), 'Available', AdminColors.green),
                      const SizedBox(width: 8),
                      _stat(count('Occupied'), 'Occupied', AdminColors.accent),
                      const SizedBox(width: 8),
                      _stat(count('Out of Service'), 'Out of Service', AdminColors.red),
                    ],
                  ),
                  const SizedBox(height: 20),

                  Text('Charger Ports (${ports.length})',
                      style: const TextStyle(
                          color: AdminColors.text, fontSize: 16, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 12),

                  // Ports list
                  for (final p in ports) _portCard(p),
                ],
              ),
            ),

            // S29 - Simulate sensor update button
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 10),
              child: SizedBox(
                width: double.infinity,
                height: 48,
                child: OutlinedButton.icon(
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AdminColors.accent,
                    side: const BorderSide(color: AdminColors.accent),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(26)),
                  ),
                  onPressed: _simulateSensor,
                  icon: const Icon(Icons.sensors),
                  label: const Text('Simulate sensor update',
                      style: TextStyle(fontWeight: FontWeight.bold)),
                ),
              ),
            ),

            // Register Charger Port button
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
              child: SizedBox(
                width: double.infinity,
                height: 52,
                child: ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AdminColors.accent,
                    foregroundColor: AdminColors.accentDark,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(26)),
                  ),
                  onPressed: _registerPort,
                  icon: const Icon(Icons.add),
                  label: const Text('Register Charger Port',
                      style: TextStyle(fontWeight: FontWeight.bold)),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _portCard(ChargerPort p) {
    final color = _portColor(p.status);
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AdminColors.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AdminColors.border),
      ),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: AdminColors.surface2,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(Icons.electrical_services, color: color),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('${p.type} · Port #${p.number}',
                    style: const TextStyle(color: AdminColors.text, fontWeight: FontWeight.bold)),
                Text('Up to ${p.power} kW',
                    style: const TextStyle(color: AdminColors.muted, fontSize: 12)),
              ],
            ),
          ),

          // Status dropdown
          PopupMenuButton<String>(
            color: AdminColors.surface2,
            onSelected: (v) => setState(() {
              p.status = v;
              _sync();
            }),
            itemBuilder: (_) => [
              for (final st in statuses)
                PopupMenuItem(
                  value: st,
                  child: Text(st, style: TextStyle(color: _portColor(st))),
                ),
            ],
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: color),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(p.status, style: TextStyle(color: color, fontSize: 12)),
                  Icon(Icons.keyboard_arrow_down, color: color, size: 16),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _stat(int value, String label, Color color) {
    return Expanded(
      child: _box(Column(
        children: [
          Text('$value',
              style: TextStyle(color: color, fontSize: 22, fontWeight: FontWeight.bold)),
          const SizedBox(height: 4),
          Text(label, style: const TextStyle(color: AdminColors.muted, fontSize: 11)),
        ],
      )),
    );
  }

  Widget _box(Widget child) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AdminColors.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AdminColors.border),
      ),
      child: child,
    );
  }

  Widget _tag(String text, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color),
      ),
      child: Text(text, style: TextStyle(color: color, fontSize: 12)),
    );
  }
}