import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/weather_dto.dart';

// Serviço 2: Open-Meteo (https://open-meteo.com) — API gratuita, sem chave
// Retorna clima atual de São Paulo para contextualizar as missões
class WeatherRepository {
  static const _baseUrl = 'https://api.open-meteo.com/v1/forecast';
  static const _lat = -23.5505;
  static const _lng = -46.6333;

  Future<WeatherDto?> getCurrentWeather() async {
    try {
      final uri = Uri.parse(
        '$_baseUrl?latitude=$_lat&longitude=$_lng'
        '&current=temperature_2m,weathercode'
        '&timezone=America%2FSao_Paulo',
      );
      final response = await http.get(uri).timeout(const Duration(seconds: 10));
      if (response.statusCode == 200) {
        return WeatherDto.fromJson(jsonDecode(response.body) as Map<String, dynamic>);
      }
    } catch (_) {}
    return null;
  }
}
