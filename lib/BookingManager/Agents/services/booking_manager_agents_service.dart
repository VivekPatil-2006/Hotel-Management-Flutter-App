import '../../../api_service.dart';

class BookingManagerAgent {
  const BookingManagerAgent({
    required this.id,
    required this.agency,
    required this.contactPerson,
    required this.phone,
    required this.city,
    required this.region,
    required this.street,
    required this.designation,
    required this.email,
  });

  final String id;
  final String agency;
  final String contactPerson;
  final String phone;
  final String city;
  final String region;
  final String street;
  final String designation;
  final String email;

  factory BookingManagerAgent.fromJson(Map<String, dynamic> json) {
    return BookingManagerAgent(
      id: '${json['id'] ?? ''}',
      agency: (json['agency'] as String?) ??
          (json['agent_name'] as String?) ??
          '',
      contactPerson: (json['contact_person'] as String?) ?? '',
      phone: (json['phone'] as String?) ??
          (json['contact_number'] as String?) ??
          '',
      city: (json['city'] as String?) ?? '',
      region: (json['region'] as String?) ?? '',
      street: (json['street'] as String?) ?? '',
      designation: (json['designation'] as String?) ?? '',
      email: (json['email'] as String?) ?? '',
    );
  }
}

class BookingManagerAgentPayload {
  const BookingManagerAgentPayload({
    required this.agency,
    required this.city,
    required this.region,
    required this.street,
    required this.contactPerson,
    required this.phone,
    required this.designation,
    required this.email,
  });

  final String agency;
  final String city;
  final String region;
  final String street;
  final String contactPerson;
  final String phone;
  final String designation;
  final String email;

  Map<String, dynamic> toApiBody() {
    return <String, dynamic>{
      'agency': agency.trim(),
      'city': city.trim(),
      'region': region.trim(),
      'street': street.trim(),
      'contact_person': contactPerson.trim(),
      'contact_number': phone.trim(),
      'designation': designation.trim(),
      'email': email.trim(),
      'contacts': <Map<String, dynamic>>[
        <String, dynamic>{
          'contact_person': contactPerson.trim(),
          'contact_number': phone.trim(),
          'designation': designation.trim(),
          'email': email.trim(),
          'is_primary': true,
        },
      ],
    };
  }
}

class BookingManagerAgentsService {
  const BookingManagerAgentsService();

  /* =======================================================
     AGENTS
     ======================================================= */
  Future<List<BookingManagerAgent>> getAgents() async {
    final dynamic response = await ApiService.get('/api/agents');
    final Map<String, dynamic> body = _asMap(response);
    final List<dynamic> data = (body['data'] as List<dynamic>?) ?? <dynamic>[];

    return data
        .whereType<Map<String, dynamic>>()
        .map(BookingManagerAgent.fromJson)
        .toList();
  }

  Future<void> createAgent(BookingManagerAgentPayload payload) async {
    await ApiService.post('/api/agents', payload.toApiBody());
  }

  Future<void> updateAgent({
    required String id,
    required BookingManagerAgentPayload payload,
  }) async {
    await ApiService.put('/api/agents/$id', payload.toApiBody());
  }

  Future<void> deleteAgent(String id) async {
    await ApiService.delete('/api/agents/$id');
  }

  Map<String, dynamic> _asMap(dynamic source) {
    if (source is Map<String, dynamic>) {
      return source;
    }

    return <String, dynamic>{};
  }
}
