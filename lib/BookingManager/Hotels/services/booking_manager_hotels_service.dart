import '../../../api_service.dart';

class BookingManagerHotel {
  const BookingManagerHotel({
    required this.id,
    required this.name,
    required this.city,
    required this.region,
    required this.street,
    required this.rating,
    required this.contactPerson,
    required this.phone,
    required this.email,
  });

  final String id;
  final String name;
  final String city;
  final String region;
  final String street;
  final int rating;
  final String contactPerson;
  final String phone;
  final String email;

  factory BookingManagerHotel.fromJson(Map<String, dynamic> json) {
    return BookingManagerHotel(
      id: '${json['id'] ?? ''}',
      name: (json['name'] as String?) ??
          (json['hotel_name'] as String?) ??
          '',
      city: (json['city'] as String?) ?? '',
      region: (json['region'] as String?) ?? '',
      street: (json['street'] as String?) ?? '',
      rating: _asInt(json['rating']),
      contactPerson: (json['contact_person'] as String?) ??
          (json['contactPerson'] as String?) ??
          '',
      phone: (json['phone'] as String?) ??
          (json['contact_number'] as String?) ??
          '',
      email: (json['email'] as String?) ?? '',
    );
  }
}

class BookingManagerHotelPayload {
  const BookingManagerHotelPayload({
    required this.name,
    required this.city,
    required this.region,
    required this.street,
    required this.rating,
    required this.contactPerson,
    required this.phone,
    required this.email,
  });

  final String name;
  final String city;
  final String region;
  final String street;
  final String rating;
  final String contactPerson;
  final String phone;
  final String email;

  Map<String, dynamic> toApiBody() {
    final int parsedRating = int.tryParse(rating.trim()) ?? 0;

    return <String, dynamic>{
      'name': name.trim(),
      'city': city.trim(),
      'region': region.trim(),
      'street': street.trim(),
      'rating': parsedRating,
      'contact_person': contactPerson.trim(),
      'contact_number': phone.trim(),
      'email': email.trim(),
      'contacts': <Map<String, dynamic>>[
        <String, dynamic>{
          'contact_person': contactPerson.trim(),
          'contact_number': phone.trim(),
          'email': email.trim(),
          'designation': '',
          'is_primary': true,
        },
      ],
    };
  }
}

class BookingManagerHotelsService {
  const BookingManagerHotelsService();

  /* =======================================================
     HOTELS
     ======================================================= */
  Future<List<BookingManagerHotel>> getHotels() async {
    final dynamic response = await ApiService.get('/api/hotels');
    final Map<String, dynamic> body = _asMap(response);
    final List<dynamic> data = (body['data'] as List<dynamic>?) ?? <dynamic>[];

    return data
        .whereType<Map<String, dynamic>>()
        .map(BookingManagerHotel.fromJson)
        .toList();
  }

  Future<void> createHotel(BookingManagerHotelPayload payload) async {
    await ApiService.post('/api/hotels', payload.toApiBody());
  }

  Future<void> updateHotel({
    required String id,
    required BookingManagerHotelPayload payload,
  }) async {
    await ApiService.put('/api/hotels/$id', payload.toApiBody());
  }

  Future<void> deleteHotel(String id) async {
    await ApiService.delete('/api/hotels/$id');
  }

  Map<String, dynamic> _asMap(dynamic source) {
    if (source is Map<String, dynamic>) {
      return source;
    }

    return <String, dynamic>{};
  }
}

int _asInt(dynamic value) {
  if (value is int) {
    return value;
  }

  if (value is num) {
    return value.toInt();
  }

  return int.tryParse('$value') ?? 0;
}
