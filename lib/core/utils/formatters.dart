import 'package:intl/intl.dart';

/// Formateo de temperatura, fechas y horas en español.
class Formatters {
  const Formatters._();

  static final NumberFormat _integer = NumberFormat('0', 'es');
  static final DateFormat _shortDayName = DateFormat('EEE', 'es');
  static final DateFormat _shortDate = DateFormat('d MMM', 'es');
  static final DateFormat _fullDate = DateFormat("d 'de' MMMM 'de' y", 'es');
  static final DateFormat _time = DateFormat('HH:mm', 'es');

  /// Convierte Celsius a Fahrenheit.
  static double toFahrenheit(double celsius) => celsius * 9 / 5 + 32;

  /// Formatea una temperatura con el signo y el simbolo de grado.
  ///
  /// Se usa `toStringAsFixed` en lugar de `NumberFormat` porque el separador
  /// decimal de `NumberFormat` con locale español es la coma, y en la lectura
  /// de temperatura se prefiere el punto.
  static String temperature(double value, {required bool fahrenheit}) {
    final double converted = fahrenheit ? toFahrenheit(value) : value;
    return '${converted.toStringAsFixed(1)} °${fahrenheit ? 'F' : 'C'}';
  }

  /// Formatea una temperatura sin simbolo, para comparaciones y ejes.
  static String temperatureNumber(double value, {required bool fahrenheit}) {
    final double converted = fahrenheit ? toFahrenheit(value) : value;
    return converted.toStringAsFixed(1);
  }

  /// Formatea un porcentaje entero.
  static String percent(num value) => '${_integer.format(value)} %';

  /// "mar" para las filas del pronóstico.
  ///
  /// Se abrevia porque el nombre completo de "miércoles" no entra en la
  /// columna de la izquierda.
  static String weekday(String isoDate) {
    final DateTime date = DateTime.tryParse(isoDate) ?? DateTime.now();
    final String short = _shortDayName.format(date);
    return short.isEmpty
        ? short
        : '${short[0].toUpperCase()}${short.substring(1)}';
  }

  /// "12 dic" para las cabeceras.
  static String shortDate(String isoDate) {
    final DateTime date = DateTime.tryParse(isoDate) ?? DateTime.now();
    return _shortDate.format(date);
  }

  /// "12 de diciembre de 2026" para el pie del pronóstico.
  static String longDate(String isoDate) {
    final DateTime date = DateTime.tryParse(isoDate) ?? DateTime.now();
    return _fullDate.format(date);
  }

  /// "14:30" a partir de un ISO 8601.
  static String time(String isoDateTime) {
    final DateTime date = DateTime.tryParse(isoDateTime) ?? DateTime.now();
    return _time.format(date);
  }

  /// "hoy", "manana" o "hace 3 dias" a partir de un ISO 8601.
  static String relativeDay(String isoDate) {
    final DateTime? date = DateTime.tryParse(isoDate);
    if (date == null) return '';
    final DateTime today = DateTime.now();
    final int difference = DateTime(date.year, date.month, date.day)
        .difference(DateTime(today.year, today.month, today.day))
        .inDays;
    if (difference == 0) return 'Hoy';
    if (difference == 1) return 'Mañana';
    if (difference == -1) return 'Ayer';
    if (difference > 1) return 'En $difference días';
    return 'Hace ${difference.abs()} días';
  }
}
