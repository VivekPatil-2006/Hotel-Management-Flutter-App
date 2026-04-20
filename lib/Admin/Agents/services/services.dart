import 'package:hotel_management_system/api_service.dart';

class AgentItem {
  const AgentItem({
    required this.id,
    required this.agency,
    required this.contactPerson,
    required this.phone,
    required this.city,
    required this.region,
    required this.street,
    required this.designation,
    required this.email,
    required this.profileImageUrl,
  });

  final int id;
  final String agency;
  final String contactPerson;
  final String phone;
  final String city;
  final String region;
  final String street;
  final String designation;
  final String email;
  final String profileImageUrl;

  factory AgentItem.fromJson(Map<String, dynamic> json) {
    final String agency = _toStringValue(json['agency']);
    final String contactPerson = _toStringValue(json['contactPerson']);
    final String phone = _toStringValue(json['phone']);

    return AgentItem(
      id: _toInt(json['id']),
      agency: agency.isEmpty ? _toStringValue(json['agent_name']) : agency,
      contactPerson:
          contactPerson.isEmpty ? _toStringValue(json['contact_person']) : contactPerson,
      phone: phone.isEmpty ? _toStringValue(json['contact_number']) : phone,
      city: _toStringValue(json['city']),
      region: _toStringValue(json['region']),
      street: _toStringValue(json['street']),
      designation: _toStringValue(json['designation']),
      email: _toStringValue(json['email']),
      profileImageUrl: _toStringValue(
        json['profile_image'],
        fallback: _toStringValue(json['profileImage']),
      ),
    );
  }

  static int _toInt(dynamic value) {
    if (value is int) {
      return value;
    }

    if (value is num) {
      return value.toInt();
    }

    return int.tryParse(value?.toString() ?? '') ?? 0;
  }

  static String _toStringValue(dynamic value, {String fallback = ''}) {
    final String parsed = value?.toString().trim() ?? '';
    return parsed.isEmpty ? fallback : parsed;
  }
}

class AgentPayload {
  const AgentPayload({
    required this.agency,
    required this.contactPerson,
    required this.phone,
    required this.city,
    required this.region,
    required this.street,
    required this.designation,
    required this.email,
    required this.profileImage,
  });

  final String agency;
  final String contactPerson;
  final String phone;
  final String city;
  final String region;
  final String street;
  final String designation;
  final String email;
  final String profileImage;

  Map<String, dynamic> toApiBody() {
    return <String, dynamic>{
      'agency': agency,
      'contact_person': contactPerson,
      'phone': phone,
      'city': city,
      'region': region,
      'street': street,
      'designation': designation,
      'email': email,
      'profile_image': profileImage,
    };
  }

  Map<String, String> toMultipartFields() {
    return <String, String>{
      'agency': agency,
      'contact_person': contactPerson,
      'phone': phone,
      'city': city,
      'region': region,
      'street': street,
      'designation': designation,
      'email': email,
      'profile_image': profileImage,
    };
  }
}

class AgentsService {
  const AgentsService();

  Future<List<AgentItem>> fetchAgents() async {
    final dynamic response = await ApiService.get('/api/agents');
    final Map<String, dynamic> body = _asMap(response);
    final List<dynamic> data = (body['data'] as List<dynamic>?) ?? <dynamic>[];

    return data
        .whereType<Map<String, dynamic>>()
        .map(AgentItem.fromJson)
        .toList();
  }

  Future<void> createAgent(
    AgentPayload payload, {
    String? profileImageFilePath,
  }) async {
    if (profileImageFilePath != null && profileImageFilePath.trim().isNotEmpty) {
      await ApiService.postMultipart(
        '/api/agents',
        fields: payload.toMultipartFields(),
        fileFieldName: 'profileImage',
        filePath: profileImageFilePath,
      );
      return;
    }

    await ApiService.post('/api/agents', payload.toApiBody());
  }

  Future<void> updateAgent(
    int id,
    AgentPayload payload, {
    String? profileImageFilePath,
  }) async {
    if (profileImageFilePath != null && profileImageFilePath.trim().isNotEmpty) {
      await ApiService.putMultipart(
        '/api/agents/$id',
        fields: payload.toMultipartFields(),
        fileFieldName: 'profileImage',
        filePath: profileImageFilePath,
      );
      return;
    }

    await ApiService.put('/api/agents/$id', payload.toApiBody());
  }

  Future<void> deleteAgent(int id) async {
    await ApiService.delete('/api/agents/$id');
  }

  Map<String, dynamic> _asMap(dynamic source) {
    if (source is Map<String, dynamic>) {
      return source;
    }

    return <String, dynamic>{};
  }
}
