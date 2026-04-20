import '../../../api_service.dart';
import '../models/sales_executive_hotel.dart';

class SalesExecutiveHotelsService {
  const SalesExecutiveHotelsService();

  Future<List<SalesExecutiveHotel>> fetchHotels() async {
    final dynamic response = await ApiService.get('/api/hotels');
    final Map<String, dynamic> body = _asMap(response);
    final List<dynamic> data = (body['data'] as List<dynamic>?) ?? <dynamic>[];

    return data
        .whereType<Map<String, dynamic>>()
        .map(SalesExecutiveHotel.fromJson)
        .toList();
  }

  Map<String, dynamic> _asMap(dynamic source) {
    if (source is Map<String, dynamic>) {
      return source;
    }

    return <String, dynamic>{};
  }
}
