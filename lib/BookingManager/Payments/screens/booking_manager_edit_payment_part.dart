import 'package:flutter/material.dart';

import '../services/booking_manager_payments_service.dart';

Future<void> showBookingManagerEditPaymentDialog({
  required BuildContext context,
  required BookingManagerPayment payment,
  required String Function(int value) inrFormatter,
}) async {
  final String invoiceId = payment.id.isEmpty
      ? '-'
      : payment.id.substring(0, payment.id.length > 8 ? 8 : payment.id.length);

  await showDialog<void>(
    context: context,
    builder: (BuildContext dialogContext) {
      return AlertDialog(
        title: const Text('Payment Invoice'),
        content: SizedBox(
          width: 520,
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  'Invoice ID: $invoiceId',
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 8),
                Text('Booking ID: BK-${payment.bookingId}'),
                Text('Customer: ${payment.customer}'),
                Text('Payment Phase: ${payment.phase}'),
                Text('Payment Mode: ${payment.mode}'),
                Text('Payment Date: ${payment.date}'),
                const SizedBox(height: 8),
                Text(
                  'Amount: ${inrFormatter(payment.amount)}',
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                if (payment.note.trim().isNotEmpty) ...<Widget>[
                  const SizedBox(height: 8),
                  Text('Note: ${payment.note}'),
                ],
              ],
            ),
          ),
        ),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('Close'),
          ),
        ],
      );
    },
  );
}
