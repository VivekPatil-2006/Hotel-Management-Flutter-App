import '../../../api_service.dart';

class SalesExecutiveDashboardTotals {
  const SalesExecutiveDashboardTotals({
    required this.totalMeetings,
    required this.completedMeetings,
    required this.pendingMeetings,
    required this.cancelledMeetings,
    required this.thisMonthMeetings,
    required this.highInterestMeetings,
    required this.overdueFollowUps,
    required this.expectedRoomNights,
    required this.completionRate,
  });

  final int totalMeetings;
  final int completedMeetings;
  final int pendingMeetings;
  final int cancelledMeetings;
  final int thisMonthMeetings;
  final int highInterestMeetings;
  final int overdueFollowUps;
  final int expectedRoomNights;
  final int completionRate;

  static const SalesExecutiveDashboardTotals empty = SalesExecutiveDashboardTotals(
    totalMeetings: 0,
    completedMeetings: 0,
    pendingMeetings: 0,
    cancelledMeetings: 0,
    thisMonthMeetings: 0,
    highInterestMeetings: 0,
    overdueFollowUps: 0,
    expectedRoomNights: 0,
    completionRate: 0,
  );

  factory SalesExecutiveDashboardTotals.fromJson(Map<String, dynamic> json) {
    return SalesExecutiveDashboardTotals(
      totalMeetings: _asInt(json['total_meetings']),
      completedMeetings: _asInt(json['completed_meetings']),
      pendingMeetings: _asInt(json['pending_meetings']),
      cancelledMeetings: _asInt(json['cancelled_meetings']),
      thisMonthMeetings: _asInt(json['this_month_meetings']),
      highInterestMeetings: _asInt(json['high_interest_meetings']),
      overdueFollowUps: _asInt(json['overdue_followups']),
      expectedRoomNights: _asInt(json['expected_room_nights']),
      completionRate: _asInt(json['completion_rate']),
    );
  }
}

class SalesExecutiveDashboardMeeting {
  const SalesExecutiveDashboardMeeting({
    required this.id,
    required this.visitDate,
    required this.city,
    required this.contactPerson,
    required this.status,
    required this.nextFollowUpDate,
  });

  final String id;
  final String visitDate;
  final String city;
  final String contactPerson;
  final String status;
  final String nextFollowUpDate;

  factory SalesExecutiveDashboardMeeting.fromJson(Map<String, dynamic> json) {
    return SalesExecutiveDashboardMeeting(
      id: '${json['id'] ?? ''}',
      visitDate: (json['visit_date'] as String?) ?? '',
      city: (json['city'] as String?) ?? '',
      contactPerson: (json['contact_person'] as String?) ?? '',
      status: ((json['status'] as String?) ?? 'pending').toLowerCase(),
      nextFollowUpDate: (json['next_followup_date'] as String?) ?? '',
    );
  }
}

class SalesExecutiveDistributionItem {
  const SalesExecutiveDistributionItem({
    required this.key,
    required this.count,
  });

  final String key;
  final int count;

  factory SalesExecutiveDistributionItem.fromJson(
    Map<String, dynamic> json, {
    required String keyField,
  }) {
    return SalesExecutiveDistributionItem(
      key: (json[keyField] as String? ?? '').toLowerCase(),
      count: _asInt(json['count']),
    );
  }
}

class SalesExecutiveMonthlyTrendItem {
  const SalesExecutiveMonthlyTrendItem({
    required this.label,
    required this.meetings,
    required this.completed,
    required this.pending,
    required this.cancelled,
  });

  final String label;
  final int meetings;
  final int completed;
  final int pending;
  final int cancelled;

  factory SalesExecutiveMonthlyTrendItem.fromJson(Map<String, dynamic> json) {
    return SalesExecutiveMonthlyTrendItem(
      label: (json['label'] as String?) ?? (json['month'] as String?) ?? '',
      meetings: _asInt(json['meetings']),
      completed: _asInt(json['completed']),
      pending: _asInt(json['pending']),
      cancelled: _asInt(json['cancelled']),
    );
  }
}

class SalesExecutiveDashboardData {
  const SalesExecutiveDashboardData({
    required this.totals,
    required this.statusDistribution,
    required this.interestDistribution,
    required this.monthlyTrend,
    required this.upcomingFollowUps,
    required this.recentMeetings,
  });

  final SalesExecutiveDashboardTotals totals;
  final List<SalesExecutiveDistributionItem> statusDistribution;
  final List<SalesExecutiveDistributionItem> interestDistribution;
  final List<SalesExecutiveMonthlyTrendItem> monthlyTrend;
  final List<SalesExecutiveDashboardMeeting> upcomingFollowUps;
  final List<SalesExecutiveDashboardMeeting> recentMeetings;

  static const SalesExecutiveDashboardData empty = SalesExecutiveDashboardData(
    totals: SalesExecutiveDashboardTotals.empty,
    statusDistribution: <SalesExecutiveDistributionItem>[],
    interestDistribution: <SalesExecutiveDistributionItem>[],
    monthlyTrend: <SalesExecutiveMonthlyTrendItem>[],
    upcomingFollowUps: <SalesExecutiveDashboardMeeting>[],
    recentMeetings: <SalesExecutiveDashboardMeeting>[],
  );
}

class SalesExecutiveDashboardService {
  const SalesExecutiveDashboardService();

  /* =======================================================
     DASHBOARD
     ======================================================= */
  Future<SalesExecutiveDashboardData> getDashboard() async {
    final dynamic response = await ApiService.get('/api/sales-executives/dashboard');
    final Map<String, dynamic> body = _asMap(response);
    final Map<String, dynamic> data = _asMap(body['data']);

    final Map<String, dynamic> totalsJson = _asMap(data['totals']);
    final Map<String, dynamic> analyticsJson = _asMap(data['analytics']);
    final List<dynamic> statusRaw =
        (analyticsJson['status_distribution'] as List<dynamic>?) ??
            <dynamic>[];
    final List<dynamic> interestRaw =
        (analyticsJson['interest_distribution'] as List<dynamic>?) ??
            <dynamic>[];
    final List<dynamic> monthlyRaw =
        (analyticsJson['monthly_trend'] as List<dynamic>?) ?? <dynamic>[];
    final List<dynamic> upcomingRaw =
        (data['upcoming_followups'] as List<dynamic>?) ?? <dynamic>[];
    final List<dynamic> recentRaw =
        (data['recent_meetings'] as List<dynamic>?) ?? <dynamic>[];

    return SalesExecutiveDashboardData(
      totals: SalesExecutiveDashboardTotals.fromJson(totalsJson),
      statusDistribution: statusRaw
          .whereType<Map<String, dynamic>>()
          .map(
            (Map<String, dynamic> item) =>
                SalesExecutiveDistributionItem.fromJson(
              item,
              keyField: 'status',
            ),
          )
          .toList(),
      interestDistribution: interestRaw
          .whereType<Map<String, dynamic>>()
          .map(
            (Map<String, dynamic> item) =>
                SalesExecutiveDistributionItem.fromJson(
              item,
              keyField: 'level',
            ),
          )
          .toList(),
      monthlyTrend: monthlyRaw
          .whereType<Map<String, dynamic>>()
          .map(SalesExecutiveMonthlyTrendItem.fromJson)
          .toList(),
      upcomingFollowUps: upcomingRaw
          .whereType<Map<String, dynamic>>()
          .map(SalesExecutiveDashboardMeeting.fromJson)
          .toList(),
      recentMeetings: recentRaw
          .whereType<Map<String, dynamic>>()
          .map(SalesExecutiveDashboardMeeting.fromJson)
          .toList(),
    );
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