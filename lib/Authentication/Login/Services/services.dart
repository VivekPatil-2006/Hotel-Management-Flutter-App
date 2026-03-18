import 'dart:convert';

import 'package:hotel_management_system/api_service.dart';

enum LoginRole { admin, bookingManager, salesExecutive }

class LoginResult {
  const LoginResult({
    required this.token,
    required this.email,
    required this.name,
    required this.role,
  });

  final String token;
  final String email;
  final String name;
  final LoginRole role;
}

class AuthService {
  const AuthService();

  Future<LoginResult> login({
    required LoginRole role,
    required String email,
    required String password,
  }) async {
    final String endpoint = switch (role) {
      LoginRole.admin => '/api/auth/admin/login',
      LoginRole.bookingManager => '/api/auth/booking-manager/login',
      LoginRole.salesExecutive => '/api/auth/sales-executive/login',
    };

    final dynamic response = await ApiService.postPublic(
      endpoint,
      <String, dynamic>{
        'email': email.trim(),
        'pass': password,
      },
    );

    final Map<String, dynamic> body = _decodeBody(response);

    if (body['success'] != true) {
      final String message = (body['message'] as String?) ?? 'Login failed';
      throw Exception(message);
    }

    final Map<String, dynamic> user =
        (body['user'] as Map<String, dynamic>?) ?? <String, dynamic>{};

    final String token = (body['token'] as String?) ?? '';
    if (token.isNotEmpty) {
      ApiService.setToken(token);
    }

    return LoginResult(
      token: token,
      email: (user['email'] as String?) ?? email.trim(),
      name: (user['name'] as String?) ?? '',
      role: role,
    );
  }

  Map<String, dynamic> _decodeBody(dynamic source) {
    if (source == null) {
      return <String, dynamic>{};
    }

    if (source is Map<String, dynamic>) {
      return source;
    }

    final String raw = source.toString().trim();
    if (raw.isEmpty) {
      return <String, dynamic>{};
    }

    final dynamic parsed = jsonDecode(raw);
    if (parsed is Map<String, dynamic>) {
      return parsed;
    }

    return <String, dynamic>{};
  }
}
