import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/city.dart';
import 'app_providers.dart';

/// Lista de ciudades guardadas por el usuario.
///
/// El estado vive en memoria mientras la app esta abierta y se escribe en
/// `shared_preferences` en cada cambio, para que la lista sobreviva al cierre.
final favoritesProvider =
    AsyncNotifierProvider<FavoritesNotifier, List<City>>(
  FavoritesNotifier.new,
);

/// Administra los favoritos y su persistencia.
class FavoritesNotifier extends AsyncNotifier<List<City>> {
  /// Lee los favoritos guardados en el dispositivo.
  @override
  Future<List<City>> build() async {
    return ref.read(storageServiceProvider).readFavorites();
  }

  /// Indica si [city] ya esta en la lista de favoritos.
  bool contains(City city) {
    final List<City>? favorites = state.value;
    if (favorites == null) return false;
    return favorites.any((City saved) => saved.isSamePlace(city));
  }

  /// Agrega la ciudad si no esta, o la quita si ya estaba.
  ///
  /// Devuelve `true` si la ciudad quedo como favorita y `false` si se quito.
  Future<bool> toggle(City city) async {
    final List<City> current = List<City>.of(state.value ?? const <City>[]);

    if (contains(city)) {
      current.removeWhere((City saved) => saved.isSamePlace(city));
      await _persist(current);
      return false;
    }

    current.insert(0, city);
    await _persist(current);
    return true;
  }

  /// Quita una ciudad de los favoritos.
  Future<void> remove(City city) async {
    final List<City> current = List<City>.of(state.value ?? const <City>[]);
    current.removeWhere((City saved) => saved.isSamePlace(city));
    await _persist(current);
  }

  /// Guarda la lista en disco y actualiza el estado en memoria.
  Future<void> _persist(List<City> cities) async {
    state = AsyncValue<List<City>>.data(cities);
    await ref.read(storageServiceProvider).writeFavorites(cities);
  }
}
