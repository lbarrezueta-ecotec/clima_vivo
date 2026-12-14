import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/city.dart';
import 'app_providers.dart';

/// Resultado de la busqueda de ciudades.
///
/// Es un `AsyncNotifier` y no un `FutureProvider` porque la pantalla necesita
/// acciones ademas de la carga: buscar, limpiar y reintentar.
final citySearchProvider =
    AsyncNotifierProvider<CitySearchNotifier, List<City>>(
  CitySearchNotifier.new,
);

/// Controla el estado de la busqueda de ciudades.
class CitySearchNotifier extends AsyncNotifier<List<City>> {
  /// Ultima consulta enviada al servicio, para no repetirla.
  String _lastQuery = '';

  /// Estado inicial: todavia no se ha buscado nada.
  @override
  Future<List<City>> build() async => const <City>[];

  /// Busca ciudades que coincidan con [query].
  ///
  /// Primero se pone el estado en carga para que la pantalla muestre el
  /// indicador, y despues se resuelve con `AsyncValue.guard`, que convierte
  /// cualquier excepcion en un estado de error sin perder la traza.
  Future<void> search(String query) async {
    final String clean = query.trim();
    if (clean.isEmpty) {
      clear();
      return;
    }

    _lastQuery = clean;
    state = const AsyncValue<List<City>>.loading();
    state = await AsyncValue.guard(
      () => ref.read(weatherApiServiceProvider).searchCities(clean),
    );
  }

  /// Repite la ultima consulta. Se usa desde el boton de reintento.
  Future<void> retry() => search(_lastQuery);

  /// Borra los resultados y vuelve al estado inicial.
  void clear() {
    _lastQuery = '';
    state = const AsyncValue<List<City>>.data(<City>[]);
  }
}
