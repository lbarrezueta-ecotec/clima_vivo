import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/app_settings.dart';
import '../services/storage_service.dart';
import 'app_providers.dart';

/// Preferencias de la app (tema y unidades).
///
/// Se declara como `AsyncNotifier` porque al arrancar hay que leer de disco,
/// y esa lectura es asincrona. La pantalla de ajustes espera a que termine
/// antes de mostrar los interruptores.
final settingsProvider = AsyncNotifierProvider<SettingsNotifier, AppSettings>(
  SettingsNotifier.new,
);

/// Lee y guarda las preferencias de la app.
class SettingsNotifier extends AsyncNotifier<AppSettings> {
  @override
  Future<AppSettings> build() async {
    final StorageService storage = ref.read(storageServiceProvider);
    final String? savedTheme = await storage.readThemeMode();
    final bool useFahrenheit = await storage.readUseFahrenheit();

    return AppSettings(
      themeMode: themeFromString(savedTheme),
      useFahrenheit: useFahrenheit,
    );
  }

  /// Cambia el tema y lo guarda.
  Future<void> setThemeMode(ThemeMode mode) async {
    final AppSettings current = state.value ?? AppSettings.defaults;
    state = AsyncValue<AppSettings>.data(current.copyWith(themeMode: mode));
    await ref.read(storageServiceProvider).writeThemeMode(themeToString(mode));
  }

  /// Cambia las unidades de temperatura y las guarda.
  Future<void> setUseFahrenheit(bool value) async {
    final AppSettings current = state.value ?? AppSettings.defaults;
    state = AsyncValue<AppSettings>.data(current.copyWith(useFahrenheit: value));
    await ref.read(storageServiceProvider).writeUseFahrenheit(value);
  }

  /// Alterna entre tema claro y oscuro.
  ///
  /// Si el tema actual es "sistema", el primer cambio lleva a tema claro
  /// porque no se puede saber con certeza que muestra el dispositivo.
  Future<void> toggleDarkMode() async {
    final ThemeMode current = state.value?.themeMode ?? ThemeMode.system;
    final ThemeMode next = current == ThemeMode.dark
        ? ThemeMode.light
        : ThemeMode.dark;
    await setThemeMode(next);
  }
}

/// Convierte el nombre guardado en disco en un `ThemeMode`.
ThemeMode themeFromString(String? value) {
  switch (value) {
    case 'light':
      return ThemeMode.light;
    case 'dark':
      return ThemeMode.dark;
    default:
      return ThemeMode.system;
  }
}

/// Convierte un `ThemeMode` en el texto que se guarda en disco.
String themeToString(ThemeMode mode) {
  switch (mode) {
    case ThemeMode.light:
      return 'light';
    case ThemeMode.dark:
      return 'dark';
    case ThemeMode.system:
      return 'system';
  }
}
