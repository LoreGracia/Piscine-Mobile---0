import 'weather_code.dart';

class DailyForecast {
  final DateTime date;
  final double maxTemp;
  final double minTemp;
  final int weatherCode;

  const DailyForecast({
    required this.date,
    required this.maxTemp,
    required this.minTemp,
    required this.weatherCode,
  });

  static List<DailyForecast> listFromDaily(Map<String, dynamic> daily) {
    final times = (daily['time'] as List).cast<String>();
    final maxT = daily['temperature_2m_max'] as List;
    final minT = daily['temperature_2m_min'] as List;
    final codes = daily['weather_code'] as List;

    return List.generate(times.length, (i) {
      return DailyForecast(
        date: DateTime.parse(times[i]),
        maxTemp: (maxT[i] as num).toDouble(),
        minTemp: (minT[i] as num).toDouble(),
        weatherCode: codes[i] as int,
      );
    });
  }

  String get description => WeatherCode.description(weatherCode);
}
