import '../../../api_service.dart';

class BookingManagerDashboardTotals {
  const BookingManagerDashboardTotals({
    required this.totalBookings,
    required this.pendingConfirmations,
    required this.todayCheckIns,
    required this.todayCheckOuts,
    required this.pendingPayments,
    required this.paymentsCollectedAmount,
  });

  final int totalBookings;
  final int pendingConfirmations;
  final int todayCheckIns;
  final int todayCheckOuts;
  final int pendingPayments;
  final int paymentsCollectedAmount;

  static const BookingManagerDashboardTotals empty =
      BookingManagerDashboardTotals(
    totalBookings: 0,
    pendingConfirmations: 0,
    todayCheckIns: 0,
    todayCheckOuts: 0,
    pendingPayments: 0,
    paymentsCollectedAmount: 0,
  );

  factory BookingManagerDashboardTotals.fromJson(Map<String, dynamic> json) {
    return BookingManagerDashboardTotals(
      totalBookings: _asInt(json['total_bookings']),
      pendingConfirmations: _asInt(json['pending_confirmations']),
      todayCheckIns: _asInt(json['today_checkins']),
      todayCheckOuts: _asInt(json['today_checkouts']),
      pendingPayments: _asInt(json['pending_payments']),
      paymentsCollectedAmount: _asInt(json['payments_collected_amount']),
    );
  }
}

class BookingManagerDashboardStatusItem {
  const BookingManagerDashboardStatusItem({
    required this.status,
    required this.count,
  });

  final String status;
  final int count;

  factory BookingManagerDashboardStatusItem.fromJson(Map<String, dynamic> json) {
    return BookingManagerDashboardStatusItem(
      status: (json['status'] as String? ?? 'Pending').trim(),
      count: _asInt(json['count']),
    );
  }
}

class BookingManagerDashboardRecentBooking {
  const BookingManagerDashboardRecentBooking({
    required this.id,
    required this.bookingCode,
    required this.customerName,
    required this.bookingStatus,
  });

  final String id;
  final String bookingCode;
  final String customerName;
  final String bookingStatus;

  factory BookingManagerDashboardRecentBooking.fromJson(
    Map<String, dynamic> json,
  ) {
    return BookingManagerDashboardRecentBooking(
      id: '${json['id'] ?? ''}',
      bookingCode: (json['booking_code'] as String? ?? '').trim(),
      customerName: (json['customer_name'] as String? ?? '').trim(),
      bookingStatus: (json['booking_status'] as String? ?? 'Pending').trim(),
    );
  }
}

class BookingManagerDashboardOverview {
  const BookingManagerDashboardOverview({
    required this.bookingStatusDistribution,
    required this.recentBookings,
  });

  final List<BookingManagerDashboardStatusItem> bookingStatusDistribution;
  final List<BookingManagerDashboardRecentBooking> recentBookings;

  static const BookingManagerDashboardOverview empty =
      BookingManagerDashboardOverview(
    bookingStatusDistribution: <BookingManagerDashboardStatusItem>[],
    recentBookings: <BookingManagerDashboardRecentBooking>[],
  );
}

class BookingManagerDashboardData {
  const BookingManagerDashboardData({
    required this.totals,
    required this.overview,
  });

  final BookingManagerDashboardTotals totals;
  final BookingManagerDashboardOverview overview;

  static const BookingManagerDashboardData empty = BookingManagerDashboardData(
    totals: BookingManagerDashboardTotals.empty,
    overview: BookingManagerDashboardOverview.empty,
  );
}

class BookingNotification {
  const BookingNotification({
    required this.id,
    required this.title,
    required this.message,
    required this.read,
    required this.createdAt,
  });

  final String id;
  final String title;
  final String message;
  final bool read;
  final DateTime? createdAt;

  factory BookingNotification.fromJson(Map<String, dynamic> json) {
    return BookingNotification(
      id: '${json['id'] ?? ''}',
      title: (json['title'] as String?)?.trim().isNotEmpty == true
          ? (json['title'] as String).trim()
          : 'Notification',
      message: (json['description'] as String?) ?? (json['message'] as String?) ?? '',
      read: (json['read'] as bool?) ?? false,
      createdAt: _parseDate(json['created_at'] ?? json['createdAt']),
    );
  }
}

class BookingManagerDashboardService {
  const BookingManagerDashboardService();

  /* =======================================================
     DASHBOARD
     ======================================================= */
  Future<BookingManagerDashboardData> getDashboard() async {
    final dynamic response = await ApiService.get('/api/bookings/dashboard');
    final Map<String, dynamic> body = _asMap(response);
    final Map<String, dynamic> data = _asMap(body['data']);

    final Map<String, dynamic> totalsJson = _asMap(data['totals']);
    final Map<String, dynamic> overviewJson = _asMap(data['overview']);

    final List<dynamic> statusRaw =
        (overviewJson['booking_status_distribution'] as List<dynamic>?) ??
            <dynamic>[];
    final List<dynamic> recentRaw =
        (overviewJson['recent_bookings'] as List<dynamic>?) ?? <dynamic>[];

    return BookingManagerDashboardData(
      totals: BookingManagerDashboardTotals.fromJson(totalsJson),
      overview: BookingManagerDashboardOverview(
        bookingStatusDistribution: statusRaw
            .whereType<Map<String, dynamic>>()
            .map(BookingManagerDashboardStatusItem.fromJson)
            .toList(),
        recentBookings: recentRaw
            .whereType<Map<String, dynamic>>()
            .map(BookingManagerDashboardRecentBooking.fromJson)
            .toList(),
      ),
    );
  }

  Future<List<BookingNotification>> getNotifications() async {
    final dynamic response = await ApiService.get('/api/notifications');
    final Map<String, dynamic> body = _asMap(response);
    final List<dynamic> data = (body['notifications'] as List<dynamic>?) ??
        (body['data'] as List<dynamic>?) ?? <dynamic>[];

    return data
        .whereType<Map<String, dynamic>>()
        .map(BookingNotification.fromJson)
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

DateTime? _parseDate(dynamic value) {
  if (value is DateTime) {
    return value;
  }
  if (value is String && value.isNotEmpty) {
    return DateTime.tryParse(value);
  }
  return null;
}
