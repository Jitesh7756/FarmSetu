
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'auth_service.dart';

class MarketplaceService {
  static const String _baseUrl = AuthService.baseUrl;

  static Future<Map<String, String>> _headers() async {
    final token = await AuthService.getToken();

    if (token == null || token.isEmpty) {
      throw Exception('Please log in again.');
    }

    return {
      'Authorization': 'Bearer $token',
      'Content-Type': 'application/json',
    };
  }

  static Map<String, dynamic> _decode(http.Response response) {
    try {
      final data = jsonDecode(response.body);
      if (data is Map<String, dynamic>) return data;
    } catch (_) {}
    return {};
  }

  static Future<List<dynamic>> getProducts({
    String search = '',
    String category = 'All',
  }) async {
    final headers = await _headers();
    final uri = Uri.parse('$_baseUrl/marketplace/products').replace(
      queryParameters: {
        if (search.trim().isNotEmpty) 'search': search.trim(),
        if (category != 'All') 'category': category,
      },
    );

    final response = await http.get(uri, headers: headers)
        .timeout(const Duration(seconds: 20));

    final data = _decode(response);

    if (response.statusCode != 200) {
      throw Exception(data['detail'] ?? 'Unable to load products.');
    }

    return data['products'] as List<dynamic>? ?? [];
  }

  static Future<void> createProduct({
    required String title,
    required String category,
    required String description,
    required double price,
    required String unit,
    required int quantity,
    required String location,
  }) async {
    final headers = await _headers();

    final response = await http.post(
      Uri.parse('$_baseUrl/marketplace/products'),
      headers: headers,
      body: jsonEncode({
        'title': title,
        'category': category,
        'description': description,
        'price': price,
        'unit': unit,
        'quantity': quantity,
        'location': location,
      }),
    ).timeout(const Duration(seconds: 20));

    final data = _decode(response);

    if (response.statusCode != 201) {
      throw Exception(data['detail'] ?? 'Unable to list product.');
    }
  }

  static Future<List<dynamic>> getMyListings() async {
    final headers = await _headers();
    final response = await http.get(
      Uri.parse('$_baseUrl/marketplace/my-listings'),
      headers: headers,
    ).timeout(const Duration(seconds: 20));

    final data = _decode(response);

    if (response.statusCode != 200) {
      throw Exception(data['detail'] ?? 'Unable to load your listings.');
    }

    return data['products'] as List<dynamic>? ?? [];
  }

  static Future<void> updateAvailability(
    int productId,
    bool isActive,
  ) async {
    final headers = await _headers();
    final uri = Uri.parse(
      '$_baseUrl/marketplace/products/$productId/availability',
    ).replace(queryParameters: {'is_active': '$isActive'});

    final response = await http.patch(uri, headers: headers)
        .timeout(const Duration(seconds: 20));

    if (response.statusCode != 200) {
      final data = _decode(response);
      throw Exception(data['detail'] ?? 'Unable to update listing.');
    }
  }

  static Future<void> placeOrder({
    required int productId,
    required int quantity,
  }) async {
    final headers = await _headers();
    final response = await http.post(
      Uri.parse('$_baseUrl/marketplace/orders'),
      headers: headers,
      body: jsonEncode({
        'product_id': productId,
        'quantity': quantity,
      }),
    ).timeout(const Duration(seconds: 20));

    final data = _decode(response);

    if (response.statusCode != 201) {
      throw Exception(data['detail'] ?? 'Unable to place order.');
    }
  }

  static Future<List<dynamic>> getMyOrders() async {
    final headers = await _headers();
    final response = await http.get(
      Uri.parse('$_baseUrl/marketplace/my-orders'),
      headers: headers,
    ).timeout(const Duration(seconds: 20));

    final data = _decode(response);

    if (response.statusCode != 200) {
      throw Exception(data['detail'] ?? 'Unable to load your orders.');
    }

    return data['orders'] as List<dynamic>? ?? [];
  }
}
