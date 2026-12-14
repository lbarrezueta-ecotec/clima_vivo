/// Clima actual de una ciudad.
class CurrentWeather {
  const CurrentWeather({
    required this.time,
    required this.temperature,
    required this.apparentTemperature,
    required this.humidity,
    required this.precipitation,
    required this.weatherCode,
    required this.windSpeed,
    required this.isDay,
  });

  /// Marca de tiempo en ISO 8601 sin zona, en la hora local de la ciudad.
  final String time;

  final double temperature;
  final double apparentTemperature;
  final int humidity;
  final double precipitation;
  final int weatherCode;
  final double windSpeed;
  final bool isDay;

  /// Lee la seccion `current` de la respuesta del pronóstico.
  factory CurrentWeather.fromJson(Map<String, dynamic> json) {
    return CurrentWeather(
      time: json['time'] as String? ?? '',
      temperature: _toDouble(json['temperature_2m']),
      apparentTemperature: _toDouble(json['apparent_temperature']),
      humidity: _toInt(json['relative_humidity_2m']) ?? 0,
      precipitation: _toDouble(json['precipitation']),
      weatherCode: _toInt(json['weather_code']) ?? 0,
      windSpeed: _toDouble(json['wind_speed_10m']),
      isDay: (_toInt(json['is_day']) ?? 1) == 1,
    );
  }

  static double _toDouble(Object? value) {
    if (value is num) return value.toDouble();
    return double.tryParse(value?.toString() ?? '') ?? 0;
  }

  static int? _toInt(Object? value) {
    if (value is num) return value.toInt();
    return int.tryParse(value?.toString() ?? '');
  }
}
