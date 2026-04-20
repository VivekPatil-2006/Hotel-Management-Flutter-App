import '../../../api_service.dart';
import '../models/sales_executive_agent.dart';

class SalesExecutiveAgentsService {
  const SalesExecutiveAgentsService();

  Future<List<SalesExecutiveAgent>> fetchAgents() async {
    final dynamic response = await ApiService.get('/api/agents');
    final Map<String, dynamic> body = _asMap(response);
    final List<dynamic> data = (body['data'] as List<dynamic>?) ?? <dynamic>[];

    return data
        .whereType<Map<String, dynamic>>()
        .map(SalesExecutiveAgent.fromJson)
        .toList();
  }

  Map<String, dynamic> _asMap(dynamic source) {
    if (source is Map<String, dynamic>) {
      return source;
    }
    return <String, dynamic>{};
  }
}
