import 'package:flutter/material.dart';
import 'package:hotel_management_system/Admin/Drawer/widgets/admin_drawer.dart';
import 'package:hotel_management_system/Admin/Payments/screens/admin_create_payment_screen.dart';
import 'package:hotel_management_system/Admin/Payments/services/services.dart';

class AdminPaymentsScreen extends StatefulWidget {
  const AdminPaymentsScreen({super.key});

  @override
  State<AdminPaymentsScreen> createState() => _AdminPaymentsScreenState();
}

class _AdminPaymentsScreenState extends State<AdminPaymentsScreen> {
  final PaymentsService _service = const PaymentsService();
  final TextEditingController _searchController = TextEditingController();

  List<PaymentItem> _payments = <PaymentItem>[];
  List<BookingLite> _bookings = <BookingLite>[];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadPayments();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadPayments() async {
    setState(() {
      _isLoading = true;
    });

    try {
      final List<BookingLite> bookings = await _service.fetchBookings();
      final List<PaymentItem> payments =
          await _service.fetchPaymentsByBookings(bookings);

      if (!mounted) {
        return;
      }

      setState(() {
        _bookings = bookings;
        _payments = payments;
      });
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
          _isLoading = false;
        });
      }
    }
  }

  Future<void> _openCreate() async {
    final bool? refresh = await Navigator.of(context).push<bool>(
      MaterialPageRoute<bool>(
        builder: (_) => AdminCreatePaymentScreen(bookings: _bookings),
      ),
    );

    if (refresh == true) {
      await _loadPayments();
    }
  }

  List<PaymentItem> get _filtered {
    final String query = _searchController.text.trim().toLowerCase();
    if (query.isEmpty) {
      return _payments;
    }

    return _payments.where((PaymentItem payment) {
      return payment.customer.toLowerCase().contains(query) ||
          payment.bookingId.toLowerCase().contains(query);
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final List<PaymentItem> filtered = _filtered;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Payments'),
        backgroundColor: Theme.of(context).colorScheme.primary,
        foregroundColor: Colors.white,
        actions: <Widget>[
          IconButton(
            onPressed: _openCreate,
            icon: const Icon(Icons.add),
            tooltip: 'Add Payment',
          ),
        ],
      ),
      drawer: const AdminDrawer(currentRoute: AdminDrawer.routePayments),
      body: Column(
        children: <Widget>[
          Padding(
            padding: const EdgeInsets.all(12),
            child: TextField(
              controller: _searchController,
              onChanged: (_) => setState(() {}),
              decoration: const InputDecoration(
                prefixIcon: Icon(Icons.search),
                hintText: 'Search payments...',
                border: OutlineInputBorder(),
              ),
            ),
          ),
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : filtered.isEmpty
                    ? const Center(child: Text('No payments found'))
                    : ListView.separated(
                        padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
                        itemCount: filtered.length,
                        separatorBuilder: (BuildContext context, int index) =>
                            const SizedBox(height: 8),
                        itemBuilder: (BuildContext context, int index) {
                          final PaymentItem payment = filtered[index];
                          final String bookingLabel =
                              payment.bookingId.length > 8
                                  ? payment.bookingId.substring(0, 8)
                                  : payment.bookingId;

                          return Card(
                            child: ListTile(
                              title: Text('BK-$bookingLabel • ${payment.customer}'),
                              subtitle: Text('${payment.date} • ${payment.phase}'),
                              trailing: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                crossAxisAlignment: CrossAxisAlignment.end,
                                children: <Widget>[
                                  Text(
                                    'INR ${payment.amount.toStringAsFixed(0)}',
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 8,
                                      vertical: 3,
                                    ),
                                    decoration: BoxDecoration(
                                      borderRadius: BorderRadius.circular(12),
                                      color: payment.mode == 'Online'
                                          ? Theme.of(context)
                                              .colorScheme
                                              .primary
                                              .withValues(alpha: 0.12)
                                          : Colors.green.withValues(alpha: 0.12),
                                    ),
                                    child: Text(
                                      payment.mode,
                                      style: TextStyle(
                                        fontSize: 12,
                                        color: payment.mode == 'Online'
                                            ? Theme.of(context).colorScheme.primary
                                            : Colors.green,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _openCreate,
        icon: const Icon(Icons.add),
        label: const Text('Add Payment'),
      ),
    );
  }
}
