import 'current_weather.dart';
import 'daily_forecast.dart';

/// Paquete completo de datos climaticos de una ciudad.
///
/// Se agrupan el clima actual y el pronóstico diario en un solo objeto para
/// que las pantallas trabajen con una unica unidad y el provider solo tenga
/// que resolver una vez la peticion.
class WeatherSnapshot {
  const WeatherSnapshot({
    required this.timezone,
    required this.elevation,
    required this.current,
    required this.days,
  });

  final String timezone;
  final double elevation;
  final CurrentWeather current;
  final List<DailyForecast> days;

  /// Construye el snapshot a partir del JSON completo de `/v1/forecast`.
  factory WeatherSnapshot.fromJson(Map<String, dynamic> json) {
    final Map<String, dynamic> currentJson =
        json['current'] as Map<String, dynamic>? ?? <String, dynamic>{};
    final Map<String, dynamic> dailyJson =
        json['daily'] as Map<String, dynamic>? ?? <String, dynamic>{};

    final List<Object?> times =
        dailyJson['time'] as List<Object?>? ?? const <Object?>[];
    final List<DailyForecast> days = <DailyForecast>[
      for (int i = 0; i < times.length; i++)
        DailyForecast.fromIndex(dailyJson, i),
    ];

    return WeatherSnapshot(
      timezone: json['timezone'] as String? ?? 'UTC',
      elevation: (json['elevation'] as num?)?.toDouble() ?? 0,
      current: CurrentWeather.fromJson(currentJson),
      days: days,
    );
  }

  /// Temperatura máxima del dia mas calido del pronóstico.
  double get warmestTemperature {
    if (days.isEmpty) return current.temperature;
    return days
        .map((DailyForecast day) => day.temperatureMax)
        .reduce((double a, double b) => a > b ? a : b);
  }

  /// Temperatura minima del dia mas frio del pronóstico.
  double get coldestTemperature {
    if (days.isEmpty) return current.temperature;
    return days
        .map((DailyForecast day) => day.temperatureMin)
        .reduce((double a, double b) => a < b ? a : b);
  }

  /// Dia con mayor probabilidad de lluvia dentro del pronóstico.
  DailyForecast? get wettestDay {
    if (days.isEmpty) return null;
    DailyForecast best = days.first;
    for (final DailyForecast day in days) {
      if (day.precipitationProbability > best.precipitationProbability) {
        best = day;
      }
    }
    return best;
  }
}
