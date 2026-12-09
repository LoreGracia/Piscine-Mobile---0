import 'package:material_ui/material_ui.dart';

import '../widgets/weather_builder.dart';
import '../models/weather.dart';

class Currently extends StatelessWidget {
  const Currently({super.key, required this.city, required this.data});

  final String city;
  final Weather? data;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisAlignment: .center,
      children: [
        const Center(child: Text('Currently')),
        Center(child: Text(city)),
        WeatherBuilder(
          data: data,
          builder: (context, weather) {
            return Padding(
              padding: const EdgeInsets.symmetric(
                vertical: 8.0,
                horizontal: 30,
              ),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 320),
                child: Text(
                  '${weather.temp}°C — ${weather.description}\n'
                  '${weather.windSpeed}',
                ),
              ),
            );
          },
        ),
      ],
    );
  }
}
