import 'package:flutter_test/flutter_test.dart';
import 'package:clima_vivo/core/utils/formatters.dart';
import 'package:clima_vivo/core/utils/weather_code_mapper.dart';

void main() {
  group('Formatters.temperature', () {
    test('muestra Celsius con un decimal', () {
      expect(Formatters.temperature(14.44, fahrenheit: false), '14.4 °C');
    });

    test('convierte a Fahrenheit antes de formatear', () {
      // 0 °C son 32 °F y 100 °C son 212 °F.
      expect(Formatters.toFahrenheit(0), 32);
      expect(Formatters.toFahrenheit(100), 212);
      expect(Formatters.temperature(0, fahrenheit: true), '32.0 °F');
    });

    test('redondea negativos sin perder el signo', () {
      expect(Formatters.temperature(-3.26, fahrenheit: false), '-3.3 °C');
    });
  });

  group('Formatters.relativeDay', () {
    test('reconoce el dia de hoy', () {
      final DateTime now = DateTime.now();
      final String iso =
          '${now.year.toString().padLeft(4, '0')}-'
          '${now.month.toString().padLeft(2, '0')}-'
          '${now.day.toString().padLeft(2, '0')}';

      expect(Formatters.relativeDay(iso), 'Hoy');
    });

    test('marca el dia siguiente como manana', () {
      final DateTime tomorrow = DateTime.now().add(const Duration(days: 1));
      final String iso =
          '${tomorrow.year.toString().padLeft(4, '0')}-'
          '${tomorrow.month.toString().padLeft(2, '0')}-'
          '${tomorrow.day.toString().padLeft(2, '0')}';

      expect(Formatters.relativeDay(iso), 'Mañana');
    });
  });

  group('WeatherCodeMapper', () {
    test('traduce los codigos usados por Open-Meteo', () {
      expect(WeatherCodeMapper.label(0), 'Despejado');
      expect(WeatherCodeMapper.label(3), 'Nublado');
      expect(WeatherCodeMapper.label(61), 'Lluvia ligera');
      expect(WeatherCodeMapper.label(95), 'Tormenta');
    });

    test('devuelve un texto por defecto para codigos desconocidos', () {
      expect(WeatherCodeMapper.label(999), 'Condición desconocida');
    });

    test('separa el icono de dia y de noche', () {
      expect(WeatherCodeMapper.icon(0, isDay: true), 'clear_day');
      expect(WeatherCodeMapper.icon(0, isDay: false), 'clear_night');
      expect(WeatherCodeMapper.icon(61, isDay: true), 'rain');
      expect(WeatherCodeMapper.icon(95, isDay: true), 'thunderstorm');
    });
  });
}
