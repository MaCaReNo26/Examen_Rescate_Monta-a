import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/rescue_models.dart';

class WeatherService {
  Future<WeatherInfo> fetchWeather({
    required double latitude,
    required double longitude,
  }) async {
    final uri = Uri.parse(
      'https://api.open-meteo.com/v1/forecast'
      '?latitude=${latitude.toStringAsFixed(4)}'
      '&longitude=${longitude.toStringAsFixed(4)}'
      '&current=temperature_2m,wind_speed_10m',
    );

    final response = await http.get(uri).timeout(const Duration(seconds: 10));
    if (response.statusCode != 200) {
      throw Exception('No se pudo obtener el clima en esa ubicación');
    }

    final decoded = jsonDecode(response.body);
    if (decoded is! Map<String, dynamic> || decoded['current'] == null) {
      throw Exception('No se pudo obtener el clima en esa ubicación');
    }

    return WeatherInfo.fromJson(decoded);
  }
}