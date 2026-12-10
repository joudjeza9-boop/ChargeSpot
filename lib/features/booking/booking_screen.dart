import 'package:flutter/material.dart';
import 'booking_confirmation_screen.dart';
class BookingScreen extends StatefulWidget {
const BookingScreen({super.key});
@override
State<BookingScreen> createState() => _BookingScreenState();
}
class _BookingScreenState extends State<BookingScreen> {
int selectedConnector = 0;
DateTime selectedDate = DateTime(2026, 11, 20);
TimeOfDay selectedTime = const TimeOfDay(hour: 10, minute: 0);
static const background = Color(0xFF06171E);
static const panel = Color(0xFF102B35);
static const cyan = Color(0xFF00DDF3);
Widget sectionTitle(String title) => Padding(
padding: const EdgeInsets.only(bottom: 12),
child: Text(title,
style: const TextStyle(
color: Colors.white,
fontSize: 16,
fontWeight: FontWeight.bold)),
);
@override
Widget build(BuildContext context) {
return Scaffold(
backgroundColor: background,
appBar: AppBar(
backgroundColor: background,
foregroundColor: Colors.white,
centerTitle: true,
title: const Text('Book a Charger',
style: TextStyle(fontSize: 18)),
),
body: SafeArea(
child: Padding(
padding: const EdgeInsets.all(22),
child: Column(
crossAxisAlignment: CrossAxisAlignment.start,
children: [
Row(
mainAxisAlignment: MainAxisAlignment.spaceAround,
children: [
_step(Icons.check_circle, 'Charger', true),
_step(Icons.looks_two_outlined, 'Time', true),
_step(Icons.close, 'Confirm', false),
],
),
const SizedBox(height: 32),
sectionTitle('Select Connector'),
Row(
children: [
_connector('CCS2', 'Up to 150 kW', 0),
const SizedBox(width: 12),
_connector('Type 2', 'Up to 22 kW', 1),
],
),
const SizedBox(height: 28),
sectionTitle('Select Date & Time'),
_selectionTile(
Icons.calendar_month,
'${selectedDate.day}/${selectedDate.month}/${selectedDate.year}',
() async {
final date = await showDatePicker(
context: context,
initialDate: selectedDate,
firstDate: DateTime(2026),
lastDate: DateTime(2030),
);
if (date != null) {
setState(() => selectedDate = date);
}
},
),
const SizedBox(height: 12),
_selectionTile(
Icons.access_time,
selectedTime.format(context),
() async {
final time = await showTimePicker(
context: context,
initialTime: selectedTime,
);
if (time != null) {
setState(() => selectedTime = time);
}
},
),
const Spacer(),
SizedBox(
width: double.infinity,
height: 54,
child: ElevatedButton(
onPressed: () {
  Navigator.push(
    context,
    MaterialPageRoute(
     builder: (context) => BookingConfirmationScreen(
  connector: selectedConnector == 0 ? 'CCS2' : 'Type 2',
  date: selectedDate,
  time: selectedTime,
),
    ),
  );
},
style: ElevatedButton.styleFrom(
backgroundColor: cyan,
foregroundColor: background,
shape: RoundedRectangleBorder(
borderRadius: BorderRadius.circular(14),
),
),
child: const Text('Continue',
style: TextStyle(
fontWeight: FontWeight.bold, fontSize: 17)),
),
),
],
),
),
),
);
}
Widget _step(IconData icon, String label, bool active) {
return Column(
children: [
Icon(icon, color: active ? cyan : Colors.white54),
const SizedBox(height: 7),
Text(label,
style: TextStyle(
color: active ? cyan : Colors.white54,
fontSize: 12)),
],
);
}
Widget _connector(String name, String subtitle, int index) {
final selected = selectedConnector == index;
return Expanded(
child: GestureDetector(
onTap: () => setState(() => selectedConnector = index),
child: Container(
height: 112,
decoration: BoxDecoration(
color: panel,
borderRadius: BorderRadius.circular(15),
border: Border.all(
color: selected ? cyan : Colors.white12,
width: selected ? 2 : 1,
),
),
child: Column(
mainAxisAlignment: MainAxisAlignment.center,
children: [
Icon(Icons.bolt, color: selected ? cyan : Colors.white),
const SizedBox(height: 5),
Text(name,
style: const TextStyle(
color: Colors.white,
fontWeight: FontWeight.bold)),
Text(subtitle,
style: const TextStyle(
color: Colors.white60, fontSize: 11)),
],
),
),
),
);
}
Widget _selectionTile(
IconData icon, String value, VoidCallback onTap) {
return ListTile(
onTap: onTap,
tileColor: panel,
shape: RoundedRectangleBorder(
borderRadius: BorderRadius.circular(12),
),
leading: Icon(icon, color: Colors.white),
title: Text(value,
style: const TextStyle(color: Colors.white)),
trailing: const Icon(
Icons.chevron_right,
color: Colors.white70,
),
);
}
}