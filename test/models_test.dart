import 'package:flutter_test/flutter_test.dart';
import 'package:clima_vivo/models/city.dart';
import 'package:clima_vivo/models/weather_snapshot.dart';

void main() {
  group('City.fromJson', () {
    test('lee todos los campos de una respuesta completa', () {
      final City city = City.fromJson(<String, dynamic>{
        'id': 3652462,
        'name': 'Quito',
        'latitude': -0.22985,
        'longitude': -78.52495,
        'country': 'Ecuador',
        'country_code': 'EC',
        'admin1': 'Pichincha',
        'timezone': 'America/Guayaquil',
        'population': 1399814,
        'feature_code': 'PPLC',
      });

      expect(city.name, 'Quito');
      expect(city.latitude, closeTo(-0.22985, 0.00001));
      expect(city.country, 'Ecuador');
      expect(city.admin1, 'Pichincha');
      expect(city.population, 1399814);
      expect(city.subtitle, 'Pichincha, Ecuador');
    });

    test('tolera campos opcionales ausentes', () {
      final City city = City.fromJson(<String, dynamic>{
        'name': 'Isla Sola',
        'latitude': 1.5,
        'longitude': -2.5,
      });

      expect(city.country, isNull);
      expect(city.admin1, isNull);
      expect(city.subtitle, contains('Coordenadas'));
    });

    test('convierte numeros enviados como texto', () {
      final City city = City.fromJson(<String, dynamic>{
        'name': 'Texto',
        'latitude': '-16.5',
        'longitude': '-68.15',
      });

      expect(city.latitude, -16.5);
      expect(city.longitude, -68.15);
    });
  });

  group('City.isSamePlace', () {
    test('considera iguales dos lecturas de la misma ciudad', () {
      final City a = City(
        id: '1',
        name: 'Quito',
        latitude: -0.22985,
        longitude: -78.52495,
      );
      final City b = City(
        id: '99',
        name: 'QUITO',
        latitude: -0.229851,
        longitude: -78.524951,
      );

      expect(a.isSamePlace(b), isTrue);
      expect(a, equals(b));
    });

    test('distingue ciudades vecinas', () {
      final City quito = City(
        id: '1',
        name: 'Quito',
        latitude: -0.22985,
        longitude: -78.52495,
      );
      final City guayaquil = City(
        id: '2',
        name: 'Guayaquil',
        latitude: -2.19616,
        longitude: -79.88621,
      );

      expect(quito.isSamePlace(guayaquil), isFalse);
    });
  });

  group('WeatherSnapshot.fromJson', () {
    test('arma el clima actual y los siete dias', () {
      final Map<String, dynamic> json = <String, dynamic>{
        'timezone': 'America/Guayaquil',
        'elevation': 2850.0,
        'current': <String, dynamic>{
          'time': '2026-12-13T10:00',
          'temperature_2m': 14.4,
          'relative_humidity_2m': 76,
          'apparent_temperature': 13.6,
          'is_day': 1,
          'precipitation': 0.0,
          'weather_code': 3,
          'wind_speed_10m': 7.2,
        },
        'daily': <String, dynamic>{
          'time': <String>[
            '2026-12-13',
            '2026-12-14',
            '2026-12-15',
          ],
          'weather_code': <int>[3, 61, 0],
          'temperature_2m_max': <double>[18.1, 17.0, 19.4],
          'temperature_2m_min': <double>[9.2, 9.8, 10.1],
          'sunrise': <String>['2026-12-13T06:00', '2026-12-14T06:01', '2026-12-15T06:01'],
          'sunset': <String>['2026-12-13T18:12', '2026-12-14T18:12', '2026-12-15T18:13'],
          'precipitation_probability_max': <int>[10, 80, 5],
          'uv_index_max': <double>[7.1, 4.2, 8.0],
        },
      };

      final WeatherSnapshot snapshot = WeatherSnapshot.fromJson(json);

      expect(snapshot.days, hasLength(3));
      expect(snapshot.current.temperature, 14.4);
      expect(snapshot.current.isDay, isTrue);
      expect(snapshot.warmestTemperature, 19.4);
      expect(snapshot.coldestTemperature, 9.2);
      expect(snapshot.wettestDay!.date, '2026-12-14');
      expect(snapshot.days[1].weatherCode, 61);
    });

    test('soporta valores nulos dentro de los arreglos diarios', () {
      final Map<String, dynamic> json = <String, dynamic>{
        'current': <String, dynamic>{'temperature_2m': 5.0},
        'daily': <String, dynamic>{
          'time': <String>['2026-12-13'],
          'weather_code': <Object?>[null],
          'temperature_2m_max': <Object?>[null],
          'temperature_2m_min': <Object?>[12.0],
        },
      };

      final WeatherSnapshot snapshot = WeatherSnapshot.fromJson(json);

      expect(snapshot.days, hasLength(1));
      expect(snapshot.days.first.temperatureMax, 0);
      expect(snapshot.days.first.temperatureMin, 12.0);
    });

    test('sobrevive a una respuesta vacia', () {
      final WeatherSnapshot snapshot =
          WeatherSnapshot.fromJson(<String, dynamic>{});

      expect(snapshot.days, isEmpty);
      expect(snapshot.current.temperature, 0);
      expect(snapshot.warmestTemperature, 0);
    });
  });
}
