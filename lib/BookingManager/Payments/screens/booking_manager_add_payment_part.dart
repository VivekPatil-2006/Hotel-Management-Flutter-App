import 'package:flutter/material.dart';

import '../services/booking_manager_payments_service.dart';

Future<BookingManagerCreatePaymentPayload?>
showBookingManagerAddPaymentDialog({
  required BuildContext context,
  required List<BookingManagerPaymentBookingOption> bookingOptions,
}) async {
  String bookingId = '';
  String phase = 'Advance';
  String amount = '';
  String date = '';
  String mode = 'Online';
  String note = '';

  bool valid() {
    return bookingId.trim().isNotEmpty &&
        date.trim().isNotEmpty &&
        (int.tryParse(amount.trim()) ?? 0) > 0;
  }

  final bool? shouldSave = await showDialog<bool>(
    context: context,
    builder: (BuildContext dialogContext) {
      return StatefulBuilder(
        builder: (BuildContext context, StateSetter setState) {
          final width = MediaQuery.of(context).size.width;
          final isMobile = width < 600;

          return AlertDialog(
            insetPadding: const EdgeInsets.all(16),
            title: const Text('Add Payment'),

            content: ConstrainedBox(
              constraints: BoxConstraints(
                maxWidth: isMobile ? double.infinity : 500,
                maxHeight: MediaQuery.of(context).size.height * 0.75,
              ),
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[

                    /// Booking Dropdown
                    DropdownButtonFormField<String>(
                      value: bookingId.isEmpty ? null : bookingId,
                      isExpanded: true,
                      decoration:
                      const InputDecoration(labelText: 'Booking *'),
                      items: bookingOptions.map((item) {
                        return DropdownMenuItem<String>(
                          value: item.id,
                          child: Text(
                            '${item.bookingCode} - ${item.customerName}',
                            overflow: TextOverflow.ellipsis,
                          ),
                        );
                      }).toList(),
                      onChanged: (value) {
                        setState(() => bookingId = value ?? '');
                      },
                    ),

                    /// Phase
                    DropdownButtonFormField<String>(
                      value: phase,
                      decoration: const InputDecoration(
                          labelText: 'Payment Phase'),
                      items: const [
                        'Advance',
                        'Part Payment',
                        'Final Payment',
                      ].map((item) {
                        return DropdownMenuItem(
                          value: item,
                          child: Text(item),
                        );
                      }).toList(),
                      onChanged: (value) {
                        if (value == null) return;
                        setState(() => phase = value);
                      },
                    ),

                    const SizedBox(height: 10),

                    /// Amount & Date Responsive
                    isMobile
                        ? Column(
                      children: [
                        TextFormField(
                          decoration: const InputDecoration(
                              labelText: 'Amount *'),
                          keyboardType: TextInputType.number,
                          onChanged: (value) {
                            setState(() => amount = value);
                          },
                        ),
                        const SizedBox(height: 10),
                        TextFormField(
                          decoration: const InputDecoration(
                              labelText: 'Date *'),
                          onChanged: (value) {
                            setState(() => date = value);
                          },
                        ),
                      ],
                    )
                        : Row(
                      children: [
                        Expanded(
                          child: TextFormField(
                            decoration: const InputDecoration(
                                labelText: 'Amount *'),
                            keyboardType: TextInputType.number,
                            onChanged: (value) {
                              setState(() => amount = value);
                            },
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: TextFormField(
                            decoration: const InputDecoration(
                                labelText: 'Date *'),
                            onChanged: (value) {
                              setState(() => date = value);
                            },
                          ),
                        ),
                      ],
                    ),

                    /// Mode
                    DropdownButtonFormField<String>(
                      value: mode,
                      decoration:
                      const InputDecoration(labelText: 'Mode'),
                      items: const ['Online', 'Cash'].map((item) {
                        return DropdownMenuItem(
                          value: item,
                          child: Text(item),
                        );
                      }).toList(),
                      onChanged: (value) {
                        if (value == null) return;
                        setState(() => mode = value);
                      },
                    ),

                    /// Note
                    TextFormField(
                      decoration: const InputDecoration(labelText: 'Note'),
                      maxLines: 2,
                      onChanged: (value) => note = value,
                    ),
                  ],
                ),
              ),
            ),

            /// Buttons
            actionsPadding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            actions: <Widget>[
              TextButton(
                onPressed: () =>
                    Navigator.of(dialogContext).pop(false),
                child: const Text('Cancel'),
              ),
              ElevatedButton(
                onPressed: valid()
                    ? () => Navigator.of(dialogContext).pop(true)
                    : null,
                child: const Text('Record Payment'),
              ),
            ],
          );
        },
      );
    },
  );

  if (shouldSave != true) return null;

  return BookingManagerCreatePaymentPayload(
    bookingId: bookingId,
    phase: phase,
    amount: amount,
    date: date,
    mode: mode,
    note: note,
  );
}