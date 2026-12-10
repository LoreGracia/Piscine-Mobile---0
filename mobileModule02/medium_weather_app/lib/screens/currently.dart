import 'package:material_ui/material_ui.dart';

import '../widgets/weather_builder.dart';
import '../models/current_weather.dart';

class Currently extends StatelessWidget {
  const Currently({super.key, required this.city, required this.data});

  final String city;
  final CurrentWeather? data;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisAlignment: .center,
      children: [
        const Padding(padding: EdgeInsets.only(top: 8), child: Text('Today')),
        Text(city),
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 16.0, horizontal: 30),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 320),
            child: WeatherBuilder(
              data: data,
              builder: (context, weather) {
                return Column(
                  children: [
                    Text(
                      '${weather.temp.toStringAsFixed(1)}°C — '
                      '${weather.description}\n',
                    ),
                    Text('${weather.windSpeed.toString()} km/h'),
                  ],
                );
              },
            ),
          ),
        ),
      ],
    );
  }
}
