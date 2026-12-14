/// Pronostico de un dia.
class DailyForecast {
  const DailyForecast({
    required this.date,
    required this.weatherCode,
    required this.temperatureMax,
    required this.temperatureMin,
    required this.sunrise,
    required this.sunset,
    required this.precipitationProbability,
    required this.uvIndex,
  });

  /// Fecha en formato `yyyy-MM-dd`.
  final String date;

  final int weatherCode;
  final double temperatureMax;
  final double temperatureMin;

  /// Salida y puesta del sol en ISO 8601.
  final String sunrise;
  final String sunset;

  /// Probabilidad de precipitacion en porcentaje (0 a 100).
  final int precipitationProbability;

  final double uvIndex;

  /// Lee un dia del bloque `daily` de la respuesta del pronóstico.
  ///
  /// Open-Meteo devuelve los dias como listas paralelas: el indice 0 del array
  /// de fechas corresponde al indice 0 del array de temperaturas, y asi con
  /// el resto. Por eso el metodo recibe el indice en lugar de un mapa.
  factory DailyForecast.fromIndex(Map<String, dynamic> daily, int index) {
    return DailyForecast(
      date: _stringAt(daily['time'], index),
      weatherCode: _intAt(daily['weather_code'], index) ?? 0,
      temperatureMax: _doubleAt(daily['temperature_2m_max'], index) ?? 0,
      temperatureMin: _doubleAt(daily['temperature_2m_min'], index) ?? 0,
      sunrise: _stringAt(daily['sunrise'], index),
      sunset: _stringAt(daily['sunset'], index),
      precipitationProbability:
          _intAt(daily['precipitation_probability_max'], index) ?? 0,
      uvIndex: _doubleAt(daily['uv_index_max'], index) ?? 0,
    );
  }

  /// Serializa el pronóstico diario (usado en las pruebas).
  Map<String, dynamic> toJson() => <String, dynamic>{
    'date': date,
    'weather_code': weatherCode,
    'temperature_2m_max': temperatureMax,
    'temperature_2m_min': temperatureMin,
    'sunrise': sunrise,
    'sunset': sunset,
    'precipitation_probability_max': precipitationProbability,
    'uv_index_max': uvIndex,
  };

  static String _stringAt(Object? list, int index) {
    if (list is List && index < list.length) {
      return list[index]?.toString() ?? '';
    }
    return '';
  }

  static double? _doubleAt(Object? list, int index) {
    if (list is List && index < list.length) {
      final Object? value = list[index];
      if (value is num) return value.toDouble();
      return double.tryParse(value?.toString() ?? '');
    }
    return null;
  }

  static int? _intAt(Object? list, int index) {
    if (list is List && index < list.length) {
      final Object? value = list[index];
      if (value is num) return value.toInt();
      return int.tryParse(value?.toString() ?? '');
    }
    return null;
  }
}
