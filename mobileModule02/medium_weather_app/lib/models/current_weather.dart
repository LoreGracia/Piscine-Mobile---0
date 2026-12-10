import 'weather_code.dart';

class CurrentWeather {
  final double temp;
  final double feelsLike;
  final int humidity;
  final int weatherCode;
  final double windSpeed; // km/h

  const CurrentWeather({
    required this.temp,
    required this.feelsLike,
    required this.humidity,
    required this.weatherCode,
    required this.windSpeed,
  });

  factory CurrentWeather.fromJson(Map<String, dynamic> json) {
    return CurrentWeather(
      temp: (json['temperature_2m'] as num).toDouble(),
      feelsLike: (json['apparent_temperature'] as num).toDouble(),
      humidity: json['relative_humidity_2m'] as int,
      weatherCode: json['weather_code'] as int,
      windSpeed: (json['wind_speed_10m'] as num).toDouble(),
    );
  }

  String get description => WeatherCode.description(weatherCode);
}
