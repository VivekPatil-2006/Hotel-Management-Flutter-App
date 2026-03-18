import '../../../api_service.dart';

class BookingManagerPaymentBookingOption {
  const BookingManagerPaymentBookingOption({
    required this.id,
    required this.bookingCode,
    required this.customerName,
  });

  final String id;
  final String bookingCode;
  final String customerName;

  factory BookingManagerPaymentBookingOption.fromJson(Map<String, dynamic> json) {
    final String id = '${json['id'] ?? ''}';
    return BookingManagerPaymentBookingOption(
      id: id,
      bookingCode: (json['booking_code'] as String?) ?? 'BK-$id',
      customerName: (json['customer_name'] as String?) ?? 'Customer',
    );
  }
}

class BookingManagerPayment {
  const BookingManagerPayment({
    required this.id,
    required this.bookingId,
    required this.customer,
    required this.phase,
    required this.amount,
    required this.date,
    required this.mode,
    required this.note,
    required this.createdAt,
  });

  final String id;
  final String bookingId;
  final String customer;
  final String phase;
  final int amount;
  final String date;
  final String mode;
  final String note;
  final String createdAt;

  factory BookingManagerPayment.fromJson(Map<String, dynamic> json) {
    return BookingManagerPayment(
      id: '${json['id'] ?? ''}',
      bookingId: '${json['booking_id'] ?? ''}',
      customer: (json['customer_name'] as String?) ?? 'Customer',
      phase: (json['phase'] as String?) ??
          (json['payment_phase'] as String?) ??
          'Advance',
      amount: _asInt(json['amount']),
      date: (json['payment_date'] as String?) ??
          (json['date'] as String?) ??
          '',
      mode: (json['mode'] as String?) ??
          (json['payment_mode'] as String?) ??
          'Online',
      note: (json['note'] as String?) ?? '',
      createdAt: (json['created_at'] as String?) ?? '',
    );
  }
}

class BookingManagerCreatePaymentPayload {
  const BookingManagerCreatePaymentPayload({
    required this.bookingId,
    required this.phase,
    required this.amount,
    required this.date,
    required this.mode,
    required this.note,
  });

  final String bookingId;
  final String phase;
  final String amount;
  final String date;
  final String mode;
  final String note;

  Map<String, dynamic> toApiBody() {
    return <String, dynamic>{
      'booking_id': bookingId.trim(),
      'phase': phase,
      'amount': _asInt(amount),
      'payment_date': date.trim(),
      'mode': mode,
      'note': note.trim(),
    };
  }
}

class BookingManagerPaymentsService {
  const BookingManagerPaymentsService();

  /* =======================================================
     PAYMENTS
     ======================================================= */
  Future<List<BookingManagerPayment>> getPayments() async {
    final dynamic response = await ApiService.get('/api/payments');
    final Map<String, dynamic> body = _asMap(response);
    final List<dynamic> data = (body['data'] as List<dynamic>?) ?? <dynamic>[];

    return data
        .whereType<Map<String, dynamic>>()
        .map(BookingManagerPayment.fromJson)
        .toList();
  }

  Future<void> createPayment(BookingManagerCreatePaymentPayload payload) async {
    await ApiService.post('/api/payments', payload.toApiBody());
  }

  /* =======================================================
     BOOKING OPTIONS
     ======================================================= */
  Future<List<BookingManagerPaymentBookingOption>> getBookingOptions() async {
    final dynamic response = await ApiService.get('/api/bookings/options');
    final Map<String, dynamic> body = _asMap(response);
    final List<dynamic> data = (body['data'] as List<dynamic>?) ?? <dynamic>[];

    return data
        .whereType<Map<String, dynamic>>()
        .map(BookingManagerPaymentBookingOption.fromJson)
        .toList();
  }

  Map<String, dynamic> _asMap(dynamic source) {
    if (source is Map<String, dynamic>) {
      return source;
    }

    return <String, dynamic>{};
  }
}

int _asInt(dynamic value) {
  if (value is int) {
    return value;
  }

  if (value is num) {
    return value.toInt();
  }

  return int.tryParse('$value') ?? 0;
}
