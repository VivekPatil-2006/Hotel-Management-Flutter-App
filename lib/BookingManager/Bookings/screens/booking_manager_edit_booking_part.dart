import 'package:flutter/material.dart';

import '../services/booking_manager_bookings_service.dart';

Future<String?> showBookingManagerEditBookingDialog(
  BuildContext context,
  BookingManagerBooking booking,
) async {
  String nextStatus = booking.status;

  final bool? shouldSave = await showDialog<bool>(
    context: context,
    builder: (BuildContext dialogContext) {
      return StatefulBuilder(
        builder: (BuildContext context, StateSetter setDialogState) {
          return AlertDialog(
            title: const Text('Edit Booking'),
            content: DropdownButtonFormField<String>(
              value: nextStatus,
              items: const <String>[
                'Pending',
                'Confirmed',
                'Cancelled',
                'Completed',
              ].map((String value) {
                return DropdownMenuItem<String>(
                  value: value,
                  child: Text(value),
                );
              }).toList(),
              onChanged: (String? value) {
                if (value == null) return;
                setDialogState(() => nextStatus = value);
              },
              decoration: const InputDecoration(labelText: 'Status'),
            ),
            actions: <Widget>[
              TextButton(
                onPressed: () => Navigator.of(dialogContext).pop(false),
                child: const Text('Cancel'),
              ),
              ElevatedButton(
                onPressed: () => Navigator.of(dialogContext).pop(true),
                child: const Text('Save'),
              ),
            ],
          );
        },
      );
    },
  );

  if (shouldSave != true) {
    return null;
  }

  return nextStatus;
}
