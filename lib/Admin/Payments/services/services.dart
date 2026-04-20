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
    required this.bookingCode,
    required this.customer,
    required this.totalBill,
    required this.totalPaid,
    required this.pendingAmount,
    required this.status,
    required this.lastPhase,
    required this.lastDate,
    required this.lastMode,
    required this.lastNote,
    required this.createdAt,
  });

  final String id;
  final String bookingId;
  final String bookingCode;
  final String customer;
  final double totalBill;
  final double totalPaid;
  final double pendingAmount;
  final String status;
  final String lastPhase;
  final String lastDate;
  final String lastMode;
  final String lastNote;
  final String createdAt;
}

class PaymentPhase {
  const PaymentPhase({
    required this.id,
    required this.phase,
    required this.amount,
    required this.date,
    required this.mode,
    required this.note,
    required this.createdAt,
  });

  final String id;
  final String phase;
  final double amount;
  final String date;
  final String mode;
  final String note;
  final String createdAt;
}

class PaymentSummary {
  const PaymentSummary({
    required this.roomTotal,
    required this.mealTotal,
    required this.amenityTotal,
    required this.totalBill,
    required this.paidAmount,
    required this.pendingAmount,
    required this.paymentCount,
    required this.nextSuggestedPhase,
    required this.bookingCode,
    required this.customerName,
  });

  final double roomTotal;
  final double mealTotal;
  final double amenityTotal;
  final double totalBill;
  final double paidAmount;
  final double pendingAmount;
  final int paymentCount;
  final String nextSuggestedPhase;
  final String bookingCode;
  final String customerName;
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
    try {
      final dynamic response = await ApiService.get('/api/bookings/options');
      final Map<String, dynamic> body = _asMap(response);
      final List<dynamic> data = (body['data'] as List<dynamic>?) ?? <dynamic>[];
      final List<BookingLite> options = data
          .whereType<Map<String, dynamic>>()
          .map(
            (Map<String, dynamic> row) => BookingLite(
              id: _toStringValue(row['id']),
              customerName: _toStringValue(row['customer_name'], fallback: 'Customer'),
            ),
          )
          .toList();

      if (options.isNotEmpty) {
        return options;
      }
    } catch (_) {
      // Fall through to legacy endpoint when /options is unavailable.
    }

    final dynamic fallbackResponse = await ApiService.get('/api/bookings');
    final Map<String, dynamic> fallbackBody = _asMap(fallbackResponse);
    final List<dynamic> fallbackData =
        (fallbackBody['data'] as List<dynamic>?) ?? <dynamic>[];

    return fallbackData
        .whereType<Map<String, dynamic>>()
        .map(
          (Map<String, dynamic> row) => BookingLite(
            id: _toStringValue(row['id']),
            customerName:
                _toStringValue(row['customer_name'], fallback: 'Customer'),
          ),
        )
        .toList();
  }

  Future<List<PaymentItem>> fetchPaymentsByBookings(List<BookingLite> bookings) async {
    final Map<String, String> bookingCustomerMap = <String, String>{
      for (final BookingLite booking in bookings) booking.id: booking.customerName,
    };

    try {
      final dynamic response = await ApiService.get('/api/payments');
      final Map<String, dynamic> body = _asMap(response);
      final List<dynamic> data = (body['data'] as List<dynamic>?) ?? <dynamic>[];
      final List<PaymentItem> merged = data
          .whereType<Map<String, dynamic>>()
          .map(
            (Map<String, dynamic> row) => _mapPaymentRow(
              row,
              bookingCustomerMap,
            ),
          )
          .toList()
        ..sort(_paymentSorter);

      return merged;
    } catch (_) {
      return _fetchPaymentsByBookingFallback(bookings, bookingCustomerMap);
    }
  }

  Future<List<PaymentItem>> fetchPayments() async {
    final List<BookingLite> bookings = await fetchBookings();
    return fetchPaymentsByBookings(bookings);
  }

  PaymentItem _mapPaymentRow(
    Map<String, dynamic> row,
    Map<String, String> bookingCustomerMap,
  ) {
    final String bookingId = _toStringValue(row['booking_id']);
    final double totalBill = _toDouble(row['total_bill'] ?? row['booking_total_amount']);
    final double totalPaid = _toDouble(row['total_paid'] ?? row['amount']);
    final double pendingRaw = row.containsKey('pending_amount')
        ? _toDouble(row['pending_amount'])
        : (totalBill > 0 ? (totalBill - totalPaid) : 0);
    final double pendingAmount = pendingRaw < 0 ? 0 : pendingRaw;
    final String status = _toStringValue(
      row['status'],
      fallback: pendingAmount <= 0 ? 'completed' : 'pending',
    );

    return PaymentItem(
      id: _toStringValue(row['id'], fallback: bookingId),
      bookingId: bookingId,
      bookingCode: _toStringValue(
        row['booking_code'],
        fallback: bookingId.isEmpty
            ? ''
            : 'BK-${bookingId.length > 8 ? bookingId.substring(0, 8) : bookingId}',
      ),
      customer: _toStringValue(
        row['customer_name'],
        fallback: bookingCustomerMap[bookingId] ?? 'Customer',
      ),
      totalBill: totalBill,
      totalPaid: totalPaid,
      pendingAmount: pendingAmount,
      status: status,
      lastPhase: _toStringValue(
        row['payment_phase'],
        fallback: _toStringValue(row['phase'], fallback: '-'),
      ),
      lastDate: _toStringValue(
        row['payment_date'],
        fallback: _toStringValue(row['date']),
      ),
      lastMode: _toStringValue(
        row['payment_mode'],
        fallback: _toStringValue(row['mode'], fallback: 'Online'),
      ),
      lastNote: _toStringValue(row['note']),
      createdAt: _toStringValue(row['created_at']),
    );
  }

  Future<List<PaymentItem>> _fetchPaymentsByBookingFallback(
    List<BookingLite> bookings,
    Map<String, String> bookingCustomerMap,
  ) async {
    final List<PaymentItem> merged = <PaymentItem>[];

    for (final BookingLite booking in bookings) {
      List<dynamic> rows = <dynamic>[];

      try {
        final dynamic response =
            await ApiService.get('/api/payments/booking/${booking.id}');
        final Map<String, dynamic> body = _asMap(response);
        rows = (body['data'] as List<dynamic>?) ?? <dynamic>[];
      } catch (_) {
        rows = <dynamic>[];
      }

      if (rows.isEmpty) {
        continue;
      }

      PaymentSummary? summary;
      try {
        summary = await fetchPaymentSummary(booking.id);
      } catch (_) {
        summary = null;
      }

      final List<Map<String, dynamic>> phases =
          rows.whereType<Map<String, dynamic>>().toList();
      final Map<String, dynamic>? latestPhase =
          phases.isNotEmpty ? phases.first : null;
      final double phaseTotal = phases.fold<double>(
        0,
        (double sum, Map<String, dynamic> phase) =>
            sum + _toDouble(phase['amount']),
      );

      final double totalBill =
          summary?.totalBill ?? _toDouble(latestPhase?['total_bill']);
      final double totalPaid = summary?.paidAmount ?? phaseTotal;
      final double pendingRaw = summary?.pendingAmount ??
          (totalBill > 0 ? (totalBill - totalPaid) : 0);
      final double pending = pendingRaw < 0 ? 0 : pendingRaw;

      merged.add(
        PaymentItem(
          id: _toStringValue(latestPhase?['payment_id'], fallback: booking.id),
          bookingId: booking.id,
          bookingCode: summary?.bookingCode ??
              'BK-${booking.id.length > 8 ? booking.id.substring(0, 8) : booking.id}',
          customer: summary?.customerName ?? booking.customerName,
          totalBill: totalBill,
          totalPaid: totalPaid,
          pendingAmount: pending,
          status: pending <= 0 ? 'completed' : 'pending',
          lastPhase: _toStringValue(
            latestPhase?['phase'],
            fallback: _toStringValue(
              latestPhase?['payment_phase'],
              fallback: '-',
            ),
          ),
          lastDate: _toStringValue(
            latestPhase?['payment_date'],
            fallback: _toStringValue(latestPhase?['date']),
          ),
          lastMode: _toStringValue(
            latestPhase?['payment_mode'],
            fallback:
                _toStringValue(latestPhase?['mode'], fallback: 'Online'),
          ),
          lastNote: _toStringValue(latestPhase?['note']),
          createdAt: _toStringValue(latestPhase?['created_at']),
        ),
      );
    }

    merged.sort(_paymentSorter);
    return merged;
  }

  int _paymentSorter(PaymentItem a, PaymentItem b) {
    final int byDate = b.lastDate.compareTo(a.lastDate);
    if (byDate != 0) {
      return byDate;
    }
    return b.id.compareTo(a.id);
  }

  Future<List<PaymentPhase>> fetchPaymentPhases(String bookingId) async {
    final dynamic response = await ApiService.get('/api/payments/booking/$bookingId');
    final Map<String, dynamic> body = _asMap(response);
    final List<dynamic> data = (body['data'] as List<dynamic>?) ?? <dynamic>[];

    return data.whereType<Map<String, dynamic>>().map((Map<String, dynamic> row) {
      return PaymentPhase(
        id: _toStringValue(row['id']),
        phase: _toStringValue(row['phase'], fallback: _toStringValue(row['payment_phase'], fallback: 'Advance')),
        amount: _toDouble(row['amount']),
        date: _toStringValue(row['payment_date'], fallback: _toStringValue(row['date'])),
        mode: _toStringValue(row['payment_mode'], fallback: _toStringValue(row['mode'], fallback: 'Online')),
        note: _toStringValue(row['note']),
        createdAt: _toStringValue(row['created_at']),
      );
    }).toList();
  }

  Future<PaymentSummary?> fetchPaymentSummary(String bookingId) async {
    final dynamic response = await ApiService.get('/api/payments/booking/$bookingId/summary');
    final Map<String, dynamic> body = _asMap(response);
    final Map<String, dynamic>? data = body['data'] as Map<String, dynamic>?;
    if (data == null) {
      return null;
    }

    return PaymentSummary(
      roomTotal: _toDouble(data['roomTotal']),
      mealTotal: _toDouble(data['mealTotal']),
      amenityTotal: _toDouble(data['amenityTotal']),
      totalBill: _toDouble(data['totalBill']),
      paidAmount: _toDouble(data['paidAmount']),
      pendingAmount: _toDouble(data['pendingAmount']),
      paymentCount: _asInt(data['paymentCount']),
      nextSuggestedPhase: _toStringValue(data['nextSuggestedPhase'], fallback: 'Advance'),
      bookingCode: _toStringValue(data['booking_code'], fallback: 'BK-${bookingId.length > 8 ? bookingId.substring(0, 8) : bookingId}'),
      customerName: _toStringValue(data['customer_name'], fallback: 'Customer'),
    );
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

  int _asInt(dynamic value, {int fallback = 0}) {
    if (value is int) {
      return value;
    }

    if (value is num) {
      return value.toInt();
    }

    return int.tryParse(value?.toString() ?? '') ?? fallback;
  }

  double _toDouble(dynamic value) {
    if (value is num) {
      return value.toDouble();
    }

    return double.tryParse(value?.toString() ?? '') ?? 0;
  }
}
