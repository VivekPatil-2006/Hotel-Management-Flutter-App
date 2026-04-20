import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;

class ApiService {
	ApiService._();

	static const String baseUrl = 'https://hosted-hoteldesk-system.onrender.com';

	static String? _token;

	// PUBLIC
	static Future<dynamic> postPublic(
		String path,
		Map<String, dynamic> body,
	) async {
		final http.Response response = await http.post(
			Uri.parse('$baseUrl$path'),
			headers: _publicHeaders,
			body: jsonEncode(body),
		);

		_handleError(response);
		return _decodeResponse(response);
	}

	// PRIVATE
	static Future<dynamic> get(String path) async {
		final http.Response response = await http.get(
			Uri.parse('$baseUrl$path'),
			headers: _privateHeaders(),
		);

		_handleError(response);
		return _decodeResponse(response);
	}

	static Future<dynamic> post(
		String path,
		Map<String, dynamic> body,
	) async {
		final http.Response response = await http.post(
			Uri.parse('$baseUrl$path'),
			headers: _privateHeaders(),
			body: jsonEncode(body),
		);

		_handleError(response);
		return _decodeResponse(response);
	}

	static Future<dynamic> put(
		String path,
		Map<String, dynamic> body,
	) async {
		final http.Response response = await http.put(
			Uri.parse('$baseUrl$path'),
			headers: _privateHeaders(),
			body: jsonEncode(body),
		);

		_handleError(response);
		return _decodeResponse(response);
	}

	static Future<dynamic> patch(
		String path,
		Map<String, dynamic> body,
	) async {
		final http.Response response = await http.patch(
			Uri.parse('$baseUrl$path'),
			headers: _privateHeaders(),
			body: jsonEncode(body),
		);

		_handleError(response);
		return _decodeResponse(response);
	}

	static Future<dynamic> delete(String path) async {
		final http.Response response = await http.delete(
			Uri.parse('$baseUrl$path'),
			headers: _privateHeaders(),
		);

		_handleError(response);
		return _decodeResponse(response);
	}

	// AUTH
	static void setToken(String token) {
		_token = token;
	}

	static void clearToken() {
		_token = null;
	}

	static String? get token => _token;

	static Map<String, String> get _publicHeaders => <String, String>{
				'Content-Type': 'application/json',
			};

	static Map<String, String> _privateHeaders() {
		if (_token == null || _token!.isEmpty) {
			throw Exception('Authorization token is missing');
		}

		return <String, String>{
			'Content-Type': 'application/json',
			'Authorization': 'Bearer $_token',
		};
	}

	static Future<dynamic> postMultipart(
		String path, {
		required Map<String, String> fields,
		String? fileFieldName,
		String? filePath,
	}) async {
		return _sendMultipart(
			'POST',
			path,
			fields: fields,
			fileFieldName: fileFieldName,
			filePath: filePath,
		);
	}

	static Future<dynamic> putMultipart(
		String path, {
		required Map<String, String> fields,
		String? fileFieldName,
		String? filePath,
	}) async {
		return _sendMultipart(
			'PUT',
			path,
			fields: fields,
			fileFieldName: fileFieldName,
			filePath: filePath,
		);
	}

	static Future<dynamic> _sendMultipart(
		String method,
		String path, {
		required Map<String, String> fields,
		String? fileFieldName,
		String? filePath,
	}) async {
		if (_token == null || _token!.isEmpty) {
			throw Exception('Authorization token is missing');
		}

		final http.MultipartRequest request = http.MultipartRequest(
			method,
			Uri.parse('$baseUrl$path'),
		)
			..headers['Authorization'] = 'Bearer $_token'
			..fields.addAll(fields);

		if (filePath != null &&
				filePath.trim().isNotEmpty &&
				fileFieldName != null &&
				fileFieldName.trim().isNotEmpty) {
			final File file = File(filePath);
			if (await file.exists()) {
				request.files.add(
					await http.MultipartFile.fromPath(fileFieldName, filePath),
				);
			}
		}

		final http.StreamedResponse streamedResponse = await request.send();
		final http.Response response = await http.Response.fromStream(streamedResponse);

		_handleError(response);
		return _decodeResponse(response);
	}

	// ERROR HANDLING
	static void _handleError(http.Response response) {
		if (response.statusCode < 400) {
			return;
		}

		String message = 'Request failed with status ${response.statusCode}';

		try {
			final dynamic decoded = jsonDecode(response.body);
			if (decoded is Map<String, dynamic>) {
				message =
						(decoded['error'] as String?) ?? (decoded['message'] as String?) ?? message;
			}
		} catch (_) {
			if (response.body.trim().isNotEmpty) {
				message = response.body;
			}
		}

		throw Exception(message);
	}

	static dynamic _decodeResponse(http.Response response) {
		if (response.body.trim().isEmpty) {
			return <String, dynamic>{};
		}

		return jsonDecode(response.body);
	}
}
