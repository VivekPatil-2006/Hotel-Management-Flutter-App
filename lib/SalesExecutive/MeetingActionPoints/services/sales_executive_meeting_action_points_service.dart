import '../../../api_service.dart';

class MeetingActionPointAgent {
  const MeetingActionPointAgent({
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
    required this.contactPerson,
    required this.status,
    required this.actionPoints,
  });

  final String id;
  final String visitDate;
  final String city;
  final String agentId;
  final String contactPerson;
  final String status;
  final String actionPoints;

  MeetingActionPointItem copyWith({
    String? actionPoints,
  }) {
    return MeetingActionPointItem(
      id: id,
      visitDate: visitDate,
      city: city,
      agentId: agentId,
      contactPerson: contactPerson,
      status: status,
      actionPoints: actionPoints ?? this.actionPoints,
    );
  }

  factory MeetingActionPointItem.fromJson(Map<String, dynamic> json) {
    return MeetingActionPointItem(
      id: '${json['id'] ?? ''}',
      visitDate: (json['visit_date'] as String?) ?? '',
      city: (json['city'] as String?) ?? '',
      agentId: '${json['agent_id'] ?? ''}',
      contactPerson: (json['contact_person'] as String?) ?? '',
      status: ((json['status'] as String?) ?? 'pending').toLowerCase(),
      actionPoints: (json['key_discussion_points'] as String?) ?? '',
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
  }) async {
    await ApiService.put(
      '/api/sales-executives/meetings/$meetingId',
      <String, dynamic>{
        'key_discussion_points': actionPoints,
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