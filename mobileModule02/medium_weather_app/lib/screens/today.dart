import 'package:material_ui/material_ui.dart';

import '../widgets/weather_builder.dart';
import '../models/forecast_slot.dart';

class Today extends StatelessWidget {
  const Today({super.key, required this.city, required this.data});

  final String city;
  final List<ForecastSlot>? data;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisAlignment: .center,
      children: [
        const Padding(padding: EdgeInsets.only(top: 8), child: Text('Today')),
        Text(city),
        Expanded(
          child: LayoutBuilder(
            builder: (context, constraints) {
              return SingleChildScrollView(
                child: ConstrainedBox(
                  constraints: BoxConstraints(minHeight: constraints.maxHeight),
                  child: Center(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        vertical: 8,
                        horizontal: 30,
                      ),
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 320),
                        child: WeatherBuilder(
                          data: data,
                          emptyFallback: true,
                          builder: (context, slots) => Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              for (final s in slots)
                                ListTile(
                                  dense: true,
                                  leading: Text(s.hourLabel),
                                  title: Text(
                                    '${s.temp.toStringAsFixed(0)}°C — '
                                    '${s.description}',
                                  ),
                                  trailing: Text(
                                    '${s.windSpeed.toStringAsFixed(0)} km/h',
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}
