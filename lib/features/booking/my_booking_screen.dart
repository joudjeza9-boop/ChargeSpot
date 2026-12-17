
import 'package:flutter/material.dart';
import '../charging/charging_session_screen.dart';

// A booking made by the driver (demo data, kept in memory while the app runs).
class BookingItem {
  BookingItem(this.connector, this.date, this.time);
  String connector;
  DateTime date;
  TimeOfDay time;
  bool cancelled = false; // S15 - set to true when the booking is cancelled
}

// Shared list of bookings: filled by Booking Confirmation, read by My Bookings.
final List<BookingItem> myBookings = [];

class MyBookingsScreen extends StatefulWidget {
  const MyBookingsScreen({super.key});

  @override
  State<MyBookingsScreen> createState() => _MyBookingsScreenState();
}

class _MyBookingsScreenState extends State<MyBookingsScreen> {
  bool upcoming = true;

  static const background = Color(0xFF06171E);
  static const panel = Color(0xFF102B35);
  static const cyan = Color(0xFF00DDF3);

  @override
  Widget build(BuildContext context) {
    // Upcoming = active bookings, Past = cancelled bookings
    final items =
        myBookings.where((b) => upcoming ? !b.cancelled : b.cancelled).toList();

    return Scaffold(
      backgroundColor: background,
      appBar: AppBar(
        title: const Text('My Bookings'),
        backgroundColor: background,
        foregroundColor: Colors.white,
      ),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              decoration: BoxDecoration(
                color: panel,
                borderRadius: BorderRadius.circular(30),
              ),
              child: Row(
                children: [
                  _tab('Upcoming', true),
                  _tab('Past', false),
                ],
              ),
            ),
            const SizedBox(height: 30),
            Expanded(
              child: items.isEmpty
                  ? Center(
                      child: Text(
                        upcoming
                            ? 'No upcoming bookings'
                            : 'No past bookings yet',
                        style: const TextStyle(color: Colors.white70),
                      ),
                    )
                  : ListView(
                      children: [for (final b in items) _card(b)],
                    ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _card(BookingItem b) {
    final formattedDate = '${b.date.day}/${b.date.month}/${b.date.year}';
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: panel,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        children: [
          Container(
            width: 80,
            height: 80,
            decoration: BoxDecoration(
              color: cyan.withOpacity(0.15),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(Icons.ev_station, color: cyan, size: 40),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Riyadh Front Station',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 17,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  '$formattedDate • ${b.time.format(context)}',
                  style: const TextStyle(color: Colors.white70, fontSize: 13),
                ),
                const SizedBox(height: 5),
                Text(b.connector, style: const TextStyle(color: cyan)),
                if (b.cancelled)
                  const Padding(
                    padding: EdgeInsets.only(top: 6),
                    child: Text(
                      'Cancelled',
                      style: TextStyle(
                        color: Colors.redAccent,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
              ],
            ),
          ),
          IconButton(
            icon: const Icon(Icons.chevron_right, color: Colors.white),
            onPressed: () => _showDetails(b, formattedDate),
          ),
        ],
      ),
    );
  }

  void _showDetails(BookingItem b, String formattedDate) {
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Booking Details'),
        content: Text(
          'Station: Riyadh Front Station\n'
          'Date: $formattedDate\n'
          'Time: ${b.time.format(context)}\n'
          'Connector: ${b.connector}'
          '${b.cancelled ? '\nStatus: Cancelled' : ''}',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Close'),
          ),
          if (!b.cancelled)
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext);
                _modify(b);
              },
              child: const Text('Modify Booking'),
            ),
          if (!b.cancelled)
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext);
                _confirmCancel(b);
              },
              child: const Text(
                'Cancel Booking',
                style: TextStyle(color: Colors.redAccent),
              ),
            ),
          if (!b.cancelled)
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext);
                Navigator.push(
                  context,
                  MaterialPageRoute(
                      builder: (_) => const ChargingSessionScreen()),
                );
              },
              child: const Text('Start Charging'),
            ),
        ],
      ),
    );
  }

  // S15 - modify the connector, date or time of an existing booking.
  Future<void> _modify(BookingItem b) async {
    String connector = b.connector;
    DateTime date = b.date;
    TimeOfDay time = b.time;
    final saved = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (ctx, setLocal) => AlertDialog(
          title: const Text('Modify Booking'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Connector'),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                children: [
                  for (final c in ['CCS2', 'Type 2'])
                    ChoiceChip(
                      label: Text(c),
                      selected: connector == c,
                      onSelected: (_) => setLocal(() => connector = c),
                    ),
                ],
              ),
              const SizedBox(height: 16),
              OutlinedButton.icon(
                icon: const Icon(Icons.calendar_today, size: 18),
                label: Text('${date.day}/${date.month}/${date.year}'),
                onPressed: () async {
                  final d = await showDatePicker(
                    context: ctx,
                    initialDate: date,
                    firstDate: DateTime(2026, 1, 1),
                    lastDate: DateTime(2030, 12, 31),
                  );
                  if (d != null) setLocal(() => date = d);
                },
              ),
              const SizedBox(height: 8),
              OutlinedButton.icon(
                icon: const Icon(Icons.access_time, size: 18),
                label: Text(time.format(ctx)),
                onPressed: () async {
                  final t = await showTimePicker(
                    context: ctx,
                    initialTime: time,
                  );
                  if (t != null) setLocal(() => time = t);
                },
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, true),
              child: const Text('Save'),
            ),
          ],
        ),
      ),
    );
    if (saved != true || !mounted) return;
    setState(() {
      b.connector = connector;
      b.date = date;
      b.time = time;
    });
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Booking updated')),
    );
  }

  // S15 - ask for confirmation, then cancel the booking.
  void _confirmCancel(BookingItem b) {
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Cancel booking?'),
        content: const Text(
          'Your reservation will be cancelled and the charger will be released.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Keep Booking'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(dialogContext);
              setState(() => b.cancelled = true);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Booking cancelled')),
              );
            },
            child: const Text(
              'Cancel Booking',
              style: TextStyle(color: Colors.redAccent),
            ),
          ),
        ],
      ),
    );
  }

  Widget _tab(String title, bool value) {
    final selected = upcoming == value;
    return Expanded(
      child: GestureDetector(
        onTap: () => setState(() => upcoming = value),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 16),
          decoration: BoxDecoration(
            color: selected ? cyan : Colors.transparent,
            borderRadius: BorderRadius.circular(30),
          ),
          child: Text(
            title,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: selected ? background : Colors.white70,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ),
    );
  }
}
