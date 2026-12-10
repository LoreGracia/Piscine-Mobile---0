import 'package:material_ui/material_ui.dart';

import '../widgets/weather_builder.dart';
import '../models/daily_forecast.dart';

class Weekly extends StatelessWidget {
  const Weekly({super.key, required this.city, required this.data});

  final String city;
  final List<DailyForecast>? data;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisAlignment: .center,
      children: [
        const Padding(padding: EdgeInsets.only(top: 8), child: Text('Today')),
        Text(city),
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 8.0, horizontal: 30),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 320),
            child: WeatherBuilder(
              data: data,
              emptyFallback: true,
              builder: (context, slots) => ListView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: slots.length,
                itemBuilder: (context, i) {
                  final d = slots[i];
                  return ListTile(
                    title: Text('${d.date.day}/${d.date.month}'),
                    subtitle: Text(d.description),
                    trailing: Text(
                      '${d.minTemp.toStringAsFixed(0)}° / ${d.maxTemp.toStringAsFixed(0)}°',
                    ),
                  );
                },
              ),
            ),
          ),
        ),
      ],
    );
  }
}
