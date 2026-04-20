import 'package:hotel_management_system/api_service.dart';

class BookingOption {
  const BookingOption({
    required this.id,
    required this.name,
    required this.price,
  });

  final String id;
  final String name;
  final double price;
}

class BookingItem {
  const BookingItem({
    required this.id,
    required this.code,
    required this.customer,
    required this.agent,
    required this.hotel,
    required this.agentId,
    required this.hotelId,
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
  final String agentId;
  final String hotelId;
  final String checkIn;
  final String checkOut;
  final String status;
  final int adults;
  final int kids;
  final List<String> rooms;
  final List<String> meals;
  final String remarks;
  final double totalRoomCost;
  final double totalMealCost;
  final double grandTotal;
}

class CreateBookingPayload {
  const CreateBookingPayload({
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
  final String remarks;

  Map<String, dynamic> toApiBody() {
    final int guestCount = adults + kids;

    return <String, dynamic>{
      'booking': <String, dynamic>{
        'customer_name': customer,
        'agent_id': agentId.isEmpty ? null : agentId,
        'hotel_id': hotelId,
        'check_in': checkIn,
        'check_out': checkOut,
        'status': status,
        'adults': adults,
        'kids': kids,
        'remarks': remarks,
      },
      'rooms': roomIds
          .map((String roomId) => <String, dynamic>{
                'room_id': roomId,
                'quantity': 1,
              })
          .toList(),
      'meals': mealIds
          .map((String mealId) => <String, dynamic>{
                'meal_id': mealId,
                'quantity': guestCount > 0 ? guestCount : 1,
              })
          .toList(),
    };
  }
}

class BookingsService {
  const BookingsService();

  Future<List<Map<String, String>>> fetchAgents() async {
    final dynamic response = await ApiService.get('/api/agents');
    final Map<String, dynamic> body = _asMap(response);
    final List<dynamic> data = (body['data'] as List<dynamic>?) ?? <dynamic>[];

    return data.whereType<Map<String, dynamic>>().map((Map<String, dynamic> row) {
      return <String, String>{
        'id': '${row['id'] ?? ''}',
        'name': (row['agency'] as String?) ??
            (row['agency_name'] as String?) ??
            (row['agent_name'] as String?) ??
            'Agent ${row['id'] ?? ''}',
      };
    }).toList();
  }

  Future<List<Map<String, String>>> fetchHotels() async {
    final dynamic response = await ApiService.get('/api/hotels');
    final Map<String, dynamic> body = _asMap(response);
    final List<dynamic> data = (body['data'] as List<dynamic>?) ?? <dynamic>[];

    return data.whereType<Map<String, dynamic>>().map((Map<String, dynamic> row) {
      return <String, String>{
        'id': '${row['id'] ?? ''}',
        'name': (row['name'] as String?) ??
            (row['hotel_name'] as String?) ??
            'Hotel ${row['id'] ?? ''}',
      };
    }).toList();
  }

  Future<List<BookingOption>> fetchRoomsByHotel(String hotelId) async {
    final dynamic response = await ApiService.get('/api/rooms/hotel/$hotelId');
    final Map<String, dynamic> body = _asMap(response);
    final List<dynamic> data = (body['data'] as List<dynamic>?) ?? <dynamic>[];

    return data
        .whereType<Map<String, dynamic>>()
        .map((Map<String, dynamic> row) => BookingOption(
              id: '${row['id'] ?? ''}',
              name: (row['room_type'] as String?) ??
                  (row['type'] as String?) ??
                  'Room ${row['id'] ?? ''}',
              price: _asDouble(row['price_per_day'] ?? row['price']),
            ))
        .toList();
  }

  Future<List<BookingOption>> fetchMealsByHotel(String hotelId) async {
    final dynamic response = await ApiService.get('/api/meals/hotel/$hotelId');
    final Map<String, dynamic> body = _asMap(response);
    final List<dynamic> data = (body['data'] as List<dynamic>?) ?? <dynamic>[];

    return data
        .whereType<Map<String, dynamic>>()
        .map((Map<String, dynamic> row) => BookingOption(
              id: '${row['id'] ?? ''}',
              name: (row['dish_name'] as String?) ??
                  (row['meal_type'] as String?) ??
                  'Meal ${row['id'] ?? ''}',
              price: _asDouble(row['price']),
            ))
        .toList();
  }

  Future<List<BookingItem>> fetchBookings({
    required List<Map<String, String>> agents,
  }) async {
    final dynamic response = await ApiService.get('/api/bookings');
    final Map<String, dynamic> body = _asMap(response);
    final List<dynamic> data = (body['data'] as List<dynamic>?) ?? <dynamic>[];

    return data
        .whereType<Map<String, dynamic>>()
        .map((Map<String, dynamic> row) => _mapBooking(row, agents))
        .toList();
  }

  Future<void> createBooking(CreateBookingPayload payload) async {
    await ApiService.post('/api/bookings', payload.toApiBody());
  }

  Future<void> updateStatus({
    required String bookingId,
    required String status,
  }) async {
    await ApiService.patch(
      '/api/bookings/$bookingId/status',
      <String, dynamic>{'status': status},
    );
  }

  Future<void> deleteBooking(String bookingId) async {
    await ApiService.delete('/api/bookings/$bookingId');
  }

  BookingItem _mapBooking(Map<String, dynamic> row, List<Map<String, String>> agents) {
    final List<dynamic> bookingRooms = (row['booking_rooms'] as List<dynamic>?) ??
        <dynamic>[];
    final List<dynamic> bookingMeals = (row['booking_meals'] as List<dynamic>?) ??
        <dynamic>[];

    final double roomSubtotal = row['room_subtotal'] != null
        ? _asDouble(row['room_subtotal'])
        : bookingRooms.fold<double>(0, (double sum, dynamic room) {
            if (room is! Map<String, dynamic>) {
              return sum;
            }
            if (room['subtotal'] != null) {
              return sum + _asDouble(room['subtotal']);
            }

            final double unitPrice = _asDouble(
              room['price_per_day'] ??
                  (room['hotel_rooms'] is Map<String, dynamic>
                      ? (room['hotel_rooms'] as Map<String, dynamic>)['price_per_day'] ??
                          (room['hotel_rooms'] as Map<String, dynamic>)['price']
                      : null),
            );
            final int quantity = _asInt(room['quantity'], fallback: 1);
            final int totalDays = _asInt(room['total_days'], fallback: 1);
            return sum + (unitPrice * quantity * totalDays);
          });

    final double mealSubtotal = row['meal_subtotal'] != null
        ? _asDouble(row['meal_subtotal'])
        : bookingMeals.fold<double>(0, (double sum, dynamic meal) {
            if (meal is! Map<String, dynamic>) {
              return sum;
            }
            if (meal['total'] != null || meal['subtotal'] != null) {
              return sum + _asDouble(meal['total'] ?? meal['subtotal']);
            }

            final Map<String, dynamic>? mealMeta =
                meal['hotel_meals'] as Map<String, dynamic>?;
            final double unitPrice = _asDouble(mealMeta?['price']);
            final int quantity = _asInt(meal['quantity'], fallback: 1);
            return sum + (unitPrice * quantity);
          });

    final double grandTotal = row['total_amount'] != null
        ? _asDouble(row['total_amount'])
        : roomSubtotal + mealSubtotal;

    return BookingItem(
      id: '${row['id'] ?? ''}',
      code: (row['booking_code'] as String?) ?? 'BK-${row['id'] ?? ''}',
      customer: (row['customer_name'] as String?) ?? '',
      agent: _getAgentName(row, agents),
      hotel: _getHotelName(row),
      agentId: '${row['agent_id'] ?? ''}',
      hotelId: '${row['hotel_id'] ?? ''}',
      checkIn: (row['check_in'] as String?) ?? '',
      checkOut: (row['check_out'] as String?) ?? '',
      status: (row['status'] as String?) ??
          (row['booking_status'] as String?) ??
          'Pending',
      adults: _asInt(row['adults']),
      kids: _asInt(row['kids']),
      rooms: bookingRooms.map<String>((dynamic room) {
        if (room is! Map<String, dynamic>) {
          return '-';
        }
        final Map<String, dynamic>? hotelRooms =
            room['hotel_rooms'] as Map<String, dynamic>?;
        return (hotelRooms?['room_type'] as String?) ??
            (hotelRooms?['type'] as String?) ??
            'Room #${room['room_id'] ?? '-'}';
      }).toList(),
      meals: bookingMeals.map<String>((dynamic meal) {
        if (meal is! Map<String, dynamic>) {
          return '-';
        }
        final Map<String, dynamic>? hotelMeals =
            meal['hotel_meals'] as Map<String, dynamic>?;
        return (hotelMeals?['dish_name'] as String?) ??
            (hotelMeals?['meal_type'] as String?) ??
            'Meal #${meal['meal_id'] ?? '-'}';
      }).toList(),
      remarks: (row['remarks'] as String?) ?? '',
      totalRoomCost: roomSubtotal,
      totalMealCost: mealSubtotal,
      grandTotal: grandTotal,
    );
  }

  String _getHotelName(Map<String, dynamic> row) {
    final Map<String, dynamic>? hotel = row['hotels'] as Map<String, dynamic>?;
    return (hotel?['name'] as String?) ??
        (hotel?['hotel_name'] as String?) ??
        '-';
  }

  String _getAgentName(Map<String, dynamic> row, List<Map<String, String>> agents) {
    final dynamic relation = row['agents'];
    if (relation is List && relation.isNotEmpty && relation.first is Map<String, dynamic>) {
      final Map<String, dynamic> first = relation.first as Map<String, dynamic>;
      return (first['agency'] as String?) ??
        (first['agency_name'] as String?) ??
        (first['agent_name'] as String?) ??
        '-';
    }

    if (relation is Map<String, dynamic>) {
      return (relation['agency'] as String?) ??
        (relation['agency_name'] as String?) ??
        (relation['agent_name'] as String?) ??
        '-';
    }

    final String agentId = '${row['agent_id'] ?? ''}';
    final Map<String, String> fallback = agents.firstWhere(
      (Map<String, String> item) => item['id'] == agentId,
      orElse: () => <String, String>{},
    );

    return fallback['name'] ?? '-';
  }

  Map<String, dynamic> _asMap(dynamic source) {
    if (source is Map<String, dynamic>) {
      return source;
    }

    return <String, dynamic>{};
  }

  int _asInt(dynamic value, {int fallback = 0}) {
    if (value is int) {
      return value;
    }

    if (value is num) {
      return value.toInt();
    }

    final int? parsed = int.tryParse('$value');
    return parsed ?? fallback;
  }

  double _asDouble(dynamic value) {
    if (value is double) {
      return value;
    }

    if (value is num) {
      return value.toDouble();
    }

    final double? parsed = double.tryParse('$value');
    return parsed ?? 0;
  }
}
