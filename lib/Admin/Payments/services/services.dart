import 'package:hotel_management_system/api_service.dart';

class BookingLite {
  const BookingLite({
    required this.id,
    required this.customerName,
  });

  final String id;
  final String customerName;
}

class PaymentItem {
  const PaymentItem({
    required this.id,
    required this.bookingId,
    required this.customer,
    required this.phase,
    required this.amount,
    required this.date,
    required this.mode,
    required this.note,
  });

  final String id;
  final String bookingId;
  final String customer;
  final String phase;
  final double amount;
  final String date;
  final String mode;
  final String note;
}

class PaymentPayload {
  const PaymentPayload({
    required this.bookingId,
    required this.phase,
    required this.amount,
    required this.date,
    required this.mode,
    required this.note,
  });

  final String bookingId;
  final String phase;
  final double amount;
  final String date;
  final String mode;
  final String note;

  Map<String, dynamic> toApiBody() {
    return <String, dynamic>{
      'booking_id': bookingId,
      'phase': phase,
      'amount': amount,
      'payment_date': date,
      'mode': mode,
      'note': note,
    };
  }
}

class PaymentsService {
  const PaymentsService();

  Future<List<BookingLite>> fetchBookings() async {
    final dynamic response = await ApiService.get('/api/bookings');
    final Map<String, dynamic> body = _asMap(response);
    final List<dynamic> data = (body['data'] as List<dynamic>?) ?? <dynamic>[];

    return data.whereType<Map<String, dynamic>>().map((Map<String, dynamic> row) {
      return BookingLite(
        id: _toStringValue(row['id']),
        customerName: _toStringValue(row['customer_name'], fallback: 'Customer'),
      );
    }).toList();
  }

  Future<List<PaymentItem>> fetchPaymentsByBookings(List<BookingLite> bookings) async {
    final Map<String, String> bookingCustomerMap = <String, String>{
      for (final BookingLite booking in bookings) booking.id: booking.customerName,
    };

    final List<PaymentItem> merged = <PaymentItem>[];

    for (final BookingLite booking in bookings) {
      List<dynamic> rows = <dynamic>[];

      try {
        final dynamic response =
            await ApiService.get('/api/payments/booking/${booking.id}');
        final Map<String, dynamic> body = _asMap(response);
        rows = (body['data'] as List<dynamic>?) ?? <dynamic>[];
      } catch (_) {
        // Keep loading other bookings even if one payment request fails.
        rows = <dynamic>[];
      }

      for (final dynamic row in rows) {
        if (row is! Map<String, dynamic>) {
          continue;
        }

        final String bookingId = _toStringValue(row['booking_id']);
        merged.add(
          PaymentItem(
            id: _toStringValue(row['id']),
            bookingId: bookingId,
            customer: bookingCustomerMap[bookingId] ?? 'Customer',
            phase: _toStringValue(
              row['phase'],
              fallback: _toStringValue(row['payment_phase'], fallback: 'Advance'),
            ),
            amount: _toDouble(row['amount']),
            date: _toStringValue(
              row['payment_date'],
              fallback: _toStringValue(row['date']),
            ),
            mode: _toStringValue(
              row['mode'],
              fallback: _toStringValue(row['payment_mode'], fallback: 'Online'),
            ),
            note: _toStringValue(row['note']),
          ),
        );
      }
    }

    merged.sort((PaymentItem a, PaymentItem b) {
      final int byDate = b.date.compareTo(a.date);
      if (byDate != 0) {
        return byDate;
      }
      return b.id.compareTo(a.id);
    });

    return merged;
  }

  Future<List<PaymentItem>> fetchPayments() async {
    final List<BookingLite> bookings = await fetchBookings();
    return fetchPaymentsByBookings(bookings);
  }

  Future<void> createPayment(PaymentPayload payload) async {
    await ApiService.post('/api/payments/', payload.toApiBody());
  }

  Map<String, dynamic> _asMap(dynamic source) {
    if (source is Map<String, dynamic>) {
      return source;
    }

    return <String, dynamic>{};
  }

  String _toStringValue(dynamic value, {String fallback = ''}) {
    final String parsed = value?.toString().trim() ?? '';
    return parsed.isEmpty ? fallback : parsed;
  }

  double _toDouble(dynamic value) {
    if (value is num) {
      return value.toDouble();
    }

    return double.tryParse(value?.toString() ?? '') ?? 0;
  }
}
