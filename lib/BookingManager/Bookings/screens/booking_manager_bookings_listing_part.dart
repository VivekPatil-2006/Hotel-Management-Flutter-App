import 'package:flutter/material.dart';

import '../services/booking_manager_bookings_service.dart';

class BookingManagerBookingsListingPart extends StatelessWidget {
  const BookingManagerBookingsListingPart({
    super.key,
    required this.bookings,
    required this.saving,
    required this.onSearchChanged,
    required this.onCreateBooking,
    required this.onViewBooking,
    required this.onEditBooking,
    required this.onCancelBooking,
    required this.onDeleteBooking,
    required this.inrFormatter,
  });

  final List<BookingManagerBooking> bookings;
  final bool saving;
  final ValueChanged<String> onSearchChanged;
  final VoidCallback onCreateBooking;
  final ValueChanged<BookingManagerBooking> onViewBooking;
  final ValueChanged<BookingManagerBooking> onEditBooking;
  final ValueChanged<BookingManagerBooking> onCancelBooking;
  final ValueChanged<BookingManagerBooking> onDeleteBooking;
  final String Function(int value) inrFormatter;

  Color _statusColor(String status) {
    switch (status.toLowerCase()) {
      case 'confirmed':
        return Colors.green.shade700;
      case 'cancelled':
        return Colors.red.shade700;
      case 'completed':
        return Colors.blueGrey.shade700;
      default:
        return Colors.orange.shade700;
    }
  }

  String _toTitle(String value) {
    if (value.isEmpty) return value;
    return '${value[0].toUpperCase()}${value.substring(1).toLowerCase()}';
  }

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(12),
      children: <Widget>[
        Row(
          children: <Widget>[
            Expanded(
              child: TextField(
                onChanged: onSearchChanged,
                decoration: InputDecoration(
                  hintText: 'Search bookings...',
                  prefixIcon: const Icon(Icons.search),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 8),
            ElevatedButton.icon(
              onPressed: saving ? null : onCreateBooking,
              icon: const Icon(Icons.add),
              label: const Text('Create Booking'),
            ),
          ],
        ),
        const SizedBox(height: 10),
        if (saving)
          const Padding(
            padding: EdgeInsets.only(bottom: 10),
            child: LinearProgressIndicator(),
          ),
        Text(
          'Total Bookings: ${bookings.length}',
          style: const TextStyle(
            fontSize: 13,
            color: Colors.grey,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 8),
        if (bookings.isEmpty)
          const Card(
            child: Padding(
              padding: EdgeInsets.all(16),
              child: Text('No bookings found'),
            ),
          )
        else
          ...bookings.map((BookingManagerBooking booking) {
            final Color statusColor = _statusColor(booking.status);
            return Card(
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Row(
                      children: <Widget>[
                        Expanded(
                          child: Text(
                            booking.code,
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                        InkWell(
                          onTap: saving ? null : () => onEditBooking(booking),
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: statusColor.withOpacity(0.12),
                              borderRadius: BorderRadius.circular(14),
                            ),
                            child: Text(
                              _toTitle(booking.status),
                              style: TextStyle(
                                color: statusColor,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      '${booking.customer} • ${booking.hotel}',
                      style: TextStyle(color: Colors.grey.shade700),
                    ),
                    Text(
                      '${booking.checkIn} to ${booking.checkOut}',
                      style: TextStyle(color: Colors.grey.shade700),
                    ),
                    Text(
                      'Agent: ${booking.agent} | Adults: ${booking.adults} | Kids: ${booking.kids}',
                      style: TextStyle(color: Colors.grey.shade700, fontSize: 12),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Total: ${inrFormatter(booking.grandTotal)}',
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: <Widget>[
                        OutlinedButton.icon(
                          onPressed: () => onViewBooking(booking),
                          icon: const Icon(Icons.visibility_outlined, size: 16),
                          label: const Text('View'),
                        ),
                        OutlinedButton.icon(
                          onPressed: saving ? null : () => onEditBooking(booking),
                          icon: const Icon(Icons.edit_note_outlined, size: 16),
                          label: const Text('Edit'),
                        ),
                        if (booking.status.toLowerCase() != 'cancelled')
                          OutlinedButton.icon(
                            onPressed: saving ? null : () => onCancelBooking(booking),
                            icon: const Icon(Icons.block_outlined, size: 16),
                            label: const Text('Cancel'),
                          ),
                        OutlinedButton.icon(
                          onPressed: saving ? null : () => onDeleteBooking(booking),
                          style: OutlinedButton.styleFrom(
                              foregroundColor: Colors.red),
                          icon: const Icon(Icons.delete_outline, size: 16),
                          label: const Text('Delete'),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            );
          }),
      ],
    );
  }
}
