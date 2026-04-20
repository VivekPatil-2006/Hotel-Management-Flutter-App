import 'package:flutter/material.dart';
import 'package:hotel_management_system/Admin/Payments/services/services.dart';

class AdminPaymentDetailsScreen extends StatefulWidget {
  const AdminPaymentDetailsScreen({
    super.key,
    required this.payment,
  });

  final PaymentItem payment;

  @override
  State<AdminPaymentDetailsScreen> createState() => _AdminPaymentDetailsScreenState();
}

class _AdminPaymentDetailsScreenState extends State<AdminPaymentDetailsScreen> {
  final PaymentsService _service = const PaymentsService();
  PaymentSummary? _summary;
  List<PaymentPhase> _phases = <PaymentPhase>[];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadAll();
  }

  Future<void> _loadAll() async {
    setState(() {
      _loading = true;
    });

    try {
      final List<dynamic> results = await Future.wait<dynamic>(<Future<dynamic>>[
        _service.fetchPaymentSummary(widget.payment.bookingId),
        _service.fetchPaymentPhases(widget.payment.bookingId),
      ]);

      if (!mounted) {
        return;
      }

      setState(() {
        _summary = results[0] as PaymentSummary?;
        _phases = (results[1] as List<PaymentPhase>)..sort((PaymentPhase a, PaymentPhase b) => b.date.compareTo(a.date));
        _loading = false;
      });
    } catch (e) {
      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.toString().replaceFirst('Exception: ', ''))),
      );
      setState(() {
        _loading = false;
        _phases = <PaymentPhase>[];
      });
    }
  }

  PaymentItem get _payment => widget.payment;

  @override
  Widget build(BuildContext context) {
    final Widget body = _loading
        ? const Center(child: CircularProgressIndicator())
        : ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
            children: <Widget>[
              _buildHeader(context),
              const SizedBox(height: 16),
              _buildSummarySection(context),
              if (_summary != null) ...<Widget>[
                const SizedBox(height: 16),
                _buildBreakdownSection(context),
              ],
              const SizedBox(height: 16),
              _buildPhaseSection(context),
            ],
          );

    return Scaffold(
      appBar: AppBar(
        title: const Text('Payment Details'),
        backgroundColor: Theme.of(context).colorScheme.primary,
        foregroundColor: Colors.white,
        actions: <Widget>[
          IconButton(
            onPressed: _loadAll,
            icon: const Icon(Icons.refresh),
            tooltip: 'Refresh',
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: _loadAll,
        child: body,
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    final PaymentSummary? summary = _summary;
    final String customer = summary?.customerName ?? _payment.customer;
    final String bookingCode = summary?.bookingCode ?? _payment.bookingCode;
    final bool completed = (_summary?.pendingAmount ?? _payment.pendingAmount) <= 0;
    final Color chipColor = completed ? Colors.green.shade600 : Colors.orange.shade700;

    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        bookingCode.isEmpty ? 'Booking ${_payment.bookingId}' : bookingCode,
                        style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w700),
                      ),
                      const SizedBox(height: 4),
                      Text(customer, style: Theme.of(context).textTheme.titleMedium),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: chipColor.withOpacity(0.12),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Text(
                    completed ? 'Completed' : 'Pending',
                    style: TextStyle(
                      color: chipColor,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 12,
              runSpacing: 8,
              children: <Widget>[
                _InfoChip(label: 'Last phase', value: _payment.lastPhase.isEmpty ? '-' : _payment.lastPhase),
                _InfoChip(label: 'Last date', value: _payment.lastDate.isEmpty ? '-' : _payment.lastDate),
                _InfoChip(label: 'Last mode', value: _payment.lastMode.isEmpty ? '-' : _payment.lastMode),
              ],
            ),
            if (_payment.lastNote.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(top: 12),
                child: Text('Note: ${_payment.lastNote}', style: const TextStyle(color: Colors.grey)),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildSummarySection(BuildContext context) {
    final double totalBill = _summary?.totalBill ?? _payment.totalBill;
    final double totalPaid = _summary?.paidAmount ?? _payment.totalPaid;
    final double pending = _summary?.pendingAmount ?? _payment.pendingAmount;
    final int paymentCount = _summary?.paymentCount ?? _phases.length;
    final String nextPhase = _summary?.nextSuggestedPhase ?? (_payment.pendingAmount <= 0 ? 'Completed' : 'Next Phase');

    final List<_SummaryStat> stats = <_SummaryStat>[
      _SummaryStat(
        label: 'Total bill',
        value: _formatCurrency(totalBill),
        icon: Icons.receipt_long,
        color: Theme.of(context).colorScheme.primary,
      ),
      _SummaryStat(
        label: 'Paid',
        value: _formatCurrency(totalPaid),
        icon: Icons.check_circle_outline,
        color: Colors.green.shade600,
      ),
      _SummaryStat(
        label: 'Pending',
        value: _formatCurrency(pending),
        icon: Icons.pending_actions_outlined,
        color: pending <= 0 ? Colors.green.shade600 : Colors.orange.shade700,
      ),
      _SummaryStat(
        label: 'Payments',
        value: '$paymentCount • $nextPhase',
        icon: Icons.timeline_outlined,
        color: Colors.indigo.shade600,
      ),
    ];

    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints constraints) {
        final double maxWidth = constraints.maxWidth;
        final double cardWidth = maxWidth < 420 ? maxWidth : (maxWidth - 12) / 2;

        return Wrap(
          spacing: 12,
          runSpacing: 12,
          children: stats
              .map(
                (_SummaryStat stat) => SizedBox(
                  width: cardWidth,
                  child: Card(
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Icon(stat.icon, color: stat.color),
                          const SizedBox(height: 12),
                          Text(
                            stat.value,
                            style: Theme.of(context).textTheme.titleLarge?.copyWith(
                                  fontWeight: FontWeight.w700,
                                  color: stat.color,
                                ),
                          ),
                          const SizedBox(height: 4),
                          Text(stat.label, style: const TextStyle(color: Colors.grey)),
                        ],
                      ),
                    ),
                  ),
                ),
              )
              .toList(),
        );
      },
    );
  }

  Widget _buildBreakdownSection(BuildContext context) {
    final PaymentSummary? summary = _summary;
    if (summary == null) {
      return const SizedBox.shrink();
    }

    final List<Map<String, dynamic>> breakdown = <Map<String, dynamic>>[
      <String, dynamic>{'label': 'Rooms', 'value': summary.roomTotal},
      <String, dynamic>{'label': 'Meals', 'value': summary.mealTotal},
      <String, dynamic>{'label': 'Amenities', 'value': summary.amenityTotal},
    ];

    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            const Text('Bill breakdown', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
            const SizedBox(height: 12),
            ...breakdown.map((Map<String, dynamic> item) {
              final String label = item['label'] as String? ?? '-';
              final double value = (item['value'] as double?) ?? 0;
              return Padding(
                padding: const EdgeInsets.symmetric(vertical: 6),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: <Widget>[
                    Text(label, style: const TextStyle(fontSize: 14)),
                    Text(
                      _formatCurrency(value),
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                  ],
                ),
              );
            }),
          ],
        ),
      ),
    );
  }

  Widget _buildPhaseSection(BuildContext context) {
    if (_phases.isEmpty) {
      return Card(
        elevation: 0,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        child: const Padding(
          padding: EdgeInsets.all(24),
          child: Center(child: Text('No payment phases recorded yet.')),
        ),
      );
    }

    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            const Text('Payment timeline', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
            const SizedBox(height: 12),
            ..._phases.map((PaymentPhase phase) {
              return Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: <Widget>[
                        Text(
                          phase.phase,
                          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                        ),
                        Text(
                          _formatCurrency(phase.amount),
                          style: const TextStyle(fontWeight: FontWeight.w700),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text('${phase.date.isEmpty ? 'Unknown date' : phase.date} • ${phase.mode.isEmpty ? 'Unknown mode' : phase.mode}',
                        style: const TextStyle(color: Colors.grey)),
                    if (phase.note.isNotEmpty)
                      Text('Note: ${phase.note}', style: const TextStyle(color: Colors.grey)),
                    if (_phases.last != phase)
                      const Divider(height: 20),
                  ],
                ),
              );
            }),
          ],
        ),
      ),
    );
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

class _InfoChip extends StatelessWidget {
  const _InfoChip({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.grey.shade200,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(label, style: const TextStyle(fontSize: 11, color: Colors.grey)),
          Text(
            value.isEmpty ? '-' : value,
            style: const TextStyle(fontWeight: FontWeight.w600),
          ),
        ],
      ),
    );
  }
}

class _SummaryStat {
  const _SummaryStat({
    required this.label,
    required this.value,
    required this.icon,
    required this.color,
  });

  final String label;
  final String value;
  final IconData icon;
  final Color color;
}
