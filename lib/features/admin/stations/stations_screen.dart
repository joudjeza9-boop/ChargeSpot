import 'package:flutter/material.dart';
import 'package:charge_spot/features/admin/admin_colors.dart';
import 'edit_station_screen.dart';
import 'station_details_screen.dart';

class Station {
  Station({
    required this.name,
    required this.location,
    required this.available,
    required this.total,
    required this.status,
    this.hours = '24 hours',
    this.price = '1.05',
  });

  String name;
  String location;
  int available;
  int total;
  String status;
  String hours;
  String price;
}

class StationsScreen extends StatefulWidget {
  const StationsScreen({super.key});

  @override
  State<StationsScreen> createState() => _StationsScreenState();
}

class _StationsScreenState extends State<StationsScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _filter = 'All';

  final List<Station> _stations = [
    Station(name: 'Riyadh Front Station', location: 'Riyadh', available: 5, total: 8, status: 'Active'),
    Station(name: 'KAFD Station', location: 'Riyadh', available: 3, total: 6, status: 'Active'),
    Station(name: 'Granada Mall Station', location: 'Riyadh', available: 2, total: 6, status: 'Maintenance'),
    Station(name: 'Al Nakheel Mall Station', location: 'Riyadh', available: 4, total: 4, status: 'Active'),
    Station(name: 'King Fahd Road Station', location: 'Riyadh', available: 0, total: 4, status: 'Inactive'),
  ];

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Color _statusColor(String status) {
    switch (status) {
      case 'Active':
        return AdminColors.green;
      case 'Maintenance':
        return AdminColors.orange;
      default:
        return AdminColors.muted;
    }
  }

  Future<void> _openEditor({Station? station}) async {
    final result = await Navigator.of(context).push<dynamic>(
      MaterialPageRoute(
        builder: (_) => station == null
            ? const EditStationScreen()
            : StationDetailsScreen(station: station),      ),
    );
    if (result == null) return;
    if (result is DeleteStationResult) {
      _deleteStation(result.station);
      return;
    }
    setState(() {
      if (station == null) {
        _stations.add(result);
      } else {
        final index = _stations.indexOf(station);
        if (index != -1) _stations[index] = result;
      }
    });
  }

  void _deleteStation(Station station) {
    setState(() => _stations.remove(station));
  }

  @override
  Widget build(BuildContext context) {
    final query = _searchController.text.trim().toLowerCase();
    final filtered = _stations.where((station) {
      final matchesSearch = station.name.toLowerCase().contains(query) ||
          station.location.toLowerCase().contains(query);
      final matchesFilter = _filter == 'All' || station.status == _filter;
      return matchesSearch && matchesFilter;
    }).toList();

    return Scaffold(
      backgroundColor: AdminColors.background,
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 22, 20, 24),
          children: [
            Row(
              children: [
                Expanded(
                  child: Text('Stations', style: TextStyle(
                    color: AdminColors.text, fontSize: 28, fontWeight: FontWeight.w800,
                  )),
                ),
                IconButton.filled(
                  onPressed: () => _openEditor(),
                  icon: const Icon(Icons.add),
                  style: IconButton.styleFrom(
                    backgroundColor: AdminColors.accent,
                    foregroundColor: AdminColors.accentDark,
                    fixedSize: const Size(52, 52),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 18),
            TextField(
              controller: _searchController,
              onChanged: (_) => setState(() {}),
              style: const TextStyle(color: AdminColors.text),
              decoration: InputDecoration(
                hintText: 'Search stations',
                hintStyle: const TextStyle(color: AdminColors.muted),
                prefixIcon: const Icon(Icons.search, color: AdminColors.muted),
                filled: true,
                fillColor: AdminColors.surface,
                contentPadding: const EdgeInsets.symmetric(vertical: 18),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(28),
                  borderSide: const BorderSide(color: AdminColors.border),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(28),
                  borderSide: const BorderSide(color: AdminColors.border),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(28),
                  borderSide: const BorderSide(color: AdminColors.accent),
                ),
              ),
            ),
            const SizedBox(height: 16),
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: ['All', 'Active', 'Inactive', 'Maintenance'].map((filter) {
                final selected = _filter == filter;
                return ChoiceChip(
                  label: Text(filter),
                  selected: selected,
                  onSelected: (_) => setState(() => _filter = filter),
                  selectedColor: AdminColors.accent,
                  backgroundColor: AdminColors.surface,
                  labelStyle: TextStyle(
                    color: selected ? AdminColors.accentDark : AdminColors.muted,
                    fontWeight: FontWeight.w600,
                  ),
                  side: BorderSide(color: selected ? AdminColors.accent : AdminColors.border),
                );
              }).toList(),
            ),
            const SizedBox(height: 22),
            Text('${filtered.length} stations',
              style: const TextStyle(color: AdminColors.muted, fontSize: 13)),
            const SizedBox(height: 10),
            if (filtered.isEmpty)
              const Padding(
                padding: EdgeInsets.all(30),
                child: Center(
                  child: Text('No stations found', style: TextStyle(color: AdminColors.muted)),
                ),
              )
            else
              ...filtered.map((station) => Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Material(
                  color: AdminColors.surface,
                  borderRadius: BorderRadius.circular(18),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(18),
                    onTap: () => _openEditor(station: station),
                    child: Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(color: AdminColors.border),
                      ),
                      child: Row(
                        children: [
                          Container(
                            width: 58, height: 58,
                            decoration: BoxDecoration(
                              color: AdminColors.surface2,
                              borderRadius: BorderRadius.circular(15),
                            ),
                            child: const Icon(Icons.bolt, color: AdminColors.accent, size: 30),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(station.name, style: const TextStyle(
                                  color: AdminColors.text, fontSize: 16, fontWeight: FontWeight.w700,
                                )),
                                const SizedBox(height: 5),
                                Text('${station.location} · ${station.available}/${station.total} available',
                                  style: const TextStyle(color: AdminColors.muted, fontSize: 13)),
                                const SizedBox(height: 8),
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
                                  decoration: BoxDecoration(
                                    color: _statusColor(station.status).withOpacity(.12),
                                    borderRadius: BorderRadius.circular(20),
                                    border: Border.all(color: _statusColor(station.status).withOpacity(.5)),
                                  ),
                                  child: Text(station.status, style: TextStyle(
                                    color: _statusColor(station.status), fontSize: 12, fontWeight: FontWeight.w700,
                                  )),
                                ),
                              ],
                            ),
                          ),
                          const Icon(Icons.chevron_right, color: AdminColors.muted, size: 26),
                        ],
                      ),
                    ),
                  ),
                ),
              )),
          ],
        ),
      ),
    );
  }
}
