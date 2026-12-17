
import 'package:flutter/material.dart';
import '../auth/auth_screen.dart'; // kCyan, kFieldBg, kBorder

const kAdminBg = Color(0xFF04141A);
const kMuted = Color(0xFF9FBCC4);

class AnalyticsScreen extends StatefulWidget {
  const AnalyticsScreen({super.key});

  @override
  State<AnalyticsScreen> createState() => _AnalyticsScreenState();
}

class _AnalyticsScreenState extends State<AnalyticsScreen> {
  final periods = ['Today', 'This Week', 'This Month'];
  int selected = 0;

  // Demo data for each period
  final occupancy = [68, 61, 57];
  final inUse = [36, 30, 28];
  final hours = ['6a', '9a', '12p', '3p', '6p', '8p', '10p', '12a'];
  final hourValues = [
    [0.20, 0.35, 0.55, 0.75, 0.70, 0.80, 0.95, 0.70],
    [0.25, 0.40, 0.50, 0.65, 0.75, 0.85, 0.80, 0.60],
    [0.30, 0.45, 0.55, 0.60, 0.70, 0.75, 0.70, 0.55],
  ];
  final stations = ['Riyadh Front Station', 'KAFD Station', 'Granada Mall Station'];
  final utilization = [
    [84, 72, 41],
    [80, 70, 45],
    [78, 66, 48],
  ];

  // S23 - reservation and cancellation trends (demo data per period)
  final reservations = [86, 540, 2310];
  final cancellations = [9, 61, 248];

  // S26 - usage and revenue report (demo data per period)
  final energyKwh = [2850, 21300, 91500];
  final revenueSar = [3420, 25560, 109800];

  String _fmt(int n) => n
      .toString()
      .replaceAllMapped(RegExp(r'\B(?=(\d{3})+(?!\d))'), (m) => ',');

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kAdminBg,
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            const Text('Analytics',
                style: TextStyle(color: Colors.white, fontSize: 28, fontWeight: FontWeight.bold)),
            const SizedBox(height: 16),

            // Today / This Week / This Month
            Row(
              children: List.generate(periods.length, (i) {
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
                      child: Text(periods[i],
                          style: TextStyle(
                              color: on ? kAdminBg : Colors.white,
                              fontWeight: FontWeight.w600)),
                    ),
                  ),
                );
              }),
            ),
            const SizedBox(height: 16),

            // Avg Occupancy + In Use Now
            Row(
              children: [
                Expanded(
                  child: _card(Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Avg Occupancy', style: TextStyle(color: kMuted)),
                      const SizedBox(height: 6),
                      Text('${occupancy[selected]}%',
                          style: const TextStyle(
                              color: kCyan, fontSize: 28, fontWeight: FontWeight.bold)),
                    ],
                  )),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _card(Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('In Use Now', style: TextStyle(color: kMuted)),
                      const SizedBox(height: 6),
                      Text.rich(TextSpan(children: [
                        TextSpan(
                            text: '${inUse[selected]}',
                            style: const TextStyle(
                                color: Colors.white, fontSize: 28, fontWeight: FontWeight.bold)),
                        const TextSpan(text: ' / 112', style: TextStyle(color: kMuted)),
                      ])),
                    ],
                  )),
                ),
              ],
            ),
            const SizedBox(height: 12),

            // Occupancy by Hour
            _card(Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Occupancy by Hour',
                    style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold)),
                const SizedBox(height: 16),
                SizedBox(
                  height: 120,
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: List.generate(hours.length, (i) {
                      return Expanded(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            Container(
                              height: 90 * hourValues[selected][i],
                              margin: const EdgeInsets.symmetric(horizontal: 6),
                              decoration: BoxDecoration(
                                color: kCyan,
                                borderRadius: BorderRadius.circular(4),
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(hours[i], style: const TextStyle(color: kMuted, fontSize: 11)),
                          ],
                        ),
                      );
                    }),
                  ),
                ),
              ],
            )),
            const SizedBox(height: 12),

            // Station Utilization
            _card(Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Station Utilization',
                    style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold)),
                const SizedBox(height: 12),
                for (int i = 0; i < stations.length; i++) ...[
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(stations[i], style: const TextStyle(color: Colors.white)),
                      Text('${utilization[selected][i]}%',
                          style: const TextStyle(color: kCyan, fontWeight: FontWeight.bold)),
                    ],
                  ),
                  const SizedBox(height: 6),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(4),
                    child: LinearProgressIndicator(
                      value: utilization[selected][i] / 100,
                      minHeight: 6,
                      backgroundColor: kBorder,
                      color: kCyan,
                    ),
                  ),
                  const SizedBox(height: 14),
                ],
              ],
            )),
            const SizedBox(height: 12),

            // S23 - Reservations vs Cancellations
            _card(Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Reservations vs Cancellations',
                    style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold)),
                const SizedBox(height: 12),
                _trendRow('Reservations', reservations[selected],
                    reservations[selected] / reservations[selected], kCyan),
                const SizedBox(height: 12),
                _trendRow('Cancellations', cancellations[selected],
                    cancellations[selected] / reservations[selected], Colors.redAccent),
                const SizedBox(height: 12),
                Text(
                  'Cancellation rate: ${(cancellations[selected] * 100 / reservations[selected]).toStringAsFixed(1)}%',
                  style: const TextStyle(color: kMuted),
                ),
              ],
            )),
            const SizedBox(height: 12),

            // S26 - Usage & Revenue Report
            _card(Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Usage & Revenue Report',
                    style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold)),
                const SizedBox(height: 12),
                _reportRow('Period', periods[selected]),
                _reportRow('Reservations', _fmt(reservations[selected])),
                _reportRow('Energy delivered', '${_fmt(energyKwh[selected])} kWh'),
                _reportRow('Revenue', 'SAR ${_fmt(revenueSar[selected])}'),
              ],
            )),
          ],
        ),
      ),
    );
  }

  Widget _trendRow(String label, int value, double fraction, Color color) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(label, style: const TextStyle(color: Colors.white)),
            Text(_fmt(value),
                style: TextStyle(color: color, fontWeight: FontWeight.bold)),
          ],
        ),
        const SizedBox(height: 6),
        ClipRRect(
          borderRadius: BorderRadius.circular(4),
          child: LinearProgressIndicator(
            value: fraction,
            minHeight: 6,
            backgroundColor: kBorder,
            color: color,
          ),
        ),
      ],
    );
  }

  Widget _reportRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(color: kMuted)),
          Text(value,
              style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }

  Widget _card(Widget child) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: kFieldBg,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: kBorder),
      ),
      child: child,
    );
  }
}