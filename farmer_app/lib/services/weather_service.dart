
import 'dart:convert';

import 'package:http/http.dart' as http;

class WeatherService {
  static const String _geocodingUrl =
      'https://geocoding-api.open-meteo.com/v1/search';

  static const String _forecastUrl =
      'https://api.open-meteo.com/v1/forecast';

  static Future<Map<String, dynamic>> getWeather({
    required String village,
    required String district,
  }) async {
    if (village.trim().isEmpty && district.trim().isEmpty) {
      throw Exception(
        'Please add your village and district in your farmer profile.',
      );
    }

    final searchName = [
      village.trim(),
      district.trim(),
      'Maharashtra',
      'India',
    ].where((part) => part.isNotEmpty).join(', ');

    final geocodingUri = Uri.parse(_geocodingUrl).replace(
      queryParameters: {
        'name': searchName,
        'count': '1',
        'language': 'en',
        'format': 'json',
      },
    );

    final locationResponse = await http.get(geocodingUri).timeout(
      const Duration(seconds: 20),
    );

    if (locationResponse.statusCode != 200) {
      throw Exception('Unable to find your location.');
    }

    final locationData = jsonDecode(locationResponse.body);

    final locations = locationData['results'];

    if (locations is! List || locations.isEmpty) {
      throw Exception(
        'Location not found. Please check your village and district '
        'in your farmer profile.',
      );
    }

    final location = locations.first;

    final latitude = location['latitude'];
    final longitude = location['longitude'];

    if (latitude is! num || longitude is! num) {
      throw Exception('Invalid location coordinates received.');
    }

    final forecastUri = Uri.parse(_forecastUrl).replace(
      queryParameters: {
        'latitude': latitude.toString(),
        'longitude': longitude.toString(),
        'current':
            'temperature_2m,relative_humidity_2m,apparent_temperature,'
            'precipitation,weather_code,wind_speed_10m',
        'daily':
            'weather_code,temperature_2m_max,temperature_2m_min,'
            'precipitation_probability_max,precipitation_sum',
        'timezone': 'auto',
        'forecast_days': '5',
      },
    );

    final forecastResponse = await http.get(forecastUri).timeout(
      const Duration(seconds: 20),
    );

    if (forecastResponse.statusCode != 200) {
      throw Exception('Unable to retrieve weather information.');
    }

    final forecastData = jsonDecode(forecastResponse.body);

    if (forecastData is! Map<String, dynamic> ||
        forecastData['current'] == null ||
        forecastData['daily'] == null) {
      throw Exception('Weather information is unavailable.');
    }

    return {
      'location': location['name']?.toString() ?? searchName,
      'district': location['admin1']?.toString() ?? district,
      'country': location['country']?.toString() ?? 'India',
      'current': forecastData['current'],
      'daily': forecastData['daily'],
      'timezone': forecastData['timezone']?.toString() ?? '',
    };
  }

  static String weatherDescription(dynamic code) {
    final value = code is num ? code.toInt() : -1;

    switch (value) {
      case 0:
        return 'Clear sky';
      case 1:
        return 'Mainly clear';
      case 2:
        return 'Partly cloudy';
      case 3:
        return 'Overcast';
      case 45:
      case 48:
        return 'Foggy conditions';
      case 51:
      case 53:
      case 55:
        return 'Light to moderate drizzle';
      case 56:
      case 57:
        return 'Freezing drizzle';
      case 61:
      case 63:
      case 65:
        return 'Rain';
      case 66:
      case 67:
        return 'Freezing rain';
      case 71:
      case 73:
      case 75:
        return 'Snowfall';
      case 77:
        return 'Snow grains';
      case 80:
      case 81:
      case 82:
        return 'Rain showers';
      case 85:
      case 86:
        return 'Snow showers';
      case 95:
        return 'Thunderstorm';
      case 96:
      case 99:
        return 'Thunderstorm with hail';
      default:
        return 'Weather conditions unavailable';
    }
  }
}
