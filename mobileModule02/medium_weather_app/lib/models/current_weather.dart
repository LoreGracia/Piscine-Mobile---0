class CurrentWeather {
  final double temp;
  final double feelsLike;
  final String description;
  final String icon;
  final int humidity;
  final double windSpeed;

  const CurrentWeather({
    required this.temp,
    required this.feelsLike,
    required this.description,
    required this.icon,
    required this.humidity,
    required this.windSpeed,
  });

  factory CurrentWeather.fromJson(Map<String, dynamic> json) {
    final main = json['main'] as Map<String, dynamic>;
    final weatherList = json['weather'] as List<dynamic>;
    final first = weatherList.first as Map<String, dynamic>;
    final wind = json['wind'] as Map<String, dynamic>;

    return CurrentWeather(
      temp: (main['temp'] as num).toDouble(),
      feelsLike: (main['feels_like'] as num).toDouble(),
      description: first['description'] as String,
      icon: first['icon'] as String,
      humidity: main['humidity'] as int,
      windSpeed: (wind['speed'] as num).toDouble(),
    );
  }
  double get windSpeedKmh => windSpeed * 3.6;
}
