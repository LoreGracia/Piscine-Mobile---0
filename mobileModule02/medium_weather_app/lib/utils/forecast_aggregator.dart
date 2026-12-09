import '../models/daily_forecast.dart';
import '../models/forecast_slot.dart';

class ForecastAggregator {
  /// Primeros 8 slots = próximas 24 h (8 × 3 h).
  static List<ForecastSlot> next24h(List<ForecastSlot> slots) =>
      slots.take(8).toList();

  /// Agrupa slots por día de calendario.
  static List<DailyForecast> byDay(List<ForecastSlot> slots) {
    final groups = <String, List<ForecastSlot>>{};
    for (final slot in slots) {
      final d = slot.dateTime;
      final key =
          '${d.year}-${d.month.toString().padLeft(2, '0')}-'
          '${d.day.toString().padLeft(2, '0')}';
      groups.putIfAbsent(key, () => []).add(slot);
    }
    final days = groups.values.map(DailyForecast.fromSlots).toList()
      ..sort((a, b) => a.date.compareTo(b.date));
    return days;
  }
}
