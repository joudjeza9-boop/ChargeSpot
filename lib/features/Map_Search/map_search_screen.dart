import '../booking/booking_screen.dart';
import '../station_details/station_details.dart';
import 'package:flutter/material.dart';

import '../auth/auth_screen.dart' show kCyan, kFieldBg, kBorder;
import '../home/home_screen.dart' show Station;

class MapSearchScreen extends StatefulWidget {
  final ValueChanged<Station>? onStationTap;

  const MapSearchScreen({
    super.key,
    this.onStationTap,
  });

  @override
  State<MapSearchScreen> createState() => _MapSearchScreenState();
}

class _MapSearchScreenState extends State<MapSearchScreen> {
  final TextEditingController _searchCtrl = TextEditingController();

  bool _availableOnly = false;
  int _selectedIndex = 0;

  static const List<Station> _stations = [
    Station(
      name: 'Riyadh Front Station',
      distanceKm: 1.2,
      available: 5,
      total: 7,
      connectors: ['CCS2', 'Type 2'],
    ),
    Station(
      name: 'KAFD Station',
      distanceKm: 2.4,
      available: 3,
      total: 6,
      connectors: ['CCS2'],
    ),
    Station(
      name: 'Granada Mall Station',
      distanceKm: 3.9,
      available: 0,
      total: 4,
      connectors: ['Type 2'],
    ),
  ];

  List<Station> get _filteredStations {
    final query = _searchCtrl.text.trim().toLowerCase();

    return _stations.where((station) {
      if (query.isNotEmpty &&
          !station.name.toLowerCase().contains(query)) {
        return false;
      }

      if (_availableOnly && station.available == 0) {
        return false;
      }

      return true;
    }).toList();
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  void _openStation(Station station) {
  Navigator.push(
    context,
    MaterialPageRoute(
      builder: (context) => StationDetailsScreen(
        station: station,
        onBookTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const BookingScreen())),
      ),
    ),
  );
}

  @override
  Widget build(BuildContext context) {
    final stations = _filteredStations;

    return Scaffold(
      backgroundColor: const Color(0xFF04141A),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color(0xFF0A3A47),
              Color(0xFF04141A),
            ],
          ),
        ),
        child: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: ListView(
                padding: const EdgeInsets.all(20),
                children: [
                  Row(
                    children: [
                      const Icon(
                        Icons.location_on,
                        color: kCyan,
                        size: 28,
                      ),
                      const SizedBox(width: 8),
                      const Expanded(
                        child: Text(
                          'Find Charging Stations',
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      IconButton(
                        onPressed: () {
                          setState(() {
                            _availableOnly = !_availableOnly;
                          });
                        },
                        icon: Icon(
                          Icons.tune,
                          color: _availableOnly
                              ? kCyan
                              : Colors.white70,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    controller: _searchCtrl,
                    onChanged: (_) => setState(() {}),
                    decoration: InputDecoration(
                      hintText: 'Search for a station...',
                      hintStyle: const TextStyle(
                        color: Colors.white54,
                        fontSize: 13,
                      ),
                      prefixIcon: const Icon(
                        Icons.search,
                        color: Colors.white70,
                      ),
                      suffixIcon: IconButton(
                        onPressed: () {
                          _searchCtrl.clear();
                          setState(() {});
                        },
                        icon: const Icon(
                          Icons.close,
                          color: Colors.white54,
                        ),
                      ),
                      filled: true,
                      fillColor: kFieldBg,
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                        borderSide: const BorderSide(color: kBorder),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                        borderSide: const BorderSide(color: kCyan),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Align(
                    alignment: Alignment.centerLeft,
                    child: FilterChip(
                      label: const Text('Available now only'),
                      selected: _availableOnly,
                      onSelected: (value) {
                        setState(() => _availableOnly = value);
                      },
                      selectedColor: kCyan.withOpacity(0.25),
                      checkmarkColor: kCyan,
                      backgroundColor: kFieldBg,
                      labelStyle: const TextStyle(
                        color: Colors.white,
                        fontSize: 12,
                      ),
                      side: const BorderSide(color: kBorder),
                    ),
                  ),
                  const SizedBox(height: 16),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(18),
                    child: Container(
                      height: 280,
                      decoration: BoxDecoration(
                        color: const Color(0xFF16343B),
                        border: Border.all(color: kBorder),
                        borderRadius: BorderRadius.circular(18),
                      ),
                      child: Stack(
                        children: [
                          Positioned.fill(
                            child: CustomPaint(
                              painter: _MapPainter(),
                            ),
                          ),
                          const Positioned(
                            top: 14,
                            left: 14,
                            child: Text(
                              'Nearby Stations',
                              style: TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                                fontSize: 13,
                              ),
                            ),
                          ),
                          if (stations.isNotEmpty) ...[
                            _mapPin(0, 0.48, 0.40, stations),
                            _mapPin(1, 0.75, 0.62, stations),
                            _mapPin(2, 0.28, 0.72, stations),
                          ],
                          Positioned(
                            bottom: 12,
                            right: 12,
                            child: FloatingActionButton.small(
                              heroTag: 'map_location',
                              backgroundColor: kFieldBg,
                              onPressed: () {
                                setState(() => _selectedIndex = 0);
                              },
                              child: const Icon(
                                Icons.my_location,
                                color: kCyan,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Nearby Stations',
                        style: TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        '${stations.length} stations found',
                        style: const TextStyle(
                          color: Colors.white54,
                          fontSize: 11,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  if (stations.isEmpty)
                    const Padding(
                      padding: EdgeInsets.all(20),
                      child: Center(
                        child: Text(
                          'No stations found',
                          style: TextStyle(color: Colors.white70),
                        ),
                      ),
                    )
                  else
                    ...stations.asMap().entries.map((entry) {
                      final index = entry.key;
                      final station = entry.value;

                      return _StationCard(
                        station: station,
                        selected: _selectedIndex == index,
                        onTap: () {
                          setState(() => _selectedIndex = index);
                        },
                        onDetails: () => _openStation(station),
                      );
                    }),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _mapPin(
    int index,
    double x,
    double y,
    List<Station> stations,
  ) {
    if (index >= stations.length) {
      return const SizedBox.shrink();
    }

    final station = stations[index];

    return FractionallySizedBox(
      widthFactor: 1,
      heightFactor: 1,
      child: Align(
        alignment: Alignment(x * 2 - 1, y * 2 - 1),
        child: GestureDetector(
          onTap: () {
            setState(() => _selectedIndex = index);
          },
          child: Icon(
            Icons.location_on,
            color: station.available > 0
                ? kCyan
                : Colors.orangeAccent,
            size: _selectedIndex == index ? 42 : 34,
            shadows: const [
              Shadow(
                color: Colors.black54,
                blurRadius: 8,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _StationCard extends StatelessWidget {
  final Station station;
  final bool selected;
  final VoidCallback onTap;
  final VoidCallback onDetails;

  const _StationCard({
    required this.station,
    required this.selected,
    required this.onTap,
    required this.onDetails,
  });

  @override
  Widget build(BuildContext context) {
    final hasAvailable = station.available > 0;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: selected
              ? const Color(0xFF16414C)
              : kFieldBg,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: selected ? kCyan : kBorder,
          ),
        ),
        child: Column(
          children: [
            Row(
              children: [
                Container(
                  width: 52,
                  height: 52,
                  decoration: BoxDecoration(
                    color: const Color(0xFF1B5E70),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(
                    Icons.ev_station,
                    color: kCyan,
                    size: 28,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        station.name,
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 14,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        '${station.distanceKm} km away',
                        style: const TextStyle(
                          color: Colors.white60,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
                Icon(
                  Icons.circle,
                  size: 9,
                  color: hasAvailable
                      ? Colors.greenAccent
                      : Colors.orangeAccent,
                ),
              ],
            ),
            const Divider(color: kBorder, height: 22),
            Row(
              children: [
                const Icon(
                  Icons.battery_charging_full,
                  color: kCyan,
                  size: 17,
                ),
                const SizedBox(width: 6),
                Text(
                  '${station.available}/${station.total} Available',
                  style: const TextStyle(fontSize: 12),
                ),
                const Spacer(),
                Text(
                  station.connectors.join(' • '),
                  style: const TextStyle(
                    color: Colors.white60,
                    fontSize: 11,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: onDetails,
                style: ElevatedButton.styleFrom(
                  backgroundColor: kCyan,
                  foregroundColor: Colors.black,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: const Text(
                  'View Station Details',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MapPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final roadPaint = Paint()
      ..color = const Color(0xFF31545B)
      ..strokeWidth = 13
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    final thinRoadPaint = Paint()
      ..color = const Color(0xFF527078)
      ..strokeWidth = 3
      ..style = PaintingStyle.stroke;

    final path1 = Path()
      ..moveTo(0, size.height * 0.35)
      ..lineTo(size.width * 0.35, size.height * 0.25)
      ..lineTo(size.width * 0.65, size.height * 0.48)
      ..lineTo(size.width, size.height * 0.35);

    final path2 = Path()
      ..moveTo(size.width * 0.25, 0)
      ..lineTo(size.width * 0.45, size.height * 0.45)
      ..lineTo(size.width * 0.35, size.height);

    final path3 = Path()
      ..moveTo(0, size.height * 0.82)
      ..lineTo(size.width * 0.55, size.height * 0.72)
      ..lineTo(size.width, size.height * 0.88);

    canvas.drawPath(path1, roadPaint);
    canvas.drawPath(path2, roadPaint);
    canvas.drawPath(path3, thinRoadPaint);

    final parkPaint = Paint()
      ..color = const Color(0xFF245044);

    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(
          size.width * 0.70,
          size.height * 0.08,
          size.width * 0.22,
          size.height * 0.18,
        ),
        const Radius.circular(12),
      ),
      parkPaint,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
