import '../../../api_service.dart';

class MeetingFollowUpAgent {
  const MeetingFollowUpAgent({
    required this.id,
    required this.name,
  });

  final String id;
  final String name;
}

class MeetingFollowUpItem {
  const MeetingFollowUpItem({
    required this.id,
    required this.visitDate,
    required this.city,
    required this.agentId,
    required this.contactPerson,
    required this.status,
    required this.nextFollowUpDate,
    required this.remarks,
  });

  final String id;
  final String visitDate;
  final String city;
  final String agentId;
  final String contactPerson;
  final String status;
  final String nextFollowUpDate;
  final String remarks;

  MeetingFollowUpItem copyWith({
    String? nextFollowUpDate,
    String? remarks,
  }) {
    return MeetingFollowUpItem(
      id: id,
      visitDate: visitDate,
      city: city,
      agentId: agentId,
      contactPerson: contactPerson,
      status: status,
      nextFollowUpDate: nextFollowUpDate ?? this.nextFollowUpDate,
      remarks: remarks ?? this.remarks,
    );
  }

  factory MeetingFollowUpItem.fromJson(Map<String, dynamic> json) {
    return MeetingFollowUpItem(
      id: '${json['id'] ?? ''}',
      visitDate: (json['visit_date'] as String?) ?? '',
      city: (json['city'] as String?) ?? '',
      agentId: '${json['agent_id'] ?? ''}',
      contactPerson: (json['contact_person'] as String?) ?? '',
      status: ((json['status'] as String?) ?? 'pending').toLowerCase(),
      nextFollowUpDate: (json['next_followup_date'] as String?) ?? '',
      remarks: (json['remarks'] as String?) ?? '',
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
      );
    }).toList();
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
    await ApiService.put(
      '/api/sales-executives/meetings/$meetingId',
      <String, dynamic>{
        'next_followup_date':
            nextFollowUpDate.trim().isEmpty ? null : nextFollowUpDate.trim(),
        'remarks': remarks,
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