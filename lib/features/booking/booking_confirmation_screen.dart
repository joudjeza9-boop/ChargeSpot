
import 'dart:async';
import 'package:flutter/material.dart';
import 'my_booking_screen.dart';

class BookingConfirmationScreen extends StatefulWidget {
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
  State<BookingConfirmationScreen> createState() =>
      _BookingConfirmationScreenState();
}

class _BookingConfirmationScreenState extends State<BookingConfirmationScreen> {
  // S14 - the selected charger is held for 5 minutes while the booking is confirmed.
  // (For a quick demo you can change 300 to 10.)
  static const int holdSeconds = 300;

  int secondsLeft = holdSeconds;
  bool confirmed = false;
  Timer? timer;
  bool saved = false;

  // Save the booking once in the shared list (shown in My Bookings).
  void _save() {
    if (saved) return;
    saved = true;
    myBookings.add(BookingItem(widget.connector, widget.date, widget.time));
  }

  bool get expired => secondsLeft <= 0 && !confirmed;

  @override
  void initState() {
    super.initState();
    timer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (secondsLeft > 0) {
        setState(() => secondsLeft--);
      } else {
        t.cancel();
      }
    });
  }

  @override
  void dispose() {
    timer?.cancel();
    super.dispose();
  }

  String get holdText {
    final m = (secondsLeft ~/ 60).toString().padLeft(2, '0');
    final s = (secondsLeft % 60).toString().padLeft(2, '0');
    return '$m:$s';
  }

  @override
  Widget build(BuildContext context) {
    const background = Color(0xFF06171E);
    const cyan = Color(0xFF00DDF3);

    // S14 - hold banner (held / confirmed / released)
    final String bannerText = confirmed
        ? 'Reservation confirmed'
        : expired
            ? 'Hold expired: the reservation was released'
            : 'Charger held for $holdText';
    final Color bannerColor = confirmed
        ? Colors.greenAccent
        : expired
            ? Colors.redAccent
            : cyan;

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
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.symmetric(vertical: 10),
              decoration: BoxDecoration(
                color: bannerColor.withOpacity(0.12),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: bannerColor),
              ),
              child: Text(
                bannerText,
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: bannerColor,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            const SizedBox(height: 20),
            Card(
              color: const Color(0xFF102B35),
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Connector: ${widget.connector}',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 17,
                      ),
                    ),
                    const SizedBox(height: 18),
                    Text(
                      'Date: ${widget.date.day}/${widget.date.month}/${widget.date.year}',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 17,
                      ),
                    ),
                    const SizedBox(height: 18),
                    Text(
                      'Time: ${widget.time.format(context)}',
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
              onPressed: expired
                  ? null
                  : () {
                      timer?.cancel();
                      _save();
                      setState(() => confirmed = true);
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
              onPressed: expired
                  ? null
                  : () {
                _save();
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const MyBookingsScreen(),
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
