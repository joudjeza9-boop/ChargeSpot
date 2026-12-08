import 'package:flutter/material.dart';

import '../auth/auth_screen.dart' show kCyan, kFieldBg, kBorder;

// ======================= My Vehicles (14) =======================

class Vehicle {
  final String name;
  final String year;
  final String battery; // kWh

  const Vehicle(this.name, this.year, this.battery);
}

// تبقى السيارات محفوظة طول ما التطبيق شغال (بيانات تجريبية)
final _vehicles = <Vehicle>[const Vehicle('Tesla Model 3', '2023', '75')];

class VehiclesScreen extends StatefulWidget {
  const VehiclesScreen({super.key});

  @override
  State<VehiclesScreen> createState() => _VehiclesScreenState();
}

class _VehiclesScreenState extends State<VehiclesScreen> {
  // إضافة سيارة جديدة أو تعديل سيارة موجودة
  Future<void> _openForm([int? index]) async {
    final result = await showDialog<Vehicle>(
      context: context,
      builder: (_) => _VehicleDialog(
        vehicle: index == null ? null : _vehicles[index],
      ),
    );
    if (result == null || !mounted) return;
    setState(() {
      if (index == null) {
        _vehicles.add(result);
      } else {
        _vehicles[index] = result;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFF0A3A47), Color(0xFF04141A)],
          ),
        ),
        child: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: ListView(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
                children: [
                  Row(
                    children: [
                      IconButton(
                        onPressed: () => Navigator.of(context).pop(),
                        icon: const Icon(Icons.arrow_back_ios_new,
                            color: kCyan, size: 20),
                      ),
                      const Expanded(
                        child: Text(
                          'My Vehicles',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                              fontSize: 18, fontWeight: FontWeight.bold),
                        ),
                      ),
                      const SizedBox(width: 48),
                    ],
                  ),
                  const SizedBox(height: 16),
                  for (var i = 0; i < _vehicles.length; i++) _card(i),
                  const SizedBox(height: 4),
                  SizedBox(
                    height: 46,
                    child: ElevatedButton.icon(
                      onPressed: _openForm,
                      icon: const Icon(Icons.add),
                      label: const Text('Add Vehicle'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: kCyan,
                        foregroundColor: Colors.black,
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14)),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _card(int i) {
    final v = _vehicles[i];

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: kFieldBg,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: kBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Align(
            alignment: Alignment.centerRight,
            child: IconButton(
              onPressed: () => _openForm(i),
              icon: const Icon(Icons.edit_outlined, size: 20),
            ),
          ),
          // صورة السيارة: إذا ما فيه صورة تطلع أيقونة
          SizedBox(
            height: 130,
            width: double.infinity,
            child: Image.asset(
              'assets/images/my_car.png',
              fit: BoxFit.contain,
              errorBuilder: (_, __, ___) => const Icon(
                  Icons.directions_car_filled_rounded,
                  size: 100,
                  color: Colors.white70),
            ),
          ),
          const SizedBox(height: 12),
          Text(v.name,
              style:
                  const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
          const SizedBox(height: 4),
          Text('${v.year}  •  ${v.battery} kWh',
              style: const TextStyle(color: Colors.white70, fontSize: 13)),
        ],
      ),
    );
  }
}

// ======================= Add / Edit Dialog =======================

class _VehicleDialog extends StatefulWidget {
  final Vehicle? vehicle;

  const _VehicleDialog({this.vehicle});

  @override
  State<_VehicleDialog> createState() => _VehicleDialogState();
}

class _VehicleDialogState extends State<_VehicleDialog> {
  final _formKey = GlobalKey<FormState>();
  late final _name = TextEditingController(text: widget.vehicle?.name);
  late final _year = TextEditingController(text: widget.vehicle?.year);
  late final _battery = TextEditingController(text: widget.vehicle?.battery);

  @override
  void dispose() {
    _name.dispose();
    _year.dispose();
    _battery.dispose();
    super.dispose();
  }

  Widget _field(TextEditingController c, String label, {bool number = false}) {
    return TextFormField(
      controller: c,
      keyboardType: number ? TextInputType.number : TextInputType.text,
      decoration: InputDecoration(labelText: label),
      validator: (v) {
        final text = (v ?? '').trim();
        if (text.isEmpty) return 'Required';
        if (number && num.tryParse(text) == null) return 'Numbers only';
        return null;
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: kFieldBg,
      title: Text(widget.vehicle == null ? 'Add Vehicle' : 'Edit Vehicle'),
      content: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _field(_name, 'Model'),
              _field(_year, 'Year', number: true),
              _field(_battery, 'Battery (kWh)', number: true),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        TextButton(
          onPressed: () {
            if (!_formKey.currentState!.validate()) return;
            Navigator.of(context).pop(Vehicle(
                _name.text.trim(), _year.text.trim(), _battery.text.trim()));
          },
          child: const Text('Save', style: TextStyle(color: kCyan)),
        ),
      ],
    );
  }
}
