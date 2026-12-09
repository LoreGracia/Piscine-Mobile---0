// widgets/weather_builder.dart
import 'package:material_ui/material_ui.dart';

import '../models/weather.dart';

class WeatherBuilder extends StatelessWidget {
  const WeatherBuilder({
    super.key,
    required this.data,
    required this.builder,
    this.fallback = const SizedBox.shrink(),
  });

  final Weather? data;
  final Widget Function(BuildContext context, Weather weather) builder;
  final Widget fallback;

  @override
  Widget build(BuildContext context) {
    final weather = data;
    if (weather == null) return fallback;
    return builder(context, weather);
  }
}
