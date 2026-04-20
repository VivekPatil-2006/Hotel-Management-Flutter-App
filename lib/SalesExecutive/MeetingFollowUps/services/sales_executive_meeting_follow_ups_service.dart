import '../../../api_service.dart';

int _asInt(dynamic value) {
  if (value is int) {
    return value;
  }
  if (value is double) {
    return value.round();
  }
  return int.tryParse('$value') ?? 0;
}

double _asDouble(dynamic value) {
  if (value is num) {
    return value.toDouble();
  }
  return double.tryParse('$value') ?? 0;
}

class MeetingFollowUpAgent {
  const MeetingFollowUpAgent({
    required this.id,
    required this.name,
    this.profileImage = '',
  });

  final String id;
  final String name;
  final String profileImage;
}

class MeetingFollowUpItem {
  const MeetingFollowUpItem({
    required this.id,
    required this.visitDate,
    required this.city,
    required this.agentId,
    required this.hotelId,
    required this.contactPerson,
    required this.status,
    required this.nextFollowUpDate,
    required this.remarks,
    required this.minutesOfMeeting,
    required this.agendaOfMeeting,
    required this.keyDiscussionPoints,
  });

  final String id;
  final String visitDate;
  final String city;
  final String agentId;
  final String hotelId;
  final String contactPerson;
  final String status;
  final String nextFollowUpDate;
  final String remarks;
  final String minutesOfMeeting;
  final String agendaOfMeeting;
  final String keyDiscussionPoints;

  MeetingFollowUpItem copyWith({
    String? nextFollowUpDate,
    String? remarks,
    String? minutesOfMeeting,
    String? agendaOfMeeting,
    String? keyDiscussionPoints,
  }) {
    return MeetingFollowUpItem(
      id: id,
      visitDate: visitDate,
      city: city,
      agentId: agentId,
      hotelId: hotelId,
      contactPerson: contactPerson,
      status: status,
      nextFollowUpDate: nextFollowUpDate ?? this.nextFollowUpDate,
      remarks: remarks ?? this.remarks,
      minutesOfMeeting: minutesOfMeeting ?? this.minutesOfMeeting,
      agendaOfMeeting: agendaOfMeeting ?? this.agendaOfMeeting,
      keyDiscussionPoints: keyDiscussionPoints ?? this.keyDiscussionPoints,
    );
  }

  factory MeetingFollowUpItem.fromJson(Map<String, dynamic> json) {
    return MeetingFollowUpItem(
      id: '${json['id'] ?? ''}',
      visitDate: (json['visit_date'] as String?) ?? '',
      city: (json['city'] as String?) ?? '',
      agentId: '${json['agent_id'] ?? ''}',
      hotelId: '${json['hotel_id'] ?? ''}',
      contactPerson: (json['contact_person'] as String?) ?? '',
      status: ((json['status'] as String?) ?? 'pending').toLowerCase(),
      nextFollowUpDate: (json['next_followup_date'] as String?) ?? '',
      remarks: (json['remarks'] as String?) ?? '',
      minutesOfMeeting: (json['minutes_of_meeting'] as String?) ?? '',
      agendaOfMeeting: (json['agenda_of_meeting'] as String?) ?? '',
      keyDiscussionPoints: (json['key_discussion_points'] as String?) ?? '',
    );
  }
}

class MeetingFollowUpHotel {
  const MeetingFollowUpHotel({
    required this.id,
    required this.name,
    this.city = '',
    this.profileImage = '',
  });

  final String id;
  final String name;
  final String city;
  final String profileImage;

  factory MeetingFollowUpHotel.fromJson(Map<String, dynamic> json) {
    return MeetingFollowUpHotel(
      id: '${json['id'] ?? ''}',
      name: (json['name'] as String?) ??
          (json['hotel_name'] as String?) ??
          'Hotel ${json['id'] ?? ''}',
      city: (json['city'] as String?) ?? '',
      profileImage: (json['profile_image'] as String?) ?? '',
    );
  }
}

class AgentProfitInsight {
  const AgentProfitInsight({
    required this.agentId,
    required this.agentName,
    required this.totalProfit,
    this.region = '',
    this.city = '',
  });

  final String agentId;
  final String agentName;
  final double totalProfit;
  final String region;
  final String city;

  factory AgentProfitInsight.fromJson(Map<String, dynamic> json) {
    return AgentProfitInsight(
      agentId: '${json['agent_id'] ?? ''}',
      agentName: (json['agent_name'] as String?) ?? 'Agent ${json['agent_id'] ?? ''}',
      totalProfit: (json['total_profit'] is num)
          ? (json['total_profit'] as num).toDouble()
          : double.tryParse('${json['total_profit'] ?? 0}') ?? 0,
      region: (json['region'] as String?) ?? '',
      city: (json['city'] as String?) ?? '',
    );
  }
}

class AgentBusinessBreakdown {
  const AgentBusinessBreakdown({
    required this.agentName,
    required this.region,
    required this.city,
    required this.totalBookings,
    required this.totalProfit,
  });

  final String agentName;
  final String region;
  final String city;
  final int totalBookings;
  final double totalProfit;

  factory AgentBusinessBreakdown.fromJson(Map<String, dynamic> json) {
    return AgentBusinessBreakdown(
      agentName: (json['agent_name'] as String?) ?? 'Unknown Agent',
      region: (json['region'] as String?) ?? '',
      city: (json['city'] as String?) ?? '',
      totalBookings: _asInt(json['total_bookings']),
      totalProfit: _asDouble(json['total_profit']),
    );
  }
}

class HotelBusinessBreakdown {
  const HotelBusinessBreakdown({
    required this.hotelName,
    required this.region,
    required this.city,
    required this.totalBookings,
    required this.totalProfit,
  });

  final String hotelName;
  final String region;
  final String city;
  final int totalBookings;
  final double totalProfit;

  factory HotelBusinessBreakdown.fromJson(Map<String, dynamic> json) {
    return HotelBusinessBreakdown(
      hotelName: (json['hotel_name'] as String?) ?? 'Unknown Hotel',
      region: (json['region'] as String?) ?? '',
      city: (json['city'] as String?) ?? '',
      totalBookings: _asInt(json['total_bookings']),
      totalProfit: _asDouble(json['total_profit']),
    );
  }
}

class TopHotelStat {
  const TopHotelStat({
    required this.hotelName,
    required this.totalBookings,
    required this.totalProfit,
  });

  final String hotelName;
  final int totalBookings;
  final double totalProfit;

  factory TopHotelStat.fromJson(Map<String, dynamic> json) {
    return TopHotelStat(
      hotelName: (json['hotel_name'] as String?) ?? 'Hotel ${json['id'] ?? ''}',
      totalBookings: _asInt(json['total_bookings'] ?? json['bookings']),
      totalProfit: _asDouble(json['total_profit']),
    );
  }
}

class TopCityStat {
  const TopCityStat({
    required this.city,
    required this.totalBookings,
    required this.totalProfit,
  });

  final String city;
  final int totalBookings;
  final double totalProfit;

  factory TopCityStat.fromJson(Map<String, dynamic> json) {
    return TopCityStat(
      city: (json['city'] as String?) ?? 'Unknown City',
      totalBookings: _asInt(json['total_bookings'] ?? json['bookings']),
      totalProfit: _asDouble(json['total_profit']),
    );
  }
}

class BookingTrendStat {
  const BookingTrendStat({
    required this.label,
    required this.totalBookings,
    required this.totalProfit,
  });

  final String label;
  final int totalBookings;
  final double totalProfit;

  factory BookingTrendStat.fromJson(Map<String, dynamic> json) {
    return BookingTrendStat(
      label: (json['month'] as String?) ?? (json['label'] as String?) ?? 'Unknown',
      totalBookings: _asInt(json['total_bookings'] ?? json['bookings']),
      totalProfit: _asDouble(json['total_profit']),
    );
  }
}

class CanceledBookingInsight {
  const CanceledBookingInsight({
    required this.bookingId,
    required this.hotelName,
    required this.agentName,
    required this.reason,
  });

  final String bookingId;
  final String hotelName;
  final String agentName;
  final String reason;

  factory CanceledBookingInsight.fromJson(Map<String, dynamic> json) {
    return CanceledBookingInsight(
      bookingId: '${json['booking_id'] ?? json['id'] ?? ''}',
      hotelName: (json['hotel_name'] as String?) ?? 'NA',
      agentName: (json['agent_name'] as String?) ?? 'NA',
      reason: (json['reason'] as String?) ?? 'No reason shared',
    );
  }
}

class DailyBookingStat {
  const DailyBookingStat({
    required this.date,
    required this.newBookings,
  });

  final String date;
  final int newBookings;

  factory DailyBookingStat.fromJson(Map<String, dynamic> json) {
    return DailyBookingStat(
      date: (json['date'] as String?) ?? (json['day'] as String?) ?? 'NA',
      newBookings: _asInt(json['new_bookings'] ?? json['bookings']),
    );
  }
}

class MonthlyAnalyticsStat {
  const MonthlyAnalyticsStat({
    required this.month,
    required this.totalBookings,
    required this.totalProfit,
  });

  final String month;
  final int totalBookings;
  final double totalProfit;

  factory MonthlyAnalyticsStat.fromJson(Map<String, dynamic> json) {
    return MonthlyAnalyticsStat(
      month: (json['month'] as String?) ?? (json['label'] as String?) ?? 'NA',
      totalBookings: _asInt(json['total_bookings'] ?? json['bookings']),
      totalProfit: _asDouble(json['total_profit']),
    );
  }
}

class SalesExecutiveMeetingFollowUpsService {
  const SalesExecutiveMeetingFollowUpsService();

  /* =======================================================
     LOOKUPS
     ======================================================= */
  Future<List<MeetingFollowUpAgent>> getAgents() async {
    final dynamic response = await ApiService.get('/api/agents');
    final Map<String, dynamic> body = _asMap(response);
    final List<dynamic> data = (body['data'] as List<dynamic>?) ?? <dynamic>[];

    return data.whereType<Map<String, dynamic>>().map((Map<String, dynamic> row) {
      return MeetingFollowUpAgent(
        id: '${row['id'] ?? ''}',
        name: (row['agency'] as String?) ??
            (row['agency_name'] as String?) ??
            (row['agent_name'] as String?) ??
            'Agent ${row['id'] ?? ''}',
        profileImage: (row['profile_image'] as String?) ?? '',
      );
    }).toList();
  }

  Future<List<MeetingFollowUpHotel>> getHotels() async {
    final dynamic response = await ApiService.get('/api/hotels');
    final Map<String, dynamic> body = _asMap(response);
    final List<dynamic> data = (body['data'] as List<dynamic>?) ?? <dynamic>[];

    return data
        .whereType<Map<String, dynamic>>()
        .map(MeetingFollowUpHotel.fromJson)
        .toList();
  }

  /* =======================================================
     FOLLOW UPS
     ======================================================= */
  Future<List<MeetingFollowUpItem>> getMeetings() async {
    final dynamic response = await ApiService.get('/api/sales-executives/meetings');
    final Map<String, dynamic> body = _asMap(response);
    final List<dynamic> data = (body['data'] as List<dynamic>?) ?? <dynamic>[];

    return data
        .whereType<Map<String, dynamic>>()
        .map(MeetingFollowUpItem.fromJson)
        .toList();
  }

  Future<void> updateFollowUp({
    required String meetingId,
    required String nextFollowUpDate,
    required String remarks,
  }) async {
    await _updateMeeting(
      meetingId,
      <String, dynamic>{
        'next_followup_date':
            nextFollowUpDate.trim().isEmpty ? null : nextFollowUpDate.trim(),
        'remarks': remarks,
      },
    );
  }

  Future<void> updateMinutesOfMeeting({
    required String meetingId,
    required String minutesOfMeeting,
  }) async {
    await _updateMeeting(
      meetingId,
      <String, dynamic>{'minutes_of_meeting': minutesOfMeeting},
    );
  }

  Future<void> updateReportFields({
    required String meetingId,
    required String agenda,
    required String actionPoints,
    required String minutesOfMeeting,
  }) async {
    await _updateMeeting(
      meetingId,
      <String, dynamic>{
        'agenda_of_meeting': agenda,
        'key_discussion_points': actionPoints,
        'minutes_of_meeting': minutesOfMeeting,
      },
    );
  }

  Future<List<AgentProfitInsight>> getAgentProfitAnalytics({
    String region = '',
    String city = '',
  }) async {
    final List<String> params = <String>[];
    if (region.trim().isNotEmpty) {
      params.add('region=${Uri.encodeComponent(region.trim())}');
    }
    if (city.trim().isNotEmpty) {
      params.add('city=${Uri.encodeComponent(city.trim())}');
    }
    final String query = params.isEmpty ? '' : '?${params.join('&')}';
    final dynamic response =
        await ApiService.get('/api/business-analytics/agents-profits$query');
    final Map<String, dynamic> body = _asMap(response);
    final List<dynamic> data = (body['data'] as List<dynamic>?) ?? <dynamic>[];

    return data
        .whereType<Map<String, dynamic>>()
        .map(AgentProfitInsight.fromJson)
        .toList();
  }

  Future<List<AgentBusinessBreakdown>> getAgentWiseBusiness() async {
    final dynamic response = await ApiService.get('/api/business-analytics/agent-wise-business');
    final Map<String, dynamic> body = _asMap(response);
    final List<dynamic> data = (body['data'] as List<dynamic>?) ?? <dynamic>[];

    return data
        .whereType<Map<String, dynamic>>()
        .map(AgentBusinessBreakdown.fromJson)
        .toList();
  }

  Future<List<BookingTrendStat>> getBookingTrends() async {
    final dynamic response = await ApiService.get('/api/business-analytics/booking-trends');
    final Map<String, dynamic> body = _asMap(response);
    final List<dynamic> data = (body['data'] as List<dynamic>?) ?? <dynamic>[];

    return data
        .whereType<Map<String, dynamic>>()
        .map(BookingTrendStat.fromJson)
        .toList();
  }

  Future<List<CanceledBookingInsight>> getCanceledBookings() async {
    final dynamic response = await ApiService.get('/api/business-analytics/canceled-bookings');
    final Map<String, dynamic> body = _asMap(response);
    final List<dynamic> data = (body['data'] as List<dynamic>?) ?? <dynamic>[];

    return data
        .whereType<Map<String, dynamic>>()
        .map(CanceledBookingInsight.fromJson)
        .toList();
  }

  Future<List<DailyBookingStat>> getDailyBookingStats() async {
    final dynamic response = await ApiService.get('/api/business-analytics/per-day-new-bookings');
    final Map<String, dynamic> body = _asMap(response);
    final List<dynamic> data = (body['data'] as List<dynamic>?) ?? <dynamic>[];

    return data
        .whereType<Map<String, dynamic>>()
        .map(DailyBookingStat.fromJson)
        .toList();
  }

  Future<List<MonthlyAnalyticsStat>> getMonthlyAnalytics() async {
    final dynamic response = await ApiService.get('/api/business-analytics/monthly-analytics');
    final Map<String, dynamic> body = _asMap(response);
    final List<dynamic> data = (body['data'] as List<dynamic>?) ?? <dynamic>[];

    return data
        .whereType<Map<String, dynamic>>()
        .map(MonthlyAnalyticsStat.fromJson)
        .toList();
  }

  Future<List<TopHotelStat>> getTopHotels() async {
    final dynamic response = await ApiService.get('/api/business-analytics/top-hotels');
    final Map<String, dynamic> body = _asMap(response);
    final List<dynamic> data = (body['data'] as List<dynamic>?) ?? <dynamic>[];

    return data
        .whereType<Map<String, dynamic>>()
        .map(TopHotelStat.fromJson)
        .toList();
  }

  Future<List<HotelBusinessBreakdown>> getHotelWiseBusiness() async {
    final dynamic response = await ApiService.get('/api/business-analytics/hotel-wise-business');
    final Map<String, dynamic> body = _asMap(response);
    final List<dynamic> data = (body['data'] as List<dynamic>?) ?? <dynamic>[];

    return data
        .whereType<Map<String, dynamic>>()
        .map(HotelBusinessBreakdown.fromJson)
        .toList();
  }

  Future<List<String>> getHotelsWithoutBusiness() async {
    final dynamic response = await ApiService.get('/api/business-analytics/hotels-no-business');
    final Map<String, dynamic> body = _asMap(response);
    final List<dynamic> data = (body['data'] as List<dynamic>?) ?? <dynamic>[];

    return data
        .map((dynamic row) => (row is String) ? row : (row is Map<String, dynamic> ? (row['hotel_name'] as String?) ?? '' : '$row'))
        .where((String name) => name.trim().isNotEmpty)
        .toList();
  }

  Future<List<TopCityStat>> getTopCities() async {
    final dynamic response = await ApiService.get('/api/business-analytics/top-cities');
    final Map<String, dynamic> body = _asMap(response);
    final List<dynamic> data = (body['data'] as List<dynamic>?) ?? <dynamic>[];

    return data
        .whereType<Map<String, dynamic>>()
        .map(TopCityStat.fromJson)
        .toList();
  }

  Future<void> _updateMeeting(String meetingId, Map<String, dynamic> payload) async {
    await ApiService.put('/api/sales-executives/meetings/$meetingId', payload);
  }

  Map<String, dynamic> _asMap(dynamic source) {
    if (source is Map<String, dynamic>) {
      return source;
    }

    return <String, dynamic>{};
  }
}