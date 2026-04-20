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
    required this.profileImageUrl,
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
  final String profileImageUrl;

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
      profileImageUrl: _toStringValue(
        json['profile_image'],
        fallback: _toStringValue(json['profileImage']),
      ),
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
    required this.facilities,
  });

  final String id;
  final String type;
  final int count;
  final double price;
  final int rating;
  final String services;
  final Map<String, String> facilities;

  factory RoomItem.fromJson(Map<String, dynamic> json) {
    return RoomItem(
      id: _toStringValue(json['id']),
      type: _toStringValue(json['type'], fallback: _toStringValue(json['room_type'])),
      count: _toInt(json['count'], fallback: _toInt(json['total_rooms'])),
      price: _toDouble(json['price'], fallback: _toDouble(json['price_per_day'])),
      rating: _toInt(json['rating']),
      services: _toStringValue(json['services']),
      facilities: _parseFacilities(json['facilities']),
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

class AmenityItem {
  const AmenityItem({
    required this.id,
    required this.name,
    required this.price,
  });

  final String id;
  final String name;
  final double price;

  factory AmenityItem.fromJson(Map<String, dynamic> json) {
    return AmenityItem(
      id: _toStringValue(json['id']),
      name: _toStringValue(json['name']),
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
    required this.profileImage,
  });

  final String name;
  final String city;
  final String region;
  final String street;
  final int rating;
  final String contactPerson;
  final String phone;
  final String email;
  final String profileImage;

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
      'profile_image': profileImage,
    };
  }

  Map<String, String> toMultipartFields() {
    return <String, String>{
      'name': name,
      'city': city,
      'region': region,
      'street': street,
      'rating': rating.toString(),
      'contact_person': contactPerson,
      'phone': phone,
      'email': email,
      'profile_image': profileImage,
    };
  }
}

class RoomPayload {
  const RoomPayload({
    required this.hotelId,
    required this.type,
    required this.count,
    required this.price,
    required this.rating,
    required this.facilities,
  });

  final String hotelId;
  final String type;
  final int count;
  final double price;
  final int rating;
  final Map<String, String> facilities;

  Map<String, dynamic> toApiBody() {
    return <String, dynamic>{
      'hotel_id': hotelId,
      'type': type,
      'count': count,
      'price': price,
      'rating': rating,
      'facilities': facilities,
    };
  }
}

class MealPayload {
  const MealPayload({
    required this.hotelId,
    required this.mealType,
    required this.category,
    required this.dishName,
    required this.price,
  });

  final String hotelId;
  final String mealType;
  final String category;
  final String dishName;
  final double price;

  Map<String, dynamic> toApiBody() {
    return <String, dynamic>{
      'hotel_id': hotelId,
      'meal_type': mealType,
      'category': category,
      'dish_name': dishName,
      'price': price,
    };
  }
}

class AmenityPayload {
  const AmenityPayload({
    required this.hotelId,
    required this.name,
    required this.price,
  });

  final String hotelId;
  final String name;
  final double price;

  Map<String, dynamic> toApiBody() {
    return <String, dynamic>{
      'hotel_id': hotelId,
      'name': name,
      'price': price,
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

  Future<List<AmenityItem>> fetchAmenitiesByHotel(String hotelId) async {
    final dynamic response = await ApiService.get('/api/amenities/hotel/$hotelId');
    final Map<String, dynamic> body = _asMap(response);
    final List<dynamic> data = (body['data'] as List<dynamic>?) ?? <dynamic>[];

    return data.whereType<Map<String, dynamic>>().map(AmenityItem.fromJson).toList();
  }

  Future<void> createHotel(
    HotelPayload payload, {
    String? profileImageFilePath,
  }) async {
    if (profileImageFilePath != null && profileImageFilePath.trim().isNotEmpty) {
      await ApiService.postMultipart(
        '/api/hotels',
        fields: payload.toMultipartFields(),
        fileFieldName: 'profileImage',
        filePath: profileImageFilePath,
      );
      return;
    }

    await ApiService.post('/api/hotels', payload.toApiBody());
  }

  Future<void> updateHotel(
    String id,
    HotelPayload payload, {
    String? profileImageFilePath,
  }) async {
    if (profileImageFilePath != null && profileImageFilePath.trim().isNotEmpty) {
      await ApiService.putMultipart(
        '/api/hotels/$id',
        fields: payload.toMultipartFields(),
        fileFieldName: 'profileImage',
        filePath: profileImageFilePath,
      );
      return;
    }

    await ApiService.put('/api/hotels/$id', payload.toApiBody());
  }

  Future<void> deleteHotel(String id) async {
    await ApiService.delete('/api/hotels/$id');
  }

  Future<void> createRoom(RoomPayload payload) async {
    await ApiService.post('/api/rooms', payload.toApiBody());
  }

  Future<void> updateRoom(String id, RoomPayload payload) async {
    await ApiService.put('/api/rooms/$id', payload.toApiBody());
  }

  Future<void> deleteRoom(String id) async {
    await ApiService.delete('/api/rooms/$id');
  }

  Future<void> createMeal(MealPayload payload) async {
    await ApiService.post('/api/meals', payload.toApiBody());
  }

  Future<void> updateMeal(String id, MealPayload payload) async {
    await ApiService.put('/api/meals/$id', payload.toApiBody());
  }

  Future<void> deleteMeal(String id) async {
    await ApiService.delete('/api/meals/$id');
  }

  Future<void> createAmenity(AmenityPayload payload) async {
    await ApiService.post('/api/amenities', payload.toApiBody());
  }

  Future<void> updateAmenity(String id, AmenityPayload payload) async {
    await ApiService.put('/api/amenities/$id', payload.toApiBody());
  }

  Future<void> deleteAmenity(String id) async {
    await ApiService.delete('/api/amenities/$id');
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

Map<String, String> _parseFacilities(dynamic value) {
  if (value is Map) {
    final Map<String, String> parsed = <String, String>{};
    for (final MapEntry<dynamic, dynamic> entry in value.entries) {
      final String key = _toStringValue(entry.key);
      final String val = _toStringValue(entry.value);
      if (key.isNotEmpty && val.isNotEmpty) {
        parsed[key] = val;
      }
    }
    return parsed;
  }

  if (value is String) {
    final String text = value.trim();
    if (text.isEmpty) {
      return <String, String>{};
    }

    final Map<String, String> parsed = <String, String>{};
    final List<String> lines = text.split(RegExp(r'\r?\n'));
    for (final String line in lines) {
      final List<String> parts = line.split(':');
      if (parts.length < 2) {
        continue;
      }
      final String key = parts.first.trim();
      final String val = parts.sublist(1).join(':').trim();
      if (key.isNotEmpty && val.isNotEmpty) {
        parsed[key] = val;
      }
    }
    return parsed;
  }

  return <String, String>{};
}
