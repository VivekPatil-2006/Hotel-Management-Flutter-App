import '../../../api_service.dart';

class MeetingNotesAgent {
  const MeetingNotesAgent({
    required this.id,
    required this.name,
  });

  final String id;
  final String name;
}

class MeetingNotesHotel {
  const MeetingNotesHotel({
    required this.id,
    required this.name,
  });

  final String id;
  final String name;
}

class MeetingNotesItem {
  const MeetingNotesItem({
    required this.id,
    required this.visitDate,
    required this.city,
    required this.agentId,
    required this.hotelId,
    required this.contactPerson,
    required this.status,
    required this.description,
  });

  final String id;
  final String visitDate;
  final String city;
  final String agentId;
  final String hotelId;
  final String contactPerson;
  final String status;
  final String description;

  MeetingNotesItem copyWith({
    String? description,
  }) {
    return MeetingNotesItem(
      id: id,
      visitDate: visitDate,
      city: city,
      agentId: agentId,
      hotelId: hotelId,
      contactPerson: contactPerson,
      status: status,
      description: description ?? this.description,
    );
  }

  factory MeetingNotesItem.fromJson(Map<String, dynamic> json) {
    return MeetingNotesItem(
      id: '${json['id'] ?? ''}',
      visitDate: (json['visit_date'] as String?) ?? '',
      city: (json['city'] as String?) ?? '',
      agentId: '${json['agent_id'] ?? ''}',
      hotelId: '${json['hotel_id'] ?? ''}',
      contactPerson: (json['contact_person'] as String?) ?? '',
      status: ((json['status'] as String?) ?? 'pending').toLowerCase(),
      description: (json['description'] as String?) ?? '',
    );
  }
}

class SalesExecutiveMeetingNotesService {
  const SalesExecutiveMeetingNotesService();

  /* =======================================================
     LOOKUPS
     ======================================================= */
  Future<List<MeetingNotesAgent>> getAgents() async {
    final dynamic response = await ApiService.get('/api/agents');
    final Map<String, dynamic> body = _asMap(response);
    final List<dynamic> data = (body['data'] as List<dynamic>?) ?? <dynamic>[];

    return data.whereType<Map<String, dynamic>>().map((Map<String, dynamic> row) {
      return MeetingNotesAgent(
        id: '${row['id'] ?? ''}',
        name: (row['agency'] as String?) ??
            (row['agency_name'] as String?) ??
            (row['agent_name'] as String?) ??
            'Agent ${row['id'] ?? ''}',
      );
    }).toList();
  }

  Future<List<MeetingNotesHotel>> getHotels() async {
    final dynamic response = await ApiService.get('/api/hotels');
    final Map<String, dynamic> body = _asMap(response);
    final List<dynamic> data = (body['data'] as List<dynamic>?) ?? <dynamic>[];

    return data.whereType<Map<String, dynamic>>().map((Map<String, dynamic> row) {
      return MeetingNotesHotel(
        id: '${row['id'] ?? ''}',
        name: (row['name'] as String?) ??
            (row['hotel_name'] as String?) ??
            'Hotel ${row['id'] ?? ''}',
      );
    }).toList();
  }

  /* =======================================================
     MEETING NOTES
     ======================================================= */
  Future<List<MeetingNotesItem>> getMeetings() async {
    final dynamic response = await ApiService.get('/api/sales-executives/meetings');
    final Map<String, dynamic> body = _asMap(response);
    final List<dynamic> data = (body['data'] as List<dynamic>?) ?? <dynamic>[];

    return data
        .whereType<Map<String, dynamic>>()
        .map(MeetingNotesItem.fromJson)
        .toList();
  }

  Future<void> updateMeetingNotes({
    required String meetingId,
    required String description,
  }) async {
    await ApiService.put(
      '/api/sales-executives/meetings/$meetingId',
      <String, dynamic>{
        'description': description,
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