import 'package:flutter/material.dart';
import 'my_booking_screen.dart';
class BookingConfirmationScreen extends StatelessWidget {
final String connector;
final DateTime date;
final TimeOfDay time;

const BookingConfirmationScreen({
super.key,
required this.connector,
required this.date,
required this.time,
});

@override
Widget build(BuildContext context) {
const background = Color(0xFF06171E);
const cyan = Color(0xFF00DDF3);
return Scaffold(
  backgroundColor: background,
  appBar: AppBar(
    title: const Text('Booking Confirmation'),
    centerTitle: true,
    backgroundColor: background,
    foregroundColor: Colors.white,
  ),
  body: Padding(
    padding: const EdgeInsets.all(24),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: 35),
        const Icon(
          Icons.check_circle_outline,
          color: cyan,
          size: 75,
        ),
        const SizedBox(height: 20),
        const Text(
          'Review Your Booking',
          textAlign: TextAlign.center,
          style: TextStyle(
            color: Colors.white,
            fontSize: 24,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 35),
        Card(
          color: const Color(0xFF102B35),
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Connector: $connector',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 17,
                  ),
                ),
                const SizedBox(height: 18),
                Text(
                'Date: ${date.day}/${date.month}/${date.year}',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 17,
                  ),
                ),
                const SizedBox(height: 18),
                Text(
                  'Time: ${time.format(context)}',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 17,
                  ),
                ),
              ],
            ),
          ),
        ),
        const Spacer(),
        ElevatedButton(
          onPressed: () {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Booking confirmed!'),
              ),
            );
          },
          style: ElevatedButton.styleFrom(
            backgroundColor: cyan,
            foregroundColor: background,
            padding: const EdgeInsets.all(18),
          ),
          child: const Text('Confirm Booking'),
        ),
        const SizedBox(height: 12),
ElevatedButton(
  onPressed: () {
    Navigator.push(
      context,
      MaterialPageRoute(
      builder: (context) => MyBookingsScreen(
  connector: connector,
  date: date,
  time: time,
),
      ),
    );
  },
  style: ElevatedButton.styleFrom(
    backgroundColor: cyan,
    foregroundColor: background,
    padding: const EdgeInsets.all(18),
  ),
  child: const Text('View My Bookings'),
),
      ],
    ),
  ),
);
}
}