import '../../../api_service.dart';

class SalesExecutiveLookupItem {
  const SalesExecutiveLookupItem({
    required this.id,
    required this.label,
  });

  final String id;
  final String label;
}

class SalesExecutiveMeeting {
  const SalesExecutiveMeeting({
    required this.id,
    required this.visitDate,
    required this.city,
    required this.agentId,
    required this.contactPerson,
    required this.designation,
    required this.typeOfAgent,
    required this.hotelId,
    required this.purposeOfVisit,
    required this.keyDiscussionPoints,
    required this.clientProfile,
    required this.expectedRoomNight,
    required this.season,
    required this.rateShared,
    required this.specialRequirements,
    required this.competitorHotelId,
    required this.agentInterestLevel,
    required this.nextFollowUpDate,
    required this.remarks,
    required this.status,
    required this.description,
    required this.dueDate,
    required this.areaOfMeeting,
    required this.agendaOfMeeting,
    required this.minutesOfMeeting,
    required this.createdAt,
  });

  final String id;
  final String visitDate;
  final String city;
  final String agentId;
  final String contactPerson;
  final String designation;
  final String typeOfAgent;
  final String hotelId;
  final String purposeOfVisit;
  final String keyDiscussionPoints;
  final String clientProfile;
  final String expectedRoomNight;
  final String season;
  final String rateShared;
  final String specialRequirements;
  final String competitorHotelId;
  final String agentInterestLevel;
  final String nextFollowUpDate;
  final String remarks;
  final String status;
  final String description;
  final String dueDate;
  final String areaOfMeeting;
  final String agendaOfMeeting;
  final String minutesOfMeeting;
  final String createdAt;

  factory SalesExecutiveMeeting.fromJson(Map<String, dynamic> json) {
    return SalesExecutiveMeeting(
      id: '${json['id'] ?? ''}',
      visitDate: (json['visit_date'] as String?) ?? '',
      city: (json['city'] as String?) ?? '',
      agentId: '${json['agent_id'] ?? ''}',
      contactPerson: (json['contact_person'] as String?) ?? '',
      designation: (json['designation'] as String?) ?? '',
      typeOfAgent: (json['type_of_agent'] as String?) ?? '',
      hotelId: '${json['hotel_id'] ?? ''}',
      purposeOfVisit: (json['purpose_of_visit'] as String?) ?? '',
      keyDiscussionPoints: (json['key_discussion_points'] as String?) ?? '',
      clientProfile: (json['client_profile'] as String?) ?? '',
      expectedRoomNight: json['expected_room_night'] == null
          ? ''
          : '${json['expected_room_night']}',
      season: (json['season'] as String?) ?? '',
      rateShared: (json['rate_shared'] as String?) ?? '',
      specialRequirements: (json['special_requirements'] as String?) ?? '',
      competitorHotelId: '${json['competitor_hotel_id'] ?? ''}',
      agentInterestLevel: (json['agent_interest_level'] as String?) ?? '',
      nextFollowUpDate: (json['next_followup_date'] as String?) ?? '',
      remarks: (json['remarks'] as String?) ?? '',
      status: (json['status'] as String?) ?? 'pending',
      description: (json['description'] as String?) ?? '',
      dueDate: (json['due_date'] as String?) ?? '',
      areaOfMeeting: (json['area_of_meeting'] as String?) ?? '',
      agendaOfMeeting: (json['agenda_of_meeting'] as String?) ?? '',
      minutesOfMeeting: (json['minutes_of_meeting'] as String?) ?? '',
      createdAt: (json['created_at'] as String?) ?? '',
    );
  }
}

class SalesExecutiveMeetingPayload {
  const SalesExecutiveMeetingPayload({
    required this.visitDate,
    required this.city,
    required this.agentId,
    required this.contactPerson,
    required this.designation,
    required this.typeOfAgent,
    required this.hotelId,
    required this.purposeOfVisit,
    required this.keyDiscussionPoints,
    required this.clientProfile,
    required this.expectedRoomNight,
    required this.season,
    required this.rateShared,
    required this.specialRequirements,
    required this.competitorHotelId,
    required this.agentInterestLevel,
    required this.nextFollowUpDate,
    required this.remarks,
    required this.status,
    required this.description,
    required this.dueDate,
    required this.areaOfMeeting,
    required this.agendaOfMeeting,
    required this.minutesOfMeeting,
  });

  final String visitDate;
  final String city;
  final String agentId;
  final String contactPerson;
  final String designation;
  final String typeOfAgent;
  final String hotelId;
  final String purposeOfVisit;
  final String keyDiscussionPoints;
  final String clientProfile;
  final String expectedRoomNight;
  final String season;
  final String rateShared;
  final String specialRequirements;
  final String competitorHotelId;
  final String agentInterestLevel;
  final String nextFollowUpDate;
  final String remarks;
  final String status;
  final String description;
  final String dueDate;
  final String areaOfMeeting;
  final String agendaOfMeeting;
  final String minutesOfMeeting;

  Map<String, dynamic> toApiBody() {
    return <String, dynamic>{
      'visit_date': visitDate,
      'city': city,
      'agent_id': agentId.isEmpty ? null : agentId,
      'contact_person': contactPerson,
      'designation': designation,
      'type_of_agent': typeOfAgent,
      'hotel_id': hotelId.isEmpty ? null : hotelId,
      'purpose_of_visit': purposeOfVisit,
      'key_discussion_points': keyDiscussionPoints,
      'client_profile': clientProfile,
      'expected_room_night':
          expectedRoomNight.trim().isEmpty ? null : expectedRoomNight.trim(),
      'season': season,
      'rate_shared': rateShared,
      'special_requirements': specialRequirements,
      'competitor_hotel_id':
          competitorHotelId.isEmpty ? null : competitorHotelId,
      'agent_interest_level': agentInterestLevel,
      'next_followup_date': nextFollowUpDate.trim().isEmpty
          ? null
          : nextFollowUpDate.trim(),
      'remarks': remarks,
      'status': status,
      'description': description,
      'due_date': dueDate.trim().isEmpty ? null : dueDate.trim(),
      'area_of_meeting': areaOfMeeting,
      'agenda_of_meeting': agendaOfMeeting,
      'minutes_of_meeting': minutesOfMeeting,
    };
  }
}

class SalesExecutiveMeetingsService {
  const SalesExecutiveMeetingsService();

  /* =======================================================
     MEETINGS
     ======================================================= */
  Future<List<SalesExecutiveMeeting>> getMeetings({
    String? agentId,
    String? hotelId,
  }) async {
    final Map<String, String> params = <String, String>{};
    if (agentId != null && agentId.trim().isNotEmpty) {
      params['agent_id'] = agentId.trim();
    }
    if (hotelId != null && hotelId.trim().isNotEmpty) {
      params['hotel_id'] = hotelId.trim();
    }

    final String query = params.entries
        .map((MapEntry<String, String> e) =>
            '${e.key}=${Uri.encodeQueryComponent(e.value)}')
        .join('&');
    final String path = query.isEmpty
        ? '/api/sales-executives/meetings'
        : '/api/sales-executives/meetings?$query';
    final dynamic response = await ApiService.get(path);
    final Map<String, dynamic> body = _asMap(response);
    final List<dynamic> data = (body['data'] as List<dynamic>?) ?? <dynamic>[];

    return data
        .whereType<Map<String, dynamic>>()
        .map(SalesExecutiveMeeting.fromJson)
        .toList();
  }

  Future<void> createMeeting(SalesExecutiveMeetingPayload payload) async {
    await ApiService.post('/api/sales-executives/meetings', payload.toApiBody());
  }

  Future<void> updateMeeting({
    required String id,
    required SalesExecutiveMeetingPayload payload,
  }) async {
    await ApiService.put('/api/sales-executives/meetings/$id', payload.toApiBody());
  }

  Future<void> deleteMeeting(String id) async {
    await ApiService.delete('/api/sales-executives/meetings/$id');
  }

  /* =======================================================
     LOOKUPS
     ======================================================= */
  Future<List<SalesExecutiveLookupItem>> getAgents() async {
    final dynamic response = await ApiService.get('/api/agents');
    final Map<String, dynamic> body = _asMap(response);
    final List<dynamic> data = (body['data'] as List<dynamic>?) ?? <dynamic>[];

    return data.whereType<Map<String, dynamic>>().map((Map<String, dynamic> row) {
      return SalesExecutiveLookupItem(
        id: '${row['id'] ?? ''}',
        label: (row['agency'] as String?) ??
            (row['agency_name'] as String?) ??
            (row['agent_name'] as String?) ??
            'Agent ${row['id'] ?? ''}',
      );
    }).toList();
  }

  Future<List<SalesExecutiveLookupItem>> getHotels() async {
    final dynamic response = await ApiService.get('/api/hotels');
    final Map<String, dynamic> body = _asMap(response);
    final List<dynamic> data = (body['data'] as List<dynamic>?) ?? <dynamic>[];

    return data.whereType<Map<String, dynamic>>().map((Map<String, dynamic> row) {
      return SalesExecutiveLookupItem(
        id: '${row['id'] ?? ''}',
        label: (row['name'] as String?) ??
            (row['hotel_name'] as String?) ??
            'Hotel ${row['id'] ?? ''}',
      );
    }).toList();
  }

  Map<String, dynamic> _asMap(dynamic source) {
    if (source is Map<String, dynamic>) {
      return source;
    }

    return <String, dynamic>{};
  }
}
