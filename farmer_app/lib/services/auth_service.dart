
import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:http/http.dart' as http;

class AuthService {
  // Local development URL for Flutter Web running in Chrome.
  static const String baseUrl = 'http://127.0.0.1:8000';

  static const FlutterSecureStorage _storage =
      FlutterSecureStorage();

  static const String _tokenKey = 'farmsetu_access_token';

  // --------------------------------------------------
  // LOGIN
  // --------------------------------------------------

  static Future<Map<String, dynamic>> login({
    required String mobile,
    required String password,
  }) async {
    final response = await http
        .post(
          Uri.parse('$baseUrl/auth/login'),
          headers: {
            'Content-Type': 'application/json',
          },
          body: jsonEncode({
            'mobile': mobile.trim(),
            'password': password,
          }),
        )
        .timeout(const Duration(seconds: 20));

    final data = _decodeResponse(response);

    if (response.statusCode != 200) {
      throw Exception(
        data['detail']?.toString() ?? 'Login failed.',
      );
    }

    final token = data['access_token']?.toString();

    if (token == null || token.isEmpty) {
      throw Exception('Server did not return an access token.');
    }

    // Store JWT securely.
    await _storage.write(
      key: _tokenKey,
      value: token,
    );

    return data;
  }

  // --------------------------------------------------
  // GET SAVED TOKEN
  // --------------------------------------------------

  static Future<String?> getToken() async {
    return await _storage.read(key: _tokenKey);
  }

  // --------------------------------------------------
  // GET LOGGED-IN FARMER PROFILE
  // --------------------------------------------------

  static Future<Map<String, dynamic>> getProfile() async {
    final token = await getToken();

    if (token == null || token.isEmpty) {
      throw Exception('Please log in again.');
    }

    final response = await http
        .get(
          Uri.parse('$baseUrl/farmers/me'),
          headers: {
            'Authorization': 'Bearer $token',
            'Content-Type': 'application/json',
          },
        )
        .timeout(const Duration(seconds: 20));

    final data = _decodeResponse(response);

    if (response.statusCode == 401) {
      await logout();
      throw Exception('Session expired. Please log in again.');
    }

    if (response.statusCode != 200) {
      throw Exception(
        data['detail']?.toString() ??
            'Unable to load farmer profile.',
      );
    }

    final farmer = data['farmer'];

    if (farmer is! Map) {
      throw Exception('Invalid farmer profile received.');
    }

    return Map<String, dynamic>.from(farmer);
  }

  // --------------------------------------------------
  // UPDATE FARMER PROFILE
  // --------------------------------------------------

  static Future<Map<String, dynamic>> updateProfile({
    required String fullName,
    required String? email,
    required String village,
    required String district,
  }) async {
    final token = await getToken();

    if (token == null || token.isEmpty) {
      throw Exception('Please log in again.');
    }

    final response = await http
        .patch(
          Uri.parse('$baseUrl/farmers/me'),
          headers: {
            'Authorization': 'Bearer $token',
            'Content-Type': 'application/json',
          },
          body: jsonEncode({
            'full_name': fullName.trim(),
            'email': email?.trim().isEmpty == true
                ? null
                : email?.trim(),
            'village': village.trim(),
            'district': district.trim(),
          }),
        )
        .timeout(const Duration(seconds: 20));

    final data = _decodeResponse(response);

    if (response.statusCode == 401) {
      await logout();
      throw Exception('Session expired. Please log in again.');
    }

    if (response.statusCode != 200) {
      throw Exception(
        data['detail']?.toString() ??
            'Unable to update profile.',
      );
    }

    final farmer = data['farmer'];

    if (farmer is! Map) {
      throw Exception('Invalid profile response received.');
    }

    return Map<String, dynamic>.from(farmer);
  }

  // --------------------------------------------------
  // LOGOUT
  // --------------------------------------------------

  static Future<void> logout() async {
    await _storage.delete(key: _tokenKey);
  }

  // --------------------------------------------------
  // RESPONSE DECODER
  // --------------------------------------------------

  static Map<String, dynamic> _decodeResponse(
    http.Response response,
  ) {
    try {
      final decoded = jsonDecode(response.body);

      if (decoded is Map<String, dynamic>) {
        return decoded;
      }

      return {};
    } catch (_) {
      return {};
    }
  }
}