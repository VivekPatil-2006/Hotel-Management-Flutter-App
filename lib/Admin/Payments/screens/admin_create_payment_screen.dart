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

  void _goBack() {
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final Size screenSize = MediaQuery.of(context).size;
    final bool isLargeScreen = screenSize.width >= 800;
    final bool isMediumScreen = screenSize.width >= 600 && screenSize.width < 800;
    final EdgeInsets screenPadding = EdgeInsets.symmetric(
      horizontal: isLargeScreen ? 32 : (isMediumScreen ? 24 : 16),
      vertical: 16,
    );

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Theme.of(context).colorScheme.primary,
        foregroundColor: Colors.white,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: _goBack,
          tooltip: 'Back to Payments',
        ),
        title: const Text('Add Payment'),
        elevation: 2,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: screenPadding,
          child: Center(
            child: ConstrainedBox(
              constraints: BoxConstraints(
                maxWidth: isLargeScreen ? 1000 : double.infinity,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Booking ID Dropdown
                  _buildBookingDropdown(),
                  const SizedBox(height: 16),

                  // Phase and Mode in responsive layout
                  if (isLargeScreen)
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(child: _buildPhaseDropdown()),
                        const SizedBox(width: 16),
                        Expanded(child: _buildModeDropdown()),
                      ],
                    )
                  else
                    Column(
                      children: [
                        _buildPhaseDropdown(),
                        const SizedBox(height: 12),
                        _buildModeDropdown(),
                      ],
                    ),

                  const SizedBox(height: 16),

                  // Amount and Date in responsive layout
                  if (isMediumScreen || isLargeScreen)
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(child: _buildAmountField()),
                        const SizedBox(width: 16),
                        Expanded(child: _buildDateButton()),
                      ],
                    )
                  else
                    Column(
                      children: [
                        _buildAmountField(),
                        const SizedBox(height: 12),
                        _buildDateButton(),
                      ],
                    ),

                  const SizedBox(height: 16),

                  // Note field
                  _buildNoteField(),

                  const SizedBox(height: 24),

                  // Submit button
                  _buildSubmitButton(),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildBookingDropdown() {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(8),
      ),
      child: DropdownButtonFormField<String>(
        initialValue: _bookingId.isEmpty ? null : _bookingId,
        decoration: const InputDecoration(
          labelText: 'Booking ID *',
          border: OutlineInputBorder(),
          contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 16),
        ),
        items: widget.bookings
            .map(
              (BookingLite booking) => DropdownMenuItem<String>(
            value: booking.id,
            child: Text(
              'BK-${booking.id.length > 8 ? booking.id.substring(0, 8) : booking.id} - ${booking.customerName}',
              overflow: TextOverflow.ellipsis,
            ),
          ),
        )
            .toList(),
        onChanged: (String? value) {
          setState(() {
            _bookingId = value ?? '';
          });
        },
        isExpanded: true,
        menuMaxHeight: 300,
      ),
    );
  }

  Widget _buildPhaseDropdown() {
    return DropdownButtonFormField<String>(
      initialValue: _phase,
      decoration: const InputDecoration(
        labelText: 'Payment Phase',
        border: OutlineInputBorder(),
        contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 16),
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
      isExpanded: true,
    );
  }

  Widget _buildModeDropdown() {
    return DropdownButtonFormField<String>(
      initialValue: _mode,
      decoration: const InputDecoration(
        labelText: 'Payment Mode',
        border: OutlineInputBorder(),
        contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 16),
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
        DropdownMenuItem<String>(
          value: 'Card',
          child: Text('Card'),
        ),
        DropdownMenuItem<String>(
          value: 'Bank Transfer',
          child: Text('Bank Transfer'),
        ),
      ],
      onChanged: (String? value) {
        setState(() {
          _mode = value ?? 'Online';
        });
      },
      isExpanded: true,
    );
  }

  Widget _buildAmountField() {
    return TextField(
      controller: _amountController,
      keyboardType: TextInputType.number,
      decoration: const InputDecoration(
        labelText: 'Amount (INR) *',
        border: OutlineInputBorder(),
        contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 16),
        prefixText: '₹ ',
        prefixStyle: TextStyle(fontWeight: FontWeight.bold),
      ),
    );
  }

  Widget _buildDateButton() {
    return OutlinedButton(
      onPressed: _pickDate,
      style: OutlinedButton.styleFrom(
        padding: const EdgeInsets.symmetric(vertical: 16),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8),
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.calendar_today,
            size: 18,
            color: Theme.of(context).colorScheme.primary,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              _paymentDate == null ? 'Select Date *' : _toYmd(_paymentDate!),
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 14,
                color: _paymentDate == null
                    ? Colors.grey.shade600
                    : Theme.of(context).textTheme.bodyLarge?.color,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNoteField() {
    return TextField(
      controller: _noteController,
      maxLines: 3,
      decoration: const InputDecoration(
        labelText: 'Note / Remarks',
        border: OutlineInputBorder(),
        contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 12),
        hintText: 'Optional: Add any additional notes about this payment',
      ),
    );
  }

  Widget _buildSubmitButton() {
    return SizedBox(
      height: 52,
      width: double.infinity,
      child: ElevatedButton(
        onPressed: _isSaving ? null : _save,
        style: ElevatedButton.styleFrom(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
          elevation: 2,
        ),
        child: Text(
          _isSaving ? 'Recording Payment...' : 'Record Payment',
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
        ),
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