import 'dart:convert';

import 'package:http/http.dart' as http;

class WeatherService {
  WeatherService({http.Client? client}) : _client = client ?? http.Client();

  final http.Client _client;

  Future<WeatherForecast> fetchForecast(String city) async {
    final trimmedCity = city.trim();
    if (trimmedCity.isEmpty) {
      throw WeatherException('Merci de saisir une ville');
    }

    final geoUri = Uri.parse(
      'https://geocoding-api.open-meteo.com/v1/search?name=${Uri.encodeComponent(trimmedCity)}&count=1&language=fr&format=json',
    );
    final geoResponse = await _client.get(geoUri);
    _ensureSuccess(geoResponse);
    final geoData = jsonDecode(geoResponse.body) as Map<String, dynamic>;
    final results = geoData['results'] as List<dynamic>?;
    if (results == null || results.isEmpty) {
      throw WeatherException('Ville introuvable');
    }
    final location = results.first as Map<String, dynamic>;
    final resolvedName = '${location['name']}, ${location['country']}';
    final latitude = location['latitude'] as num;
    final longitude = location['longitude'] as num;

    final weatherUri = Uri.parse(
      'https://api.open-meteo.com/v1/forecast?latitude=$latitude&longitude=$longitude&current=temperature_2m,apparent_temperature,relative_humidity_2m&daily=temperature_2m_max,temperature_2m_min&forecast_days=1&timezone=auto',
    );
    final weatherResponse = await _client.get(weatherUri);
    _ensureSuccess(weatherResponse);
    final weatherData = jsonDecode(weatherResponse.body) as Map<String, dynamic>;

    final current = weatherData['current'] as Map<String, dynamic>? ?? {};
    final daily = (weatherData['daily'] as Map<String, dynamic>?) ?? {};
    final minTemps = daily['temperature_2m_min'] as List<dynamic>?;
    final maxTemps = daily['temperature_2m_max'] as List<dynamic>?;

    return WeatherForecast(
      city: resolvedName,
      temperature: (current['temperature_2m'] as num?)?.toDouble() ?? 0,
      feelsLike: (current['apparent_temperature'] as num?)?.toDouble() ?? 0,
      humidity: (current['relative_humidity_2m'] as num?)?.toDouble() ?? 0,
      minTemp: (minTemps != null && minTemps.isNotEmpty ? (minTemps.first as num?)?.toDouble() : null) ?? 0,
      maxTemp: (maxTemps != null && maxTemps.isNotEmpty ? (maxTemps.first as num?)?.toDouble() : null) ?? 0,
      updatedAt: DateTime.tryParse(current['time'] as String? ?? '') ?? DateTime.now(),
    );
  }

  void _ensureSuccess(http.Response response) {
    if (response.statusCode >= 200 && response.statusCode < 300) return;
    throw WeatherException('Erreur météo (${response.statusCode})');
  }
}

class WeatherForecast {
  WeatherForecast({
    required this.city,
    required this.temperature,
    required this.feelsLike,
    required this.humidity,
    required this.minTemp,
    required this.maxTemp,
    required this.updatedAt,
  });

  final String city;
  final double temperature;
  final double feelsLike;
  final double humidity;
  final double minTemp;
  final double maxTemp;
  final DateTime updatedAt;
}

class WeatherException implements Exception {
  WeatherException(this.message);
  final String message;

  @override
  String toString() => 'WeatherException: $message';
}

