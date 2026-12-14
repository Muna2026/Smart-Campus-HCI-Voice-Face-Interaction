import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/weather_info.dart';

class WeatherService {
  static const double campusLatitude = 31.094269;
  static const double campusLongitude = 29.767960;

  Future<WeatherInfo> fetchCurrentWeather() async {
    final uri = Uri.https('api.open-meteo.com', '/v1/forecast', {
      'latitude': campusLatitude.toString(),
      'longitude': campusLongitude.toString(),
      'current':
          'temperature_2m,relative_humidity_2m,wind_speed_10m,weather_code',
      'temperature_unit': 'celsius',
      'wind_speed_unit': 'kmh',
    });

    try {
      final response = await http
          .get(uri, headers: {'Accept': 'application/json'})
          .timeout(const Duration(seconds: 10));

      if (response.statusCode != 200) {
        throw Exception(
          'Weather service returned status ${response.statusCode}.',
        );
      }

      final json = jsonDecode(response.body);

      if (json is! Map<String, dynamic>) {
        throw Exception('Invalid weather response format.');
      }

      return WeatherInfo.fromJson(json);
    } on http.ClientException {
      throw Exception('Unable to connect to the weather service.');
    } on FormatException {
      throw Exception('The weather service returned invalid data.');
    }
  }
}
