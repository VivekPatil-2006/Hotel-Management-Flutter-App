import 'package:flutter/material.dart';
import 'package:hotel_management_system/Admin/Drawer/widgets/admin_drawer.dart';
import 'package:hotel_management_system/Admin/Payments/screens/admin_create_payment_screen.dart';
import 'package:hotel_management_system/Admin/Payments/screens/admin_payment_details_screen.dart';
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
          payment.bookingId.toLowerCase().contains(query) ||
          payment.bookingCode.toLowerCase().contains(query) ||
          payment.status.toLowerCase().contains(query);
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
                : RefreshIndicator(
                    onRefresh: _loadPayments,
                    child: filtered.isEmpty
                        ? ListView(
                            physics: const AlwaysScrollableScrollPhysics(),
                            padding: const EdgeInsets.only(top: 120),
                            children: const <Widget>[
                              Center(child: Text('No payments found')),
                            ],
                          )
                        : ListView.separated(
                            padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
                            itemCount: filtered.length,
                            separatorBuilder: (BuildContext context, int index) =>
                                const SizedBox(height: 10),
                            itemBuilder: (BuildContext context, int index) {
                              final PaymentItem payment = filtered[index];
                              return _PaymentCard(
                                payment: payment,
                                formatCurrency: _formatCurrency,
                                statusColor: _statusColor(payment),
                                onTap: () => _openDetails(payment),
                              );
                            },
                          ),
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

  Future<void> _openDetails(PaymentItem payment) async {
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => AdminPaymentDetailsScreen(payment: payment),
      ),
    );
  }

  Color _statusColor(PaymentItem payment) {
    return payment.pendingAmount <= 0 ? Colors.green.shade600 : Colors.orange.shade700;
  }

  String _formatCurrency(double value) {
    final int rounded = value.round();
    final String digits = rounded.abs().toString();
    if (digits.length <= 3) {
      return 'INR ${rounded < 0 ? '-$digits' : digits}';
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
    final String formatted = parts.join(',');
    final String joined = formatted.isEmpty ? last3 : '$formatted,$last3';
    return 'INR ${rounded < 0 ? '-$joined' : joined}';
  }

}

class _PaymentCard extends StatelessWidget {
  const _PaymentCard({
    required this.payment,
    required this.formatCurrency,
    required this.statusColor,
    required this.onTap,
  });

  final PaymentItem payment;
  final String Function(double) formatCurrency;
  final Color statusColor;
  final VoidCallback onTap;

  String get _bookingLabel {
    if (payment.bookingCode.isNotEmpty) {
      return payment.bookingCode;
    }
    final String id = payment.bookingId;
    final String short = id.length > 8 ? id.substring(0, 8) : id;
    return 'BK-$short';
  }

  @override
  Widget build(BuildContext context) {
    final bool completed = payment.pendingAmount <= 0;
    final ThemeData theme = Theme.of(context);

    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Row(
                children: <Widget>[
                  Expanded(
                    child: Text(
                      _bookingLabel,
                      style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
                    decoration: BoxDecoration(
                      color: statusColor.withOpacity(0.12),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Text(
                      completed ? 'Completed' : 'Pending',
                      style: TextStyle(
                        color: statusColor,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              Text(
                payment.customer,
                style: theme.textTheme.titleMedium,
              ),
              const SizedBox(height: 12),
              Row(
                children: <Widget>[
                  Expanded(
                    child: _PaymentStat(
                      label: 'Total Bill',
                      value: formatCurrency(payment.totalBill),
                      valueColor: theme.colorScheme.primary,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _PaymentStat(
                      label: 'Paid',
                      value: formatCurrency(payment.totalPaid),
                      valueColor: Colors.green.shade700,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _PaymentStat(
                      label: 'Pending',
                      value: formatCurrency(payment.pendingAmount),
                      valueColor: completed ? Colors.green.shade700 : Colors.orange.shade700,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              const Divider(height: 22),
              _MetaRow(
                icon: Icons.timeline_outlined,
                label: 'Last phase',
                value: payment.lastPhase.isEmpty ? '-' : payment.lastPhase,
              ),
              const SizedBox(height: 6),
              _MetaRow(
                icon: Icons.calendar_month,
                label: 'Last payment date',
                value: payment.lastDate.isEmpty ? '-' : payment.lastDate,
              ),
              const SizedBox(height: 6),
              _MetaRow(
                icon: Icons.payments_outlined,
                label: 'Mode',
                value: payment.lastMode.isEmpty ? '-' : payment.lastMode,
              ),
              if (payment.lastNote.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: Text(
                    'Note: ${payment.lastNote}',
                    style: const TextStyle(color: Colors.grey),
                  ),
                ),
              const SizedBox(height: 4),
              Align(
                alignment: Alignment.centerRight,
                child: Text(
                  'Tap to view full statement',
                  style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.primary),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PaymentStat extends StatelessWidget {
  const _PaymentStat({
    required this.label,
    required this.value,
    this.valueColor,
  });

  final String label;
  final String value;
  final Color? valueColor;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(label, style: const TextStyle(fontSize: 12, color: Colors.grey)),
        const SizedBox(height: 4),
        Text(
          value,
          style: TextStyle(
            fontWeight: FontWeight.w700,
            color: valueColor ?? Theme.of(context).textTheme.bodyLarge?.color,
          ),
        ),
      ],
    );
  }
}

class _MetaRow extends StatelessWidget {
  const _MetaRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: <Widget>[
        Icon(icon, size: 18, color: Colors.grey.shade600),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            '$label: $value',
            style: const TextStyle(fontSize: 13),
          ),
        ),
      ],
    );
  }
}
