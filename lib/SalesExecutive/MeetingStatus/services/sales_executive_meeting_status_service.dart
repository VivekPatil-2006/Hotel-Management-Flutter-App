import '../../../api_service.dart';

class MeetingStatusAgent {
  const MeetingStatusAgent({
    required this.id,
    required this.name,
  });

  final String id;
  final String name;
}

class MeetingStatusHotel {
  const MeetingStatusHotel({
    required this.id,
    required this.name,
  });

  final String id;
  final String name;
}

class MeetingStatusItem {
  const MeetingStatusItem({
    required this.id,
    required this.visitDate,
    required this.city,
    required this.agentId,
    required this.contactPerson,
    required this.status,
    required this.hotelId,
    this.agendaOfMeeting = '',
    this.minutesOfMeeting = '',
    this.keyDiscussionPoints = '',
  });

  final String id;
  final String visitDate;
  final String city;
  final String agentId;
  final String contactPerson;
  final String status;
  final String hotelId;
  final String agendaOfMeeting;
  final String minutesOfMeeting;
  final String keyDiscussionPoints;

  MeetingStatusItem copyWith({
    String? status,
  }) {
    return MeetingStatusItem(
      id: id,
      visitDate: visitDate,
      city: city,
      agentId: agentId,
      contactPerson: contactPerson,
      status: status ?? this.status,
      hotelId: hotelId,
      agendaOfMeeting: agendaOfMeeting,
      minutesOfMeeting: minutesOfMeeting,
      keyDiscussionPoints: keyDiscussionPoints,
    );
  }

  factory MeetingStatusItem.fromJson(Map<String, dynamic> json) {
    return MeetingStatusItem(
      id: '${json['id'] ?? ''}',
      visitDate: (json['visit_date'] as String?) ?? '',
      city: (json['city'] as String?) ?? '',
      agentId: '${json['agent_id'] ?? ''}',
      contactPerson: (json['contact_person'] as String?) ?? '',
      status: ((json['status'] as String?) ?? 'pending').toLowerCase(),
      hotelId: '${json['hotel_id'] ?? ''}',
      agendaOfMeeting: (json['agenda_of_meeting'] as String?) ?? '',
      minutesOfMeeting: (json['minutes_of_meeting'] as String?) ?? '',
      keyDiscussionPoints: (json['key_discussion_points'] as String?) ?? '',
    );
  }
}

class SalesExecutiveMeetingStatusService {
  const SalesExecutiveMeetingStatusService();

  /* =======================================================
     LOOKUPS
     ======================================================= */
  Future<List<MeetingStatusAgent>> getAgents() async {
    final dynamic response = await ApiService.get('/api/agents');
    final Map<String, dynamic> body = _asMap(response);
    final List<dynamic> data = (body['data'] as List<dynamic>?) ?? <dynamic>[];

    return data.whereType<Map<String, dynamic>>().map((Map<String, dynamic> row) {
      return MeetingStatusAgent(
        id: '${row['id'] ?? ''}',
        name: (row['agency'] as String?) ??
            (row['agency_name'] as String?) ??
            (row['agent_name'] as String?) ??
            'Agent ${row['id'] ?? ''}',
      );
    }).toList();
  }

  Future<List<MeetingStatusHotel>> getHotels() async {
    final dynamic response = await ApiService.get('/api/hotels');
    final Map<String, dynamic> body = _asMap(response);
    final List<dynamic> data = (body['data'] as List<dynamic>?) ?? <dynamic>[];

    return data.whereType<Map<String, dynamic>>().map((Map<String, dynamic> row) {
      return MeetingStatusHotel(
        id: '${row['id'] ?? ''}',
        name: (row['name'] as String?) ??
            (row['hotel_name'] as String?) ??
            'Hotel ${row['id'] ?? ''}',
      );
    }).toList();
  }

  /* =======================================================
     MEETING STATUS
     ======================================================= */
  Future<List<MeetingStatusItem>> getMeetings() async {
    final dynamic response = await ApiService.get('/api/sales-executives/meetings');
    final Map<String, dynamic> body = _asMap(response);
    final List<dynamic> data = (body['data'] as List<dynamic>?) ?? <dynamic>[];

    return data
        .whereType<Map<String, dynamic>>()
        .map(MeetingStatusItem.fromJson)
        .toList();
  }

  Future<void> updateMeetingStatus({
    required String meetingId,
    required String status,
  }) async {
    await ApiService.put(
      '/api/sales-executives/meetings/$meetingId',
      <String, dynamic>{
        'status': status,
      },
    );
  }

  Map<String, dynamic> _asMap(dynamic source) {
    if (source is Map<String, dynamic>) {
      return source;
    }

    return <String, dynamic>{};
  }
}