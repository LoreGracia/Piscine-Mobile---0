import 'current_weather.dart';
import 'forecast_slot.dart';
import 'daily_forecast.dart';

class WeatherBundle {
  final CurrentWeather current;
  final List<ForecastSlot> hourly;
  final List<DailyForecast> daily;

  const WeatherBundle({
    required this.current,
    required this.hourly,
    required this.daily,
  });

  factory WeatherBundle.fromJson(Map<String, dynamic> json) {
    return WeatherBundle(
      current: CurrentWeather.fromJson(json['current'] as Map<String, dynamic>),
      hourly: ForecastSlot.listFromHourly(
        json['hourly'] as Map<String, dynamic>,
      ),
      daily: DailyForecast.listFromDaily(json['daily'] as Map<String, dynamic>),
    );
  }
}
