import 'package:hotel_management_system/api_service.dart';

class SalesExecutive {
  const SalesExecutive({
    required this.id,
    required this.name,
    required this.email,
    required this.phone,
    required this.region,
    required this.city,
    required this.street,
    required this.designation,
    required this.status,
  });

  final String id;
  final String name;
  final String email;
  final String phone;
  final String region;
  final String city;
  final String street;
  final String designation;
  final String status;

  factory SalesExecutive.fromJson(Map<String, dynamic> json) {
    final String parsedName = _toStringValue(json['name']);
    final bool inactiveByFlag = json['is_active'] == false;

    return SalesExecutive(
      id: _toStringValue(json['id']),
      name: parsedName.isEmpty ? _toStringValue(json['full_name']) : parsedName,
      email: _toStringValue(json['email']),
      phone: _toStringValue(json['phone']),
      region: _toStringValue(json['region']),
      city: _toStringValue(json['city']),
      street: _toStringValue(json['street']),
      designation: _toStringValue(json['designation']),
      status: _toStringValue(
        json['status'],
        fallback: inactiveByFlag ? 'Inactive' : 'Active',
      ),
    );
  }

  static String _toStringValue(dynamic value, {String fallback = ''}) {
    final String parsed = value?.toString().trim() ?? '';
    return parsed.isEmpty ? fallback : parsed;
  }
}

class SalesExecutivePayload {
  const SalesExecutivePayload({
    required this.name,
    required this.email,
    required this.phone,
    required this.region,
    required this.city,
    required this.street,
    required this.designation,
    required this.status,
    this.password,
  });

  final String name;
  final String email;
  final String phone;
  final String region;
  final String city;
  final String street;
  final String designation;
  final String status;
  final String? password;

  Map<String, dynamic> toApiBody() {
    return <String, dynamic>{
      'name': name,
      'email': email,
      'phone': phone,
      'region': region,
      'city': city,
      'street': street,
      'designation': designation,
      'status': status,
      if (password != null && password!.trim().isNotEmpty) 'password': password,
    };
  }
}

class SalesExecutivesService {
  const SalesExecutivesService();

  Future<List<SalesExecutive>> fetchExecutives() async {
    final dynamic response = await ApiService.get('/api/sales-executives');
    final Map<String, dynamic> body = _asMap(response);
    final List<dynamic> data = (body['data'] as List<dynamic>?) ?? <dynamic>[];

    return data
        .whereType<Map<String, dynamic>>()
        .map(SalesExecutive.fromJson)
        .toList();
  }

  Future<void> createExecutive(SalesExecutivePayload payload) async {
    await ApiService.post('/api/sales-executives', payload.toApiBody());
  }

  Future<void> updateExecutive(String id, SalesExecutivePayload payload) async {
    await ApiService.put('/api/sales-executives/$id', payload.toApiBody());
  }

  Future<void> deleteExecutive(String id) async {
    await ApiService.delete('/api/sales-executives/$id');
  }

  Map<String, dynamic> _asMap(dynamic source) {
    if (source is Map<String, dynamic>) {
      return source;
    }

    return <String, dynamic>{};
  }
}
