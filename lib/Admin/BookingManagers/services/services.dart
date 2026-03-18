import 'package:hotel_management_system/api_service.dart';

class BookingManager {
  const BookingManager({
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

  final int id;
  final String name;
  final String email;
  final String phone;
  final String region;
  final String city;
  final String street;
  final String designation;
  final String status;

  factory BookingManager.fromJson(Map<String, dynamic> json) {
    final String name = _toStringValue(json['name']);

    return BookingManager(
      id: _toInt(json['id']),
      name: name.isEmpty ? _toStringValue(json['full_name']) : name,
      email: _toStringValue(json['email']),
      phone: _toStringValue(json['phone']),
      region: _toStringValue(json['region']),
      city: _toStringValue(json['city']),
      street: _toStringValue(json['street']),
      designation: _toStringValue(json['designation']),
      status: _toStringValue(json['status'], fallback: 'Active'),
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

class BookingManagerPayload {
  const BookingManagerPayload({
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
      if (password != null && password!.trim().isNotEmpty) 'pass': password,
    };
  }
}

class BookingManagersService {
  const BookingManagersService();

  Future<List<BookingManager>> fetchManagers() async {
    final dynamic response = await ApiService.get('/api/booking-managers');
    final Map<String, dynamic> body = _asMap(response);
    final List<dynamic> data = (body['data'] as List<dynamic>?) ?? <dynamic>[];

    return data
        .whereType<Map<String, dynamic>>()
        .map(BookingManager.fromJson)
        .toList();
  }

  Future<BookingManager> fetchManagerById(int id) async {
    final List<BookingManager> managers = await fetchManagers();
    return managers.firstWhere(
      (BookingManager manager) => manager.id == id,
      orElse: () => throw Exception('Booking manager not found'),
    );
  }

  Future<void> createManager(BookingManagerPayload payload) async {
    await ApiService.post('/api/booking-managers', payload.toApiBody());
  }

  Future<void> updateManager(int id, BookingManagerPayload payload) async {
    await ApiService.put('/api/booking-managers/$id', payload.toApiBody());
  }

  Future<void> deleteManager(int id) async {
    await ApiService.delete('/api/booking-managers/$id');
  }

  Map<String, dynamic> _asMap(dynamic source) {
    if (source is Map<String, dynamic>) {
      return source;
    }

    return <String, dynamic>{};
  }
}
