
import 'dart:convert';

import 'package:http/http.dart' as http;

import 'auth_service.dart';

class AssistantService {
  static Future<String> askQuestion(String question) async {
    final token = await AuthService.getToken();

    if (token == null || token.isEmpty) {
      throw Exception('Please log in again to use FarmSetu Assistant.');
    }

    final uri = Uri.parse(
      '${AuthService.baseUrl}/assistant/chat',
    );

    final response = await http.post(
      uri,
      headers: {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
        'Authorization': 'Bearer $token',
      },
      body: jsonEncode({
        'question': question,
      }),
    );

    Map<String, dynamic> data = {};

    try {
      final decoded = jsonDecode(response.body);
      if (decoded is Map<String, dynamic>) {
        data = decoded;
      }
    } catch (_) {
      throw Exception('The server returned an invalid response.');
    }

    if (response.statusCode == 200) {
      return data['answer']?.toString() ??
          'Sorry, I could not generate an answer.';
    }

    if (response.statusCode == 401) {
      throw Exception('Your login session expired. Please log in again.');
    }

    throw Exception(
      data['detail']?.toString() ??
          'Unable to contact FarmSetu Assistant. Please try again.',
    );
  }
}