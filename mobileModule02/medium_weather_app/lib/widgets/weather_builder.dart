import 'package:material_ui/material_ui.dart';

class WeatherBuilder<T> extends StatelessWidget {
  const WeatherBuilder({
    super.key,
    required this.data,
    required this.builder,
    this.fallback = const SizedBox.shrink(),
    this.emptyFallback = false,
  });

  final T? data;
  final Widget Function(BuildContext context, T weather) builder;
  final Widget fallback;
  final bool emptyFallback;

  @override
  Widget build(BuildContext context) {
    final weather = data;
    if (weather == null) return fallback;
    if (emptyFallback && weather is Iterable && weather.isEmpty) {
      return fallback;
    }
    return builder(context, weather);
  }
}
