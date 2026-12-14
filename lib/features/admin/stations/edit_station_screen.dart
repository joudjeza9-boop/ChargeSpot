import 'package:flutter/material.dart';
import 'package:charge_spot/features/admin/admin_colors.dart';
import 'stations_screen.dart';

class EditStationScreen extends StatefulWidget {
  const EditStationScreen({super.key, this.station});
  final Station? station;

  @override
  State<EditStationScreen> createState() => _EditStationScreenState();
}

class _EditStationScreenState extends State<EditStationScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _locationController;
  late final TextEditingController _hoursController;
  late final TextEditingController _priceController;
  bool _active = true;

  @override
  void initState() {
    super.initState();
    final station = widget.station;
    _nameController = TextEditingController(text: station?.name ?? '');
    _locationController = TextEditingController(text: station?.location ?? '');
    _hoursController = TextEditingController(text: station?.hours ?? '24 hours');
    _priceController = TextEditingController(text: station?.price ?? '1.05');
    _active = station == null || station!.status == 'Active';
  }

  @override
  void dispose() {
    _nameController.dispose();
    _locationController.dispose();
    _hoursController.dispose();
    _priceController.dispose();
    super.dispose();
  }

  InputDecoration _decoration(String hint, IconData icon, {Widget? suffix}) {
    return InputDecoration(
      hintText: hint,
      hintStyle: const TextStyle(color: AdminColors.muted),
      prefixIcon: Icon(icon, color: AdminColors.muted),
      suffixIcon: suffix,
      filled: true,
      fillColor: AdminColors.surface,
      contentPadding: const EdgeInsets.symmetric(vertical: 19, horizontal: 16),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(17),
        borderSide: const BorderSide(color: AdminColors.border),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(17),
        borderSide: const BorderSide(color: AdminColors.accent, width: 1.5),
      ),
    );
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;
    final old = widget.station;
    final updated = Station(
      name: _nameController.text.trim(),
      location: _locationController.text.trim(),
      available: old?.available ?? 0,
      total: old?.total ?? 0,
      status: _active ? 'Active' : 'Inactive',
      hours: _hoursController.text.trim(),
      price: _priceController.text.trim(),
    );
    Navigator.pop(context, updated);
  }

  void _delete() {
    Navigator.pop(context, widget.station == null ? null : DeleteStationResult(widget.station!));
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.station != null;
    return Scaffold(
      backgroundColor: AdminColors.background,
      appBar: AppBar(
        backgroundColor: AdminColors.background,
        foregroundColor: AdminColors.accent,
        elevation: 0,
        centerTitle: true,
        title: Text(isEditing ? 'Edit Station' : 'Add Station',
          style: const TextStyle(color: AdminColors.text, fontWeight: FontWeight.w700)),
      ),
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
            children: [
              _label('Station Name'),
              TextFormField(
                controller: _nameController,
                style: const TextStyle(color: AdminColors.text),
                decoration: _decoration('Station name', Icons.bolt),
                validator: (value) => value == null || value.trim().isEmpty ? 'Enter station name' : null,
              ),
              const SizedBox(height: 22),
              _label('Location'),
              TextFormField(
                controller: _locationController,
                style: const TextStyle(color: AdminColors.text),
                decoration: _decoration('City or address', Icons.location_on_outlined,
                  suffix: TextButton(
                    onPressed: () => ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Map picker will be connected later.')),
                    ),
                    child: const Text('Pick on map'),
                  )),
                validator: (value) => value == null || value.trim().isEmpty ? 'Enter station location' : null,
              ),
              const SizedBox(height: 22),
              _label('Operating Hours'),
              TextFormField(
                controller: _hoursController,
                style: const TextStyle(color: AdminColors.text),
                decoration: _decoration('24 hours', Icons.access_time),
              ),
              const SizedBox(height: 22),
              _label('Price per kWh (SAR)'),
              TextFormField(
                controller: _priceController,
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                style: const TextStyle(color: AdminColors.text),
                decoration: _decoration('1.05', Icons.bar_chart),
                validator: (value) {
                  if (value == null || double.tryParse(value) == null) return 'Enter a valid price';
                  return null;
                },
              ),
              const SizedBox(height: 22),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 8),
                decoration: BoxDecoration(
                  color: AdminColors.surface,
                  borderRadius: BorderRadius.circular(17),
                  border: Border.all(color: AdminColors.border),
                ),
                child: SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Station Active', style: TextStyle(color: AdminColors.text)),
                  value: _active,
                  activeColor: AdminColors.accent,
                  onChanged: (value) => setState(() => _active = value),
                ),
              ),
              const SizedBox(height: 150),
              SizedBox(
                height: 58,
                child: ElevatedButton.icon(
                  onPressed: _save,
                  icon: const Icon(Icons.check),
                  label: const Text('Save Changes'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AdminColors.accent,
                    foregroundColor: AdminColors.accentDark,
                    shape: const StadiumBorder(),
                    textStyle: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
                  ),
                ),
              ),
              if (isEditing) ...[
                const SizedBox(height: 14),
                SizedBox(
                  height: 58,
                  child: OutlinedButton.icon(
                    onPressed: () => _confirmDelete(context),
                    icon: const Icon(Icons.delete_outline),
                    label: const Text('Delete Station'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AdminColors.red,
                      side: const BorderSide(color: AdminColors.red, width: 1.5),
                      shape: const StadiumBorder(),
                      textStyle: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _label(String value) => Padding(
    padding: const EdgeInsets.only(bottom: 9),
    child: Text(value, style: const TextStyle(color: AdminColors.muted, fontSize: 15)),
  );

  Future<void> _confirmDelete(BuildContext context) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: AdminColors.surface,
        title: const Text('Delete station?', style: TextStyle(color: AdminColors.text)),
        content: const Text('This station will be removed from the list.',
          style: TextStyle(color: AdminColors.muted)),
        actions: [
          TextButton(onPressed: () => Navigator.pop(dialogContext, false), child: const Text('Cancel')),
          TextButton(onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Delete', style: TextStyle(color: AdminColors.red))),
        ],
      ),
    );
    if (confirm == true && mounted) {
      Navigator.pop(context, DeleteStationResult(widget.station!));
    }
  }
}

// Returned only to identify a delete action in the parent screen.
class DeleteStationResult {
  const DeleteStationResult(this.station);
  final Station station;
}
