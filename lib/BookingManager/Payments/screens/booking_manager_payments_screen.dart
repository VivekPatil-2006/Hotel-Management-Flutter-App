import 'package:flutter/material.dart';
import 'package:hotel_management_system/BookingManager/Drawers/widgets/booking_manager_drawer.dart';

import 'booking_manager_add_payment_part.dart';
import 'booking_manager_edit_payment_part.dart';
import 'booking_manager_payments_listing_part.dart';
import '../services/booking_manager_payments_service.dart';

class BookingManagerPaymentsScreen extends StatefulWidget {
  const BookingManagerPaymentsScreen({super.key});

  @override
  State<BookingManagerPaymentsScreen> createState() =>
      _BookingManagerPaymentsScreenState();
}

class _BookingManagerPaymentsScreenState
    extends State<BookingManagerPaymentsScreen> {
  final BookingManagerPaymentsService _service =
      const BookingManagerPaymentsService();

  bool _loading = true;
  bool _saving = false;

  List<BookingManagerPayment> _payments = <BookingManagerPayment>[];
  List<BookingManagerPaymentBookingOption> _bookingOptions =
      <BookingManagerPaymentBookingOption>[];
  String _search = '';

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() => _loading = true);

    try {
      final List<BookingManagerPaymentBookingOption> options =
          await _service.getBookingOptions();
      final List<BookingManagerPayment> payments = await _service.getPayments();

      payments.sort((a, b) {
        final int byDate = b.date.compareTo(a.date);
        if (byDate != 0) {
          return byDate;
        }
        return b.id.compareTo(a.id);
      });

      if (!mounted) return;

      setState(() {
        _bookingOptions = options;
        _payments = payments;
      });
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.toString().replaceFirst('Exception: ', ''))),
      );
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  String _inr(int value) {
    final String digits = value.toString();
    if (digits.length <= 3) {
      return 'INR $digits';
    }

    final String last3 = digits.substring(digits.length - 3);
    String rest = digits.substring(0, digits.length - 3);
    final List<String> parts = <String>[];

    while (rest.length > 2) {
      parts.insert(0, rest.substring(rest.length - 2));
      rest = rest.substring(0, rest.length - 2);
    }

    if (rest.isNotEmpty) {
      parts.insert(0, rest);
    }

    return 'INR ${parts.join(',')},$last3';
  }

  Color _modeColor(String mode) {
    if (mode.toLowerCase() == 'online') {
      return Theme.of(context).colorScheme.primary;
    }
    return Colors.green.shade700;
  }

  List<BookingManagerPayment> get _filteredPayments {
    final String q = _search.trim().toLowerCase();
    if (q.isEmpty) {
      return _payments;
    }

    return _payments.where((BookingManagerPayment payment) {
      return payment.customer.toLowerCase().contains(q) ||
          payment.bookingId.toLowerCase().contains(q);
    }).toList();
  }

  Future<void> _openAddPaymentDialog() async {
    final BookingManagerCreatePaymentPayload? payload =
        await showBookingManagerAddPaymentDialog(
      context: context,
      bookingOptions: _bookingOptions,
    );

    if (payload == null) {
      return;
    }

    setState(() => _saving = true);
    try {
      await _service.createPayment(payload);

      if (!mounted) return;

      await _loadData();

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Payment recorded successfully')),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.toString().replaceFirst('Exception: ', ''))),
      );
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _openEditPaymentDialog(BookingManagerPayment payment) async {
    await showBookingManagerEditPaymentDialog(
      context: context,
      payment: payment,
      inrFormatter: _inr,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Payments'),
        backgroundColor: Theme.of(context).colorScheme.primary,
        foregroundColor: Colors.white,
      ),
      drawer: const BookingManagerDrawer(
        currentRoute: BookingManagerDrawer.routePayments,
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: _loadData,
              child: BookingManagerPaymentsListingPart(
                payments: _filteredPayments,
                saving: _saving,
                onSearchChanged: (String value) {
                  setState(() => _search = value);
                },
                onAddPayment: _openAddPaymentDialog,
                onOpenPayment: _openEditPaymentDialog,
                inrFormatter: _inr,
                modeColor: _modeColor,
              ),
            ),
    );
  }
}
