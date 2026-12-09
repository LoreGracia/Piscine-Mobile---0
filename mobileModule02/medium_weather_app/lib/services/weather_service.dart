import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/city.dart';
import '../models/current_weather.dart';
import '../models/forecast_slot.dart';

class WeatherService {
  final String apiKey;
  final http.Client _client;

  WeatherService({required this.apiKey, http.Client? client})
    : _client = client ?? http.Client();
  Future<List<City>> searchCities(String query) async {
    if (apiKey.isEmpty) {
      throw Exception('API key not configured. Restart with --dart-define.');
    }
    if (query.isEmpty) return [];
    if (query.length > 100) {
      throw Exception('Search term is too long.');
    }

    final uri = Uri.https('api.openweathermap.org', '/geo/1.0/direct', {
      'q': query,
      'limit': '5',
      'appid': apiKey,
    });

    final response = await http.get(uri);
    if (response.statusCode != 200) {
      throw Exception('Geocoding failed (${response.statusCode})');
    }

    final List<dynamic> data = jsonDecode(response.body);
    return data.map((e) => City.fromJson(e as Map<String, dynamic>)).toList();
  }

  Future<City> reverseGeocode(double lat, double lon) async {
    if (apiKey.isEmpty) {
      throw Exception(
        'OWM_API_KEY not set. Run with --dart-define=OWM_API_KEY=...',
      );
    }

    final uri = Uri.parse(
      'https://api.openweathermap.org/geo/1.0/reverse'
      '?lat=$lat&lon=$lon&limit=1&appid=$apiKey',
    );

    final response = await http.get(uri);
    if (response.statusCode != 200) {
      throw Exception('Geocoding failed (${response.statusCode})');
    }

    final list = jsonDecode(response.body) as List<dynamic>;
    if (list.isEmpty) {
      throw Exception('Could not resolve a name for your location.');
    }
    return City.fromJson(list.first as Map<String, dynamic>);
  }

  Future<CurrentWeather> getCurrentWeather(double lat, double lon) async {
    final uri = Uri.parse(
      'https://api.openweathermap.org/data/2.5/weather'
      '?lat=$lat&lon=$lon&appid=$apiKey&units=metric&lang=es',
    );
    try {
      final res = await _client.get(uri).timeout(const Duration(seconds: 10));
      if (res.statusCode != 200) {
        throw Exception('Weather request failed (${res.statusCode})');
      }
      return CurrentWeather.fromJson(
        jsonDecode(res.body) as Map<String, dynamic>,
      );
    } on TimeoutException {
      throw Exception('Request timed out. Check your connection.');
    } on http.ClientException {
      throw Exception('Connection failed. Check your internet.');
    }
  }

  Future<List<ForecastSlot>> getForecast(double lat, double lon) async {
    final uri = Uri.https('api.openweathermap.org', '/data/2.5/forecast', {
      'lat': '$lat',
      'lon': '$lon',
      'appid': apiKey,
      'units': 'metric',
      'lang': 'es',
    });
    try {
      final res = await _client.get(uri).timeout(const Duration(seconds: 10));
      if (res.statusCode != 200) {
        throw Exception('Forecast request failed (${res.statusCode})');
      }
      final json = jsonDecode(res.body) as Map<String, dynamic>;
      final list = json['list'] as List<dynamic>;
      return list
          .map((e) => ForecastSlot.fromJson(e as Map<String, dynamic>))
          .toList();
    } on TimeoutException {
      throw Exception('Request timed out. Check your connection.');
    } on http.ClientException {
      throw Exception('Connection failed. Check your internet.');
    }
  }

  void dispose() => _client.close();
}
