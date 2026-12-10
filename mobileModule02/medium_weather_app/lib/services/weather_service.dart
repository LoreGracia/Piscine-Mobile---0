import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/city.dart';
import '../models/weather_bundle.dart';

class WeatherService {
  final http.Client _client;
  WeatherService({http.Client? client}) : _client = client ?? http.Client();

  Future<WeatherBundle> getWeather(double lat, double lon) async {
    final uri = Uri.https('api.open-meteo.com', '/v1/forecast', {
      'latitude': '$lat',
      'longitude': '$lon',
      'current':
          'temperature_2m,apparent_temperature,relative_humidity_2m,'
          'weather_code,wind_speed_10m',
      'hourly':
          'temperature_2m,apparent_temperature,weather_code,'
          'wind_speed_10m,precipitation_probability',
      'daily': 'weather_code,temperature_2m_max,temperature_2m_min',
      'timezone': 'auto',
      'forecast_days': '7',
      'wind_speed_unit': 'kmh',
    });
    try {
      final res = await _client.get(uri).timeout(const Duration(seconds: 10));
      if (res.statusCode != 200) {
        throw Exception('Weather request failed (${res.statusCode})');
      }
      return WeatherBundle.fromJson(
        jsonDecode(res.body) as Map<String, dynamic>,
      );
    } on TimeoutException {
      throw Exception('Request timed out. Check your connection.');
    } on http.ClientException {
      throw Exception('Connection failed. Check your internet.');
    }
  }

  Future<List<City>> searchCities(String query) async {
    if (query.trim().isEmpty) return [];
    final uri = Uri.https('geocoding-api.open-meteo.com', '/v1/search', {
      'name': query,
      'count': '5',
      'language': 'es',
      'format': 'json',
    });
    final res = await _client.get(uri).timeout(const Duration(seconds: 10));
    if (res.statusCode != 200) {
      throw Exception('Geocoding failed (${res.statusCode})');
    }
    final json = jsonDecode(res.body) as Map<String, dynamic>;
    final results = (json['results'] as List?) ?? [];
    return results
        .map((e) => City.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<City> reverseGeocode(double lat, double lon) async {
    // BigDataCloud: gratis, sin key, pensado para uso cliente
    final uri = Uri.https(
      'api.bigdatacloud.net',
      '/data/reverse-geocode-client',
      {'latitude': '$lat', 'longitude': '$lon', 'localityLanguage': 'es'},
    );
    final res = await _client.get(uri).timeout(const Duration(seconds: 10));
    if (res.statusCode != 200) {
      throw Exception('Reverse geocoding failed (${res.statusCode})');
    }
    final json = jsonDecode(res.body) as Map<String, dynamic>;
    final city = (json['city'] as String?)?.trim().isNotEmpty == true
        ? json['city'] as String
        : (json['locality'] as String?) ?? 'Mi ubicación';
    final country = (json['countryName'] as String?) ?? '';
    return City(name: city, country: country, lat: lat, lon: lon);
  }

  void dispose() => _client.close();
}
