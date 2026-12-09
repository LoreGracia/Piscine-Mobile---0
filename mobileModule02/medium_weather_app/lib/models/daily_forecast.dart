import 'forecast_slot.dart';

class DailyForecast {
  final DateTime date;
  final double minTemp;
  final double maxTemp;
  final String description;
  final String icon;

  const DailyForecast({
    required this.date,
    required this.minTemp,
    required this.maxTemp,
    required this.description,
    required this.icon,
  });

  factory DailyForecast.fromSlots(List<ForecastSlot> slots) {
    final temps = slots.map((s) => s.temp);
    final minT = temps.reduce((a, b) => a < b ? a : b);
    final maxT = temps.reduce((a, b) => a > b ? a : b);
    final mid = slots.length > 3 ? slots[3] : slots.first;
    return DailyForecast(
      date: slots.first.dateTime,
      minTemp: minT,
      maxTemp: maxT,
      description: mid.description,
      icon: mid.icon,
    );
  }
}
