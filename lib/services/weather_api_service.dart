import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../core/constants/api_config.dart';
import '../models/city.dart';
import '../models/weather_snapshot.dart';

/// Error de negocio de la capa de red.
///
/// Permite distinguir entre "no hay conexion" y "el servidor respondio pero
/// con datos que no sirven", que requieren mensajes distintos en pantalla.
class WeatherApiException implements Exception {
  const WeatherApiException(this.message, {this.statusCode});

  final String message;
  final int? statusCode;

  /// Texto corto que se muestra al usuario.
  String get userMessage {
    if (statusCode == 404) {
      return 'No encontramos esa ciudad. Prueba con otro nombre.';
    }
    if (statusCode != null && statusCode! >= 500) {
      return 'El servicio del clima esta having problemas. Intenta de nuevo.';
    }
    return message;
  }

  @override
  String toString() => 'WeatherApiException($message, statusCode: $statusCode)';
}

/// Cliente de los servicios REST de Open-Meteo.
///
/// La clase no guarda estado: recibe el `http.Client` por constructor para que
/// las pruebas puedan inyectar un cliente falso sin abrir sockets.
class WeatherApiService {
  WeatherApiService({http.Client? client})
      : _client = client ?? http.Client();

  final http.Client _client;

  /// Busca ciudades por nombre.
  ///
  /// Devuelve una lista vacia cuando la API responde correctamente pero sin
  /// coincidencias; en ese caso la pantalla muestra el estado "sin
  /// resultados" y no un error.
  Future<List<City>> searchCities(String query) async {
    final Uri uri = Uri.parse(ApiConfig.geocodingBaseUrl).replace(
      queryParameters: <String, String>{
        'name': query.trim(),
        'count': '${ApiConfig.searchResultLimit}',
        'language': 'es',
        'format': 'json',
      },
    );

    final http.Response response = await _client
        .get(uri, headers: const <String, String>{'Accept': 'application/json'})
        .timeout(const Duration(seconds: ApiConfig.requestTimeoutSeconds));

    if (response.statusCode != 200) {
      throw WeatherApiException(
        'No se pudo consultar el servicio de busqueda.',
        statusCode: response.statusCode,
      );
    }

    final Map<String, dynamic> body = _decode(response.body);
    final List<Object?> results =
        body['results'] as List<Object?>? ?? const <Object?>[];

    return results
        .whereType<Map<String, dynamic>>()
        .map(City.fromJson)
        .toList(growable: false);
  }

  /// Descarga el clima actual y el pronóstico diario de una ciudad.
  Future<WeatherSnapshot> fetchForecast(City city) async {
    final Uri uri = Uri.parse(ApiConfig.forecastBaseUrl).replace(
      queryParameters: <String, String>{
        'latitude': '${city.latitude}',
        'longitude': '${city.longitude}',
        'current': 'temperature_2m,relative_humidity_2m,apparent_temperature,'
            'is_day,precipitation,weather_code,wind_speed_10m',
        'daily': 'weather_code,temperature_2m_max,temperature_2m_min,'
            'sunrise,sunset,precipitation_probability_max,uv_index_max',
        'timezone': 'auto',
        'forecast_days': '${ApiConfig.forecastDays}',
      },
    );

    final http.Response response = await _client
        .get(uri, headers: const <String, String>{'Accept': 'application/json'})
        .timeout(const Duration(seconds: ApiConfig.requestTimeoutSeconds));

    if (response.statusCode != 200) {
      throw WeatherApiException(
        'No se pudo obtener el pronóstico de ${city.name}.',
        statusCode: response.statusCode,
      );
    }

    return WeatherSnapshot.fromJson(_decode(response.body));
  }

  /// Convierte el cuerpo de la respuesta en un mapa JSON.
  Map<String, dynamic> _decode(String body) {
    try {
      final Object? decoded = jsonDecode(body);
      if (decoded is Map<String, dynamic>) return decoded;
      throw const FormatException('La respuesta no es un objeto JSON.');
    } on FormatException catch (error) {
      throw WeatherApiException('La respuesta del servidor no es valida: $error');
    }
  }

  /// Cierra el cliente de red. Se llama al final de la vida de la app.
  void dispose() => _client.close();
}
