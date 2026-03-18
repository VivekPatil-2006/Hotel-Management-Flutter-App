import 'package:hotel_management_system/api_service.dart';

class HotelItem {
  const HotelItem({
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

  factory HotelItem.fromJson(Map<String, dynamic> json) {
    return HotelItem(
      id: _toStringValue(json['id']),
      name: _toStringValue(json['name'], fallback: _toStringValue(json['hotel_name'])),
      city: _toStringValue(json['city']),
      region: _toStringValue(json['region']),
      street: _toStringValue(json['street']),
      rating: _toInt(json['rating']),
      contactPerson: _toStringValue(
        json['contactPerson'],
        fallback: _toStringValue(json['contact_person']),
      ),
      phone: _toStringValue(json['phone'], fallback: _toStringValue(json['contact_number'])),
      email: _toStringValue(json['email']),
    );
  }
}

class RoomItem {
  const RoomItem({
    required this.id,
    required this.type,
    required this.count,
    required this.price,
    required this.rating,
    required this.services,
  });

  final String id;
  final String type;
  final int count;
  final double price;
  final int rating;
  final String services;

  factory RoomItem.fromJson(Map<String, dynamic> json) {
    return RoomItem(
      id: _toStringValue(json['id']),
      type: _toStringValue(json['type'], fallback: _toStringValue(json['room_type'])),
      count: _toInt(json['count'], fallback: _toInt(json['total_rooms'])),
      price: _toDouble(json['price'], fallback: _toDouble(json['price_per_day'])),
      rating: _toInt(json['rating']),
      services: _toStringValue(json['services']),
    );
  }
}

class MealItem {
  const MealItem({
    required this.id,
    required this.mealType,
    required this.category,
    required this.dishName,
    required this.price,
  });

  final String id;
  final String mealType;
  final String category;
  final String dishName;
  final double price;

  factory MealItem.fromJson(Map<String, dynamic> json) {
    return MealItem(
      id: _toStringValue(json['id']),
      mealType: _toStringValue(json['mealType'], fallback: _toStringValue(json['meal_type'])),
      category: _toStringValue(json['category'], fallback: _toStringValue(json['meal_category'])),
      dishName: _toStringValue(json['dishName'], fallback: _toStringValue(json['dish_name'])),
      price: _toDouble(json['price']),
    );
  }
}

class HotelPayload {
  const HotelPayload({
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
  final int rating;
  final String contactPerson;
  final String phone;
  final String email;

  Map<String, dynamic> toApiBody() {
    return <String, dynamic>{
      'name': name,
      'city': city,
      'region': region,
      'street': street,
      'rating': rating,
      'contact_person': contactPerson,
      'phone': phone,
      'email': email,
    };
  }
}

class HotelsService {
  const HotelsService();

  Future<List<HotelItem>> fetchHotels() async {
    final dynamic response = await ApiService.get('/api/hotels');
    final Map<String, dynamic> body = _asMap(response);
    final List<dynamic> data = (body['data'] as List<dynamic>?) ?? <dynamic>[];

    return data.whereType<Map<String, dynamic>>().map(HotelItem.fromJson).toList();
  }

  Future<HotelItem> fetchHotelById(String hotelId) async {
    final dynamic response = await ApiService.get('/api/hotels/$hotelId');
    final Map<String, dynamic> body = _asMap(response);
    final Map<String, dynamic> data =
        (body['data'] as Map<String, dynamic>?) ?? <String, dynamic>{};

    return HotelItem.fromJson(data);
  }

  Future<List<RoomItem>> fetchRoomsByHotel(String hotelId) async {
    final dynamic response = await ApiService.get('/api/rooms/hotel/$hotelId');
    final Map<String, dynamic> body = _asMap(response);
    final List<dynamic> data = (body['data'] as List<dynamic>?) ?? <dynamic>[];

    return data.whereType<Map<String, dynamic>>().map(RoomItem.fromJson).toList();
  }

  Future<List<MealItem>> fetchMealsByHotel(String hotelId) async {
    final dynamic response = await ApiService.get('/api/meals/hotel/$hotelId');
    final Map<String, dynamic> body = _asMap(response);
    final List<dynamic> data = (body['data'] as List<dynamic>?) ?? <dynamic>[];

    return data.whereType<Map<String, dynamic>>().map(MealItem.fromJson).toList();
  }

  Future<void> createHotel(HotelPayload payload) async {
    await ApiService.post('/api/hotels', payload.toApiBody());
  }

  Future<void> updateHotel(String id, HotelPayload payload) async {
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

String _toStringValue(dynamic value, {String fallback = ''}) {
  final String parsed = value?.toString().trim() ?? '';
  return parsed.isEmpty ? fallback : parsed;
}

int _toInt(dynamic value, {int fallback = 0}) {
  if (value is int) {
    return value;
  }

  if (value is num) {
    return value.toInt();
  }

  return int.tryParse(value?.toString() ?? '') ?? fallback;
}

double _toDouble(dynamic value, {double fallback = 0}) {
  if (value is num) {
    return value.toDouble();
  }

  return double.tryParse(value?.toString() ?? '') ?? fallback;
}
