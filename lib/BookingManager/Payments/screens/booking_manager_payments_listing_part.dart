import 'package:flutter/material.dart';

import '../services/booking_manager_payments_service.dart';

class BookingManagerPaymentsListingPart extends StatelessWidget {
  const BookingManagerPaymentsListingPart({
    super.key,
    required this.payments,
    required this.saving,
    required this.onSearchChanged,
    required this.onAddPayment,
    required this.onOpenPayment,
    required this.inrFormatter,
    required this.modeColor,
  });

  final List<BookingManagerPayment> payments;
  final bool saving;
  final ValueChanged<String> onSearchChanged;
  final VoidCallback onAddPayment;
  final ValueChanged<BookingManagerPayment> onOpenPayment;
  final String Function(int value) inrFormatter;
  final Color Function(String mode) modeColor;

  @override
  Widget build(BuildContext context) {
    final double screenWidth = MediaQuery.of(context).size.width;

    return ListView(
      padding: const EdgeInsets.all(12),
      children: <Widget>[
        /// 🔍 Search + Add Button
        LayoutBuilder(
          builder: (context, constraints) {
            final isMobile = constraints.maxWidth < 600;

            return isMobile
                ? Column(
              children: [
                TextField(
                  onChanged: onSearchChanged,
                  decoration: InputDecoration(
                    hintText:
                    'Search payments by customer or booking id',
                    prefixIcon: const Icon(Icons.search),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: saving ? null : onAddPayment,
                    icon: const Icon(Icons.add),
                    label: const Text('Add Payment'),
                  ),
                ),
              ],
            )
                : Row(
              children: [
                Expanded(
                  child: TextField(
                    onChanged: onSearchChanged,
                    decoration: InputDecoration(
                      hintText:
                      'Search payments by customer or booking id',
                      prefixIcon: const Icon(Icons.search),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                ElevatedButton.icon(
                  onPressed: saving ? null : onAddPayment,
                  icon: const Icon(Icons.add),
                  label: const Text('Add Payment'),
                ),
              ],
            );
          },
        ),

        const SizedBox(height: 12),

        if (saving)
          const Padding(
            padding: EdgeInsets.only(bottom: 12),
            child: LinearProgressIndicator(),
          ),

        Text(
          'Total Payments: ${payments.length}',
          style: const TextStyle(
            fontSize: 13,
            color: Colors.grey,
            fontWeight: FontWeight.w600,
          ),
        ),

        const SizedBox(height: 8),

        if (payments.isEmpty)
          const Card(
            child: Padding(
              padding: EdgeInsets.all(16),
              child: Text('No payments found'),
            ),
          )
        else
          Card(
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  minWidth: screenWidth, // 🔥 Important for responsiveness
                ),
                child: Column(
                  children: [
                    /// 🔹 Header Row
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 12),
                      decoration: const BoxDecoration(
                        border: Border(
                          bottom: BorderSide(color: Color(0xFFE6E6E6)),
                        ),
                      ),
                      child: const Row(
                        children: [
                          SizedBox(
                              width: 120,
                              child: Text('Booking',
                                  style:
                                  TextStyle(fontWeight: FontWeight.w600))),
                          SizedBox(
                              width: 160,
                              child: Text('Customer',
                                  style:
                                  TextStyle(fontWeight: FontWeight.w600))),
                          SizedBox(
                              width: 120,
                              child: Text('Phase',
                                  style:
                                  TextStyle(fontWeight: FontWeight.w600))),
                          SizedBox(
                              width: 120,
                              child: Text('Amount',
                                  style:
                                  TextStyle(fontWeight: FontWeight.w600))),
                          SizedBox(
                              width: 120,
                              child: Text('Date',
                                  style:
                                  TextStyle(fontWeight: FontWeight.w600))),
                          SizedBox(
                              width: 120,
                              child: Text('Mode',
                                  style:
                                  TextStyle(fontWeight: FontWeight.w600))),
                        ],
                      ),
                    ),

                    /// 🔹 Data Rows
                    ...payments.map((payment) {
                      final Color mode = modeColor(payment.mode);

                      final String bookingShort =
                      payment.bookingId.isEmpty
                          ? '-'
                          : payment.bookingId.substring(
                        0,
                        payment.bookingId.length > 8
                            ? 8
                            : payment.bookingId.length,
                      );

                      return InkWell(
                        onTap: () => onOpenPayment(payment),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 12, vertical: 12),
                          decoration: const BoxDecoration(
                            border: Border(
                              bottom:
                              BorderSide(color: Color(0xFFE6E6E6)),
                            ),
                          ),
                          child: Row(
                            children: [
                              SizedBox(
                                width: 120,
                                child: Text(
                                  'BK-$bookingShort',
                                  style: TextStyle(
                                    color: Theme.of(context)
                                        .colorScheme
                                        .primary,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                              SizedBox(
                                  width: 160,
                                  child: Text(payment.customer)),
                              SizedBox(
                                  width: 120,
                                  child: Text(payment.phase)),
                              SizedBox(
                                width: 120,
                                child: Text(
                                  inrFormatter(payment.amount),
                                  style: const TextStyle(
                                      fontWeight: FontWeight.w700),
                                ),
                              ),
                              SizedBox(
                                  width: 120,
                                  child: Text(payment.date)),
                              SizedBox(
                                width: 120,
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 8, vertical: 4),
                                  decoration: BoxDecoration(
                                    color: mode.withOpacity(0.1),
                                    borderRadius:
                                    BorderRadius.circular(12),
                                  ),
                                  child: Text(
                                    payment.mode,
                                    style: TextStyle(
                                      color: mode,
                                      fontWeight: FontWeight.w600,
                                      fontSize: 12,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    }),
                  ],
                ),
              ),
            ),
          ),
      ],
    );
  }
}