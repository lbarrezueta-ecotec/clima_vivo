import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/city.dart';
import '../models/weather_snapshot.dart';
import 'app_providers.dart';

/// Pronostico de una ciudad concreta.
///
/// Se declara como `family` porque cada ciudad pide su propia peticion a la
/// API. Riverpod guarda una instancia del notifier por valor de la clave, de
/// modo que abrir dos ciudades no pisa el resultado de la otra.
final forecastProvider =
    AsyncNotifierProvider.family<ForecastNotifier, WeatherSnapshot, City>(
  ForecastNotifier.new,
);

/// Descarga y expone el clima de una ciudad.
class ForecastNotifier extends AsyncNotifier<WeatherSnapshot> {
  ForecastNotifier(this.city);

  /// Ciudad de la que se pide el pronóstico.
  final City city;

  @override
  Future<WeatherSnapshot> build() async {
    return ref.read(weatherApiServiceProvider).fetchForecast(city);
  }

  /// Vuelve a pedir los datos.
  ///
  /// `AsyncValue.guard` se encarga de dejar el estado en error si la peticion
  /// falla, de forma que la pantalla pueda ofrecer el boton de reintento.
  Future<void> reload() async {
    state = await AsyncValue.guard(
      () => ref.read(weatherApiServiceProvider).fetchForecast(city),
    );
  }
}
