import '../../../api_service.dart';

class MeetingActionPointAgent {
  const MeetingActionPointAgent({
    required this.id,
    required this.name,
  });

  final String id;
  final String name;
}

class MeetingActionPointHotel {
  const MeetingActionPointHotel({
    required this.id,
    required this.name,
  });

  final String id;
  final String name;
}

class MeetingActionPointItem {
  const MeetingActionPointItem({
    required this.id,
    required this.visitDate,
    required this.city,
    required this.agentId,
    required this.hotelId,
    required this.contactPerson,
    required this.status,
    required this.actionPoints,
    required this.agenda,
  });

  final String id;
  final String visitDate;
  final String city;
  final String agentId;
  final String hotelId;
  final String contactPerson;
  final String status;
  final String actionPoints;
  final String agenda;

  MeetingActionPointItem copyWith({
    String? actionPoints,
    String? agenda,
  }) {
    return MeetingActionPointItem(
      id: id,
      visitDate: visitDate,
      city: city,
      agentId: agentId,
      hotelId: hotelId,
      contactPerson: contactPerson,
      status: status,
      actionPoints: actionPoints ?? this.actionPoints,
      agenda: agenda ?? this.agenda,
    );
  }

  factory MeetingActionPointItem.fromJson(Map<String, dynamic> json) {
    return MeetingActionPointItem(
      id: '${json['id'] ?? ''}',
      visitDate: (json['visit_date'] as String?) ?? '',
      city: (json['city'] as String?) ?? '',
      agentId: '${json['agent_id'] ?? ''}',
      hotelId: '${json['hotel_id'] ?? ''}',
      contactPerson: (json['contact_person'] as String?) ?? '',
      status: ((json['status'] as String?) ?? 'pending').toLowerCase(),
      actionPoints: (json['key_discussion_points'] as String?) ?? '',
      agenda: (json['agenda_of_meeting'] as String?) ?? '',
    );
  }
}

class SalesExecutiveMeetingActionPointsService {
  const SalesExecutiveMeetingActionPointsService();

  /* =======================================================
     LOOKUPS
     ======================================================= */
  Future<List<MeetingActionPointAgent>> getAgents() async {
    final dynamic response = await ApiService.get('/api/agents');
    final Map<String, dynamic> body = _asMap(response);
    final List<dynamic> data = (body['data'] as List<dynamic>?) ?? <dynamic>[];

    return data.whereType<Map<String, dynamic>>().map((Map<String, dynamic> row) {
      return MeetingActionPointAgent(
        id: '${row['id'] ?? ''}',
        name: (row['agency'] as String?) ??
            (row['agency_name'] as String?) ??
            (row['agent_name'] as String?) ??
            'Agent ${row['id'] ?? ''}',
      );
    }).toList();
  }

  Future<List<MeetingActionPointHotel>> getHotels() async {
    final dynamic response = await ApiService.get('/api/hotels');
    final Map<String, dynamic> body = _asMap(response);
    final List<dynamic> data = (body['data'] as List<dynamic>?) ?? <dynamic>[];

    return data.whereType<Map<String, dynamic>>().map((Map<String, dynamic> row) {
      return MeetingActionPointHotel(
        id: '${row['id'] ?? ''}',
        name: (row['name'] as String?) ??
            (row['hotel_name'] as String?) ??
            'Hotel ${row['id'] ?? ''}',
      );
    }).toList();
  }

  /* =======================================================
     ACTION POINTS
     ======================================================= */
  Future<List<MeetingActionPointItem>> getMeetings() async {
    final dynamic response = await ApiService.get('/api/sales-executives/meetings');
    final Map<String, dynamic> body = _asMap(response);
    final List<dynamic> data = (body['data'] as List<dynamic>?) ?? <dynamic>[];

    return data
        .whereType<Map<String, dynamic>>()
        .map(MeetingActionPointItem.fromJson)
        .toList();
  }

  Future<void> updateActionPoints({
    required String meetingId,
    required String actionPoints,
    required String agenda,
  }) async {
    await ApiService.put(
      '/api/sales-executives/meetings/$meetingId',
      <String, dynamic>{
        'key_discussion_points': actionPoints,
        'agenda_of_meeting': agenda,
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
