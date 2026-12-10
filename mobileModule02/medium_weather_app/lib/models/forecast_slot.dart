import 'weather_code.dart';

class ForecastSlot {
  final DateTime dateTime;
  final double temp;
  final double feelsLike;
  final int weatherCode;
  final double windSpeed; // km/h
  final double pop; // 0..1

  const ForecastSlot({
    required this.dateTime,
    required this.temp,
    required this.feelsLike,
    required this.weatherCode,
    required this.windSpeed,
    required this.pop,
  });

  /// Parsea los arrays `hourly` de Open-Meteo en una lista de slots.
  static List<ForecastSlot> listFromHourly(Map<String, dynamic> hourly) {
    final times = (hourly['time'] as List).cast<String>();
    final temps = (hourly['temperature_2m'] as List);
    final feels = (hourly['apparent_temperature'] as List);
    final codes = (hourly['weather_code'] as List);
    final winds = (hourly['wind_speed_10m'] as List);
    final pops = (hourly['precipitation_probability'] as List?) ?? [];

    return List.generate(times.length, (i) {
      return ForecastSlot(
        dateTime: DateTime.parse(times[i]),
        temp: (temps[i] as num).toDouble(),
        feelsLike: (feels[i] as num).toDouble(),
        weatherCode: codes[i] as int,
        windSpeed: (winds[i] as num).toDouble(),
        pop: pops.isEmpty ? 0 : ((pops[i] as num?) ?? 0) / 100.0,
      );
    });
  }

  String get description => WeatherCode.description(weatherCode);

  String get hourLabel => '${dateTime.hour.toString().padLeft(2, '0')}:00';
}
