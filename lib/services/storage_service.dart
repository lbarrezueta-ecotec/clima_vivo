import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/city.dart';

/// Persistencia local de favoritos y preferencias.
///
/// Se apoya en `shared_preferences`, que guarda pares clave-valor en el
/// dispositivo. Los favoritos se serializan como una lista JSON dentro de una
/// sola clave, para no crear una clave por ciudad.
///
/// La instancia de `SharedPreferences` se pide la primera vez y se guarda en
/// memoria, de modo que el resto de lecturas no vuelven a esperar al disco.
class StorageService {
  SharedPreferences? _cached;

  static const String _favoritesKey = 'clima_vivo.favorites';
  static const String _themeKey = 'clima_vivo.theme_mode';
  static const String _unitsKey = 'clima_vivo.use_fahrenheit';

  /// Devuelve la instancia de preferencias, creandola si hace falta.
  Future<SharedPreferences> get _prefs async {
    return _cached ??= await SharedPreferences.getInstance();
  }

  /// Lee la lista de ciudades guardadas.
  Future<List<City>> readFavorites() async {
    final SharedPreferences prefs = await _prefs;
    final String? raw = prefs.getString(_favoritesKey);
    if (raw == null || raw.isEmpty) return <City>[];

    try {
      final Object? decoded = jsonDecode(raw);
      if (decoded is! List) return <City>[];
      return decoded
          .whereType<Map<String, dynamic>>()
          .map(City.fromJson)
          .toList(growable: true);
    } on FormatException {
      // Si el contenido guardado se corrompio, se empieza de cero en vez de
      // romper la app al abrirla.
      return <City>[];
    }
  }

  /// Guarda la lista de ciudades.
  Future<void> writeFavorites(List<City> cities) async {
    final SharedPreferences prefs = await _prefs;
    final String encoded =
        jsonEncode(cities.map((City city) => city.toJson()).toList());
    await prefs.setString(_favoritesKey, encoded);
  }

  /// Lee el tema guardado. Devuelve `null` si todavia no hay preferencia.
  Future<String?> readThemeMode() async {
    final SharedPreferences prefs = await _prefs;
    return prefs.getString(_themeKey);
  }

  /// Guarda el tema elegido.
  Future<void> writeThemeMode(String mode) async {
    final SharedPreferences prefs = await _prefs;
    await prefs.setString(_themeKey, mode);
  }

  /// Lee la preferencia de unidades. Por defecto se usan grados Celsius.
  Future<bool> readUseFahrenheit() async {
    final SharedPreferences prefs = await _prefs;
    return prefs.getBool(_unitsKey) ?? false;
  }

  /// Guarda la preferencia de unidades.
  Future<void> writeUseFahrenheit(bool value) async {
    final SharedPreferences prefs = await _prefs;
    await prefs.setBool(_unitsKey, value);
  }
}
