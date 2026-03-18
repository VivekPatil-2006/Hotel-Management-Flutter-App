import '../../../api_service.dart';

class BookingManagerLookupItem {
  const BookingManagerLookupItem({
    required this.id,
    required this.label,
  });

  final String id;
  final String label;
}

class BookingManagerOptionItem {
  const BookingManagerOptionItem({
    required this.id,
    required this.name,
    required this.price,
  });

  final String id;
  final String name;
  final int price;
}

class BookingManagerBooking {
  const BookingManagerBooking({
    required this.id,
    required this.code,
    required this.customer,
    required this.agent,
    required this.hotel,
    required this.checkIn,
    required this.checkOut,
    required this.status,
    required this.adults,
    required this.kids,
    required this.rooms,
    required this.meals,
    required this.remarks,
    required this.totalRoomCost,
    required this.totalMealCost,
    required this.grandTotal,
  });

  final String id;
  final String code;
  final String customer;
  final String agent;
  final String hotel;
  final String checkIn;
  final String checkOut;
  final String status;
  final int adults;
  final int kids;
  final List<String> rooms;
  final List<String> meals;
  final String remarks;
  final int totalRoomCost;
  final int totalMealCost;
  final int grandTotal;

  factory BookingManagerBooking.fromJson(
    Map<String, dynamic> json, {
    required String Function(dynamic agentsValue, dynamic agentId)
        agentNameResolver,
  }) {
    final List<dynamic> bookingRoomsRaw =
        (json['booking_rooms'] as List<dynamic>?) ?? <dynamic>[];
    final List<dynamic> bookingMealsRaw =
        (json['booking_meals'] as List<dynamic>?) ?? <dynamic>[];

    final List<String> rooms = bookingRoomsRaw
        .whereType<Map<String, dynamic>>()
        .map((Map<String, dynamic> row) {
      final Map<String, dynamic> room =
          (row['hotel_rooms'] as Map<String, dynamic>?) ??
              <String, dynamic>{};
      return (room['room_type'] as String?) ??
          (room['type'] as String?) ??
          'Room ${row['room_id'] ?? ''}';
    }).toList();

    final List<String> meals = bookingMealsRaw
        .whereType<Map<String, dynamic>>()
        .map((Map<String, dynamic> row) {
      final Map<String, dynamic> meal =
          (row['hotel_meals'] as Map<String, dynamic>?) ??
              <String, dynamic>{};
      return (meal['dish_name'] as String?) ??
          (meal['meal_type'] as String?) ??
          'Meal ${row['meal_id'] ?? ''}';
    }).toList();

    return BookingManagerBooking(
      id: '${json['id'] ?? ''}',
      code: (json['booking_code'] as String?) ?? 'BK-${json['id'] ?? ''}',
      customer: (json['customer_name'] as String?) ?? '',
      agent: agentNameResolver(json['agents'], json['agent_id']),
      hotel: _hotelName(json['hotels']),
      checkIn: (json['check_in'] as String?) ?? '',
      checkOut: (json['check_out'] as String?) ?? '',
      status: (json['status'] as String?) ??
          (json['booking_status'] as String?) ??
          'Pending',
      adults: _asInt(json['adults']),
      kids: _asInt(json['kids']),
      rooms: rooms,
      meals: meals,
      remarks: (json['remarks'] as String?) ?? '',
      totalRoomCost: _asInt(json['room_subtotal']),
      totalMealCost: _asInt(json['meal_subtotal']),
      grandTotal: _asInt(json['total_amount']),
    );
  }

  static String _hotelName(dynamic value) {
    if (value is Map<String, dynamic>) {
      return (value['name'] as String?) ??
          (value['hotel_name'] as String?) ??
          '-';
    }

    return '-';
  }
}

class BookingManagerCreateBookingPayload {
  const BookingManagerCreateBookingPayload({
    required this.customer,
    required this.agentId,
    required this.hotelId,
    required this.checkIn,
    required this.checkOut,
    required this.status,
    required this.adults,
    required this.kids,
    required this.roomIds,
    required this.mealIds,
    required this.amenityIds,
    required this.remarks,
  });

  final String customer;
  final String agentId;
  final String hotelId;
  final String checkIn;
  final String checkOut;
  final String status;
  final int adults;
  final int kids;
  final List<String> roomIds;
  final List<String> mealIds;
  final List<String> amenityIds;
  final String remarks;

  Map<String, dynamic> toApiBody() {
    final int guestCount = (adults + kids) <= 0 ? 1 : (adults + kids);

    return <String, dynamic>{
      'booking': <String, dynamic>{
        'customer_name': customer.trim(),
        'agent_id': agentId.trim().isEmpty ? null : agentId.trim(),
        'hotel_id': hotelId.trim(),
        'check_in': checkIn.trim(),
        'check_out': checkOut.trim(),
        'status': status,
        'adults': adults,
        'kids': kids,
        'remarks': remarks.trim(),
      },
      'rooms': roomIds
          .map((String id) => <String, dynamic>{'room_id': id, 'quantity': 1})
          .toList(),
      'meals': mealIds
          .map((String id) =>
              <String, dynamic>{'meal_id': id, 'quantity': guestCount})
          .toList(),
      'amenities': amenityIds
          .map((String id) => <String, dynamic>{'amenity_id': id})
          .toList(),
    };
  }
}

class BookingManagerBookingsService {
  const BookingManagerBookingsService();

  /* =======================================================
     BOOKINGS
     ======================================================= */
  Future<List<BookingManagerBooking>> getBookings() async {
    final List<BookingManagerLookupItem> agents = await getAgents();

    final dynamic response = await ApiService.get('/api/bookings');
    final Map<String, dynamic> body = _asMap(response);
    final List<dynamic> data = (body['data'] as List<dynamic>?) ?? <dynamic>[];

    String resolveAgent(dynamic relationAgents, dynamic agentId) {
      if (relationAgents is Map<String, dynamic>) {
        return (relationAgents['agency'] as String?) ??
            (relationAgents['agency_name'] as String?) ??
            (relationAgents['agent_name'] as String?) ??
            '-';
      }

      if (relationAgents is List && relationAgents.isNotEmpty) {
        final dynamic first = relationAgents.first;
        if (first is Map<String, dynamic>) {
          return (first['agency'] as String?) ??
              (first['agency_name'] as String?) ??
              (first['agent_name'] as String?) ??
              '-';
        }
      }

      if (agentId == null) {
        return '-';
      }

      final String id = '$agentId';
      final BookingManagerLookupItem? found = agents
          .cast<BookingManagerLookupItem?>()
          .firstWhere((BookingManagerLookupItem? item) => item?.id == id,
              orElse: () => null);

      return found?.label ?? '-';
    }

    return data.whereType<Map<String, dynamic>>().map((Map<String, dynamic> row) {
      return BookingManagerBooking.fromJson(
        row,
        agentNameResolver: resolveAgent,
      );
    }).toList();
  }

  Future<void> createBooking(BookingManagerCreateBookingPayload payload) async {
    await ApiService.post('/api/bookings', payload.toApiBody());
  }

  Future<void> updateBookingStatus({
    required String id,
    required String status,
  }) async {
    await ApiService.patch('/api/bookings/$id/status', <String, dynamic>{
      'status': status,
    });
  }

  Future<void> cancelBooking(String id) async {
    await ApiService.patch('/api/bookings/$id/cancel', <String, dynamic>{});
  }

  Future<void> deleteBooking(String id) async {
    await ApiService.delete('/api/bookings/$id');
  }

  /* =======================================================
     LOOKUPS
     ======================================================= */
  Future<List<BookingManagerLookupItem>> getAgents() async {
    final dynamic response = await ApiService.get('/api/agents');
    final Map<String, dynamic> body = _asMap(response);
    final List<dynamic> data = (body['data'] as List<dynamic>?) ?? <dynamic>[];

    return data.whereType<Map<String, dynamic>>().map((Map<String, dynamic> row) {
      return BookingManagerLookupItem(
        id: '${row['id'] ?? ''}',
        label: (row['agency'] as String?) ??
            (row['agency_name'] as String?) ??
            (row['agent_name'] as String?) ??
            'Agent ${row['id'] ?? ''}',
      );
    }).toList();
  }

  Future<List<BookingManagerLookupItem>> getHotels() async {
    final dynamic response = await ApiService.get('/api/hotels');
    final Map<String, dynamic> body = _asMap(response);
    final List<dynamic> data = (body['data'] as List<dynamic>?) ?? <dynamic>[];

    return data.whereType<Map<String, dynamic>>().map((Map<String, dynamic> row) {
      return BookingManagerLookupItem(
        id: '${row['id'] ?? ''}',
        label: (row['name'] as String?) ??
            (row['hotel_name'] as String?) ??
            'Hotel ${row['id'] ?? ''}',
      );
    }).toList();
  }

  Future<List<BookingManagerOptionItem>> getHotelRooms(String hotelId) async {
    if (hotelId.trim().isEmpty) {
      return <BookingManagerOptionItem>[];
    }

    final dynamic response = await ApiService.get('/api/rooms/hotel/$hotelId');
    final Map<String, dynamic> body = _asMap(response);
    final List<dynamic> data = (body['data'] as List<dynamic>?) ?? <dynamic>[];

    return data.whereType<Map<String, dynamic>>().map((Map<String, dynamic> row) {
      return BookingManagerOptionItem(
        id: '${row['id'] ?? ''}',
        name: (row['room_type'] as String?) ??
            (row['type'] as String?) ??
            'Room ${row['id'] ?? ''}',
        price: _asInt(row['price_per_day'] ?? row['price']),
      );
    }).toList();
  }

  Future<List<BookingManagerOptionItem>> getHotelMeals(String hotelId) async {
    if (hotelId.trim().isEmpty) {
      return <BookingManagerOptionItem>[];
    }

    final dynamic response = await ApiService.get('/api/meals/hotel/$hotelId');
    final Map<String, dynamic> body = _asMap(response);
    final List<dynamic> data = (body['data'] as List<dynamic>?) ?? <dynamic>[];

    return data.whereType<Map<String, dynamic>>().map((Map<String, dynamic> row) {
      return BookingManagerOptionItem(
        id: '${row['id'] ?? ''}',
        name: (row['dish_name'] as String?) ??
            (row['meal_type'] as String?) ??
            'Meal ${row['id'] ?? ''}',
        price: _asInt(row['price']),
      );
    }).toList();
  }

  Future<List<BookingManagerOptionItem>> getHotelAmenities(String hotelId) async {
    if (hotelId.trim().isEmpty) {
      return <BookingManagerOptionItem>[];
    }

    final dynamic response = await ApiService.get('/api/amenities/hotel/$hotelId');
    final Map<String, dynamic> body = _asMap(response);
    final List<dynamic> data = (body['data'] as List<dynamic>?) ?? <dynamic>[];

    return data.whereType<Map<String, dynamic>>().map((Map<String, dynamic> row) {
      return BookingManagerOptionItem(
        id: '${row['id'] ?? ''}',
        name: (row['name'] as String?) ?? 'Amenity ${row['id'] ?? ''}',
        price: _asInt(row['price']),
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

int _asInt(dynamic value) {
  if (value is int) {
    return value;
  }

  if (value is num) {
    return value.toInt();
  }

  return int.tryParse('$value') ?? 0;
}
