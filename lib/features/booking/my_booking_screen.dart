
import 'package:flutter/material.dart';
import '../charging/charging_session_screen.dart';
class MyBookingsScreen extends StatefulWidget {
final String connector;
final DateTime date;
final TimeOfDay time;
const MyBookingsScreen({
super.key,
required this.connector,
required this.date,
required this.time,
});
@override
State<MyBookingsScreen> createState() => _MyBookingsScreenState();
}
class _MyBookingsScreenState extends State<MyBookingsScreen> {
bool upcoming = true;
bool cancelled = false; // S15 - set to true when the booking is cancelled
static const background = Color(0xFF06171E);
static const panel = Color(0xFF102B35);
static const cyan = Color(0xFF00DDF3);
@override
Widget build(BuildContext context) {
final date = widget.date;
final formattedDate = '${date.day}/${date.month}/${date.year}';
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
        if (upcoming ? !cancelled : cancelled)
          Container(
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
                  child: const Icon(
                    Icons.ev_station,
                    color: cyan,
                    size: 40,
                  ),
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
                        '$formattedDate • ${widget.time.format(context)}',
                        style: const TextStyle(
                          color: Colors.white70,
                          fontSize: 13,
                        ),
                      ),
                      const SizedBox(height: 5),
                      Text(
                        widget.connector,
                        style: const TextStyle(color: cyan),
                      ),
                      if (cancelled)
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
  icon: const Icon(
    Icons.chevron_right,
    color: Colors.white,
  ),
  onPressed: () {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Booking Details'),
        content: Text(
          'Station: Riyadh Front Station\n'
          'Date: $formattedDate\n'
          'Time: ${widget.time.format(context)}\n'
          'Connector: ${widget.connector}'
          '${cancelled ? '\nStatus: Cancelled' : ''}',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
          if (!cancelled)
            TextButton(
              onPressed: () {
                Navigator.pop(context);
                _confirmCancel();
              },
              child: const Text(
                'Cancel Booking',
                style: TextStyle(color: Colors.redAccent),
              ),
            ),
          if (!cancelled)
            TextButton(
              onPressed: () {
                Navigator.pop(context);
                Navigator.push(context, MaterialPageRoute(builder: (_) => const ChargingSessionScreen()));
              },
              child: const Text('Start Charging'),
            ),


        ],
      ),
    );
  },
),
              ],
            ),
          )
        else
           Center(
            child: Padding(
              padding: EdgeInsets.all(30),
              child: Text(
                upcoming ? 'No upcoming bookings' : 'No past bookings yet',
                style: TextStyle(color: Colors.white70),
              ),
            ),
          ),
      ],
    ),
  ),
  bottomNavigationBar: BottomNavigationBar(
    currentIndex: 2,
    type: BottomNavigationBarType.fixed,
    backgroundColor: background,
    selectedItemColor: cyan,
    unselectedItemColor: Colors.white54,
    items: const [
      BottomNavigationBarItem(
        icon: Icon(Icons.home_outlined),
        label: 'Home',
      ),
      BottomNavigationBarItem(
        icon: Icon(Icons.map_outlined),
        label: 'Map',
      ),BottomNavigationBarItem(
        icon: Icon(Icons.bookmark),
        label: 'Bookings',
      ),
      BottomNavigationBarItem(
        icon: Icon(Icons.person_outline),
        label: 'Profile',
      ),
    ],
  ),
);
}
// S15 - ask for confirmation, then cancel the booking.
void _confirmCancel() {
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
            setState(() => cancelled = true);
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