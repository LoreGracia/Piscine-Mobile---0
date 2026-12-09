class ForecastSlot {
  final DateTime dateTime;
  final double temp;
  final double feelsLike;
  final String description;
  final String icon;
  final double windSpeed; // m/s
  final double pop; // probabilidad de precipitación 0..1

  const ForecastSlot({
    required this.dateTime,
    required this.temp,
    required this.feelsLike,
    required this.description,
    required this.icon,
    required this.windSpeed,
    required this.pop,
  });

  factory ForecastSlot.fromJson(Map<String, dynamic> json) {
    final main = json['main'] as Map<String, dynamic>;
    final weather = (json['weather'] as List).first as Map<String, dynamic>;
    final wind = json['wind'] as Map<String, dynamic>;
    return ForecastSlot(
      dateTime: DateTime.parse(
        (json['dt_txt'] as String).replaceFirst(' ', 'T'),
      ),
      temp: (main['temp'] as num).toDouble(),
      feelsLike: (main['feels_like'] as num).toDouble(),
      description: weather['description'] as String,
      icon: weather['icon'] as String,
      windSpeed: (wind['speed'] as num).toDouble(),
      pop: ((json['pop'] as num?) ?? 0).toDouble(),
    );
  }

  double get windSpeedKmh => windSpeed * 3.6;

  String get hourLabel => '${dateTime.hour.toString().padLeft(2, '0')}:00';
}
