import 'package:flutter/material.dart';
import 'package:hotel_management_system/Admin/Payments/screens/admin_payments_screen.dart';
import 'package:hotel_management_system/Admin/Payments/services/services.dart';

class AdminCreatePaymentScreen extends StatefulWidget {
  const AdminCreatePaymentScreen({
    super.key,
    required this.bookings,
  });

  final List<BookingLite> bookings;

  @override
  State<AdminCreatePaymentScreen> createState() => _AdminCreatePaymentScreenState();
}

class _AdminCreatePaymentScreenState extends State<AdminCreatePaymentScreen> {
  final PaymentsService _service = const PaymentsService();
  final TextEditingController _amountController = TextEditingController(text: '0');
  final TextEditingController _noteController = TextEditingController();

  String _bookingId = '';
  String _phase = 'Advance';
  String _mode = 'Online';
  DateTime? _paymentDate;
  bool _isSaving = false;

  @override
  void dispose() {
    _amountController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final DateTime now = DateTime.now();
    final DateTime initialDate = _paymentDate ?? now;

    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: initialDate,
      firstDate: DateTime(now.year - 1),
      lastDate: DateTime(now.year + 3),
    );

    if (picked == null) {
      return;
    }

    setState(() {
      _paymentDate = picked;
    });
  }

  Future<void> _save() async {
    final double amount = double.tryParse(_amountController.text.trim()) ?? 0;

    if (_bookingId.isEmpty || amount <= 0 || _paymentDate == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Booking ID, amount, and date are required')),
      );
      return;
    }

    setState(() {
      _isSaving = true;
    });

    final PaymentPayload payload = PaymentPayload(
      bookingId: _bookingId,
      phase: _phase,
      amount: amount,
      date: _toYmd(_paymentDate!),
      mode: _mode,
      note: _noteController.text.trim(),
    );

    try {
      await _service.createPayment(payload);
      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Payment recorded')),
      );
      Navigator.of(context).pop(true);
    } catch (e) {
      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.toString().replaceFirst('Exception: ', ''))),
      );
    } finally {
      if (mounted) {
        setState(() {
          _isSaving = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Theme.of(context).colorScheme.primary,
        foregroundColor: Colors.white,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () {
            Navigator.of(context).pushReplacement(
              MaterialPageRoute<void>(
                builder: (_) => const AdminPaymentsScreen(),
              ),
            );
          },
        ),
        title: const Text('Add Payment'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: <Widget>[
          DropdownButtonFormField<String>(
            initialValue: _bookingId.isEmpty ? null : _bookingId,
            decoration: const InputDecoration(
              labelText: 'Booking ID *',
              border: OutlineInputBorder(),
            ),
            items: widget.bookings
                .map(
                  (BookingLite booking) => DropdownMenuItem<String>(
                    value: booking.id,
                    child: Text('BK-${booking.id.length > 8 ? booking.id.substring(0, 8) : booking.id} - ${booking.customerName}'),
                  ),
                )
                .toList(),
            onChanged: (String? value) {
              setState(() {
                _bookingId = value ?? '';
              });
            },
          ),
          const SizedBox(height: 12),
          Row(
            children: <Widget>[
              Expanded(
                child: DropdownButtonFormField<String>(
                  initialValue: _phase,
                  decoration: const InputDecoration(
                    labelText: 'Payment Phase',
                    border: OutlineInputBorder(),
                  ),
                  items: const <DropdownMenuItem<String>>[
                    DropdownMenuItem<String>(
                      value: 'Advance',
                      child: Text('Advance'),
                    ),
                    DropdownMenuItem<String>(
                      value: 'Part Payment',
                      child: Text('Part Payment'),
                    ),
                    DropdownMenuItem<String>(
                      value: 'Final Payment',
                      child: Text('Final Payment'),
                    ),
                  ],
                  onChanged: (String? value) {
                    setState(() {
                      _phase = value ?? 'Advance';
                    });
                  },
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: DropdownButtonFormField<String>(
                  initialValue: _mode,
                  decoration: const InputDecoration(
                    labelText: 'Mode',
                    border: OutlineInputBorder(),
                  ),
                  items: const <DropdownMenuItem<String>>[
                    DropdownMenuItem<String>(
                      value: 'Online',
                      child: Text('Online'),
                    ),
                    DropdownMenuItem<String>(
                      value: 'Cash',
                      child: Text('Cash'),
                    ),
                  ],
                  onChanged: (String? value) {
                    setState(() {
                      _mode = value ?? 'Online';
                    });
                  },
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: <Widget>[
              Expanded(
                child: TextField(
                  controller: _amountController,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: 'Amount (INR) *',
                    border: OutlineInputBorder(),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: _pickDate,
                  icon: const Icon(Icons.calendar_today),
                  label: Text(
                    _paymentDate == null ? 'Date *' : _toYmd(_paymentDate!),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _noteController,
            maxLines: 3,
            decoration: const InputDecoration(
              labelText: 'Note',
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 20),
          SizedBox(
            height: 48,
            child: ElevatedButton(
              onPressed: _isSaving ? null : _save,
              child: Text(_isSaving ? 'Recording...' : 'Record Payment'),
            ),
          ),
        ],
      ),
    );
  }

  String _toYmd(DateTime date) {
    final String y = date.year.toString().padLeft(4, '0');
    final String m = date.month.toString().padLeft(2, '0');
    final String d = date.day.toString().padLeft(2, '0');
    return '$y-$m-$d';
  }
}
