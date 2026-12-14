import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../services/storage_service.dart';
import '../services/weather_api_service.dart';

/// Proveedor del cliente de la API de Open-Meteo.
///
/// El servicio se crea una sola vez y se comparte con todas las pantallas.
/// `onDispose` cierra el cliente HTTP cuando el provider se descarta, de modo
/// que no queden conexiones abiertas.
final weatherApiServiceProvider = Provider<WeatherApiService>((ref) {
  final WeatherApiService service = WeatherApiService();
  ref.onDispose(service.dispose);
  return service;
});

/// Proveedor del servicio de almacenamiento local.
///
/// A diferencia del cliente HTTP, este no necesita `dispose`: `shared_preferences`
/// manages su propio ciclo de vida.
final storageServiceProvider = Provider<StorageService>((ref) {
  return StorageService();
});
