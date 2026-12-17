
import 'package:flutter/material.dart';

import '../auth/auth_screen.dart' show kCyan, kFieldBg, kBorder;

// ======================= Payment Methods (S9) =======================

class PaymentCard {
  final String holder;
  final String last4; // only the last 4 digits are kept (demo data)
  final String expiry; // MM/YY

  const PaymentCard(this.holder, this.last4, this.expiry);
}

// Cards stay saved while the app is running (demo data)
final _cards = <PaymentCard>[const PaymentCard('Test User', '4242', '12/28')];

class PaymentMethodsScreen extends StatefulWidget {
  const PaymentMethodsScreen({super.key});

  @override
  State<PaymentMethodsScreen> createState() => _PaymentMethodsScreenState();
}

class _PaymentMethodsScreenState extends State<PaymentMethodsScreen> {
  Future<void> _addCard() async {
    final result = await showDialog<PaymentCard>(
      context: context,
      builder: (_) => const _CardDialog(),
    );
    if (result == null || !mounted) return;
    setState(() => _cards.add(result));
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Card added')),
    );
  }

  Future<void> _remove(int i) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: kFieldBg,
        title: const Text('Remove card?'),
        content: Text('Card ending in ${_cards[i].last4} will be removed.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Keep'),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Remove', style: TextStyle(color: Colors.redAccent)),
          ),
        ],
      ),
    );
    if (ok != true || !mounted) return;
    setState(() => _cards.removeAt(i));
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Card removed')),
    );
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
                          'Payment Methods',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                              fontSize: 18, fontWeight: FontWeight.bold),
                        ),
                      ),
                      const SizedBox(width: 48),
                    ],
                  ),
                  const SizedBox(height: 16),
                  if (_cards.isEmpty)
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 40),
                      child: Center(
                        child: Text('No saved cards',
                            style: TextStyle(color: Colors.white70)),
                      ),
                    ),
                  for (var i = 0; i < _cards.length; i++) _card(i),
                  const SizedBox(height: 4),
                  SizedBox(
                    height: 46,
                    child: ElevatedButton.icon(
                      onPressed: _addCard,
                      icon: const Icon(Icons.add),
                      label: const Text('Add Card'),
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
    final c = _cards[i];
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: kFieldBg,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: kBorder),
      ),
      child: Row(
        children: [
          const Icon(Icons.credit_card, color: kCyan, size: 32),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('•••• •••• •••• ${c.last4}',
                    style: const TextStyle(
                        fontSize: 16, fontWeight: FontWeight.bold)),
                const SizedBox(height: 4),
                Text('${c.holder}  •  Expires ${c.expiry}',
                    style:
                        const TextStyle(color: Colors.white70, fontSize: 13)),
              ],
            ),
          ),
          IconButton(
            onPressed: () => _remove(i),
            icon: const Icon(Icons.delete_outline, size: 22),
          ),
        ],
      ),
    );
  }
}

// ======================= Add Card Dialog =======================

class _CardDialog extends StatefulWidget {
  const _CardDialog();

  @override
  State<_CardDialog> createState() => _CardDialogState();
}

class _CardDialogState extends State<_CardDialog> {
  final _formKey = GlobalKey<FormState>();
  final _holder = TextEditingController();
  final _number = TextEditingController();
  final _expiry = TextEditingController();

  @override
  void dispose() {
    _holder.dispose();
    _number.dispose();
    _expiry.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: kFieldBg,
      title: const Text('Add Card'),
      content: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                controller: _holder,
                decoration: const InputDecoration(labelText: 'Card holder name'),
                validator: (v) =>
                    (v ?? '').trim().isEmpty ? 'Required' : null,
              ),
              TextFormField(
                controller: _number,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: 'Card number (16 digits)'),
                validator: (v) {
                  final t = (v ?? '').replaceAll(' ', '');
                  if (t.isEmpty) return 'Required';
                  if (!RegExp(r'^\d{16}$').hasMatch(t)) {
                    return 'Enter 16 digits';
                  }
                  return null;
                },
              ),
              TextFormField(
                controller: _expiry,
                keyboardType: TextInputType.datetime,
                decoration: const InputDecoration(labelText: 'Expiry (MM/YY)'),
                validator: (v) {
                  final t = (v ?? '').trim();
                  if (t.isEmpty) return 'Required';
                  if (!RegExp(r'^(0[1-9]|1[0-2])/\d{2}$').hasMatch(t)) {
                    return 'Use MM/YY';
                  }
                  return null;
                },
              ),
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
            final digits = _number.text.replaceAll(' ', '');
            Navigator.of(context).pop(PaymentCard(
              _holder.text.trim(),
              digits.substring(digits.length - 4),
              _expiry.text.trim(),
            ));
          },
          child: const Text('Save', style: TextStyle(color: kCyan)),
        ),
      ],
    );
  }
}

// Used by the charging screen to pay with the first saved card.
List<PaymentCard> get savedCards => _cards;
