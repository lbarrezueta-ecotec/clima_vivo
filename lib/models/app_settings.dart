import 'package:material_ui/material_ui.dart';

/// Preferencias de la app que se guardan en el dispositivo.
///
/// Se agrupan en un solo objeto para que la pantalla de ajustes lea y escriba
/// una sola vez, y para que anadir una preferencia nueva no obligue a crear
/// un provider adicional.
class AppSettings {
  const AppSettings({
    required this.themeMode,
    required this.useFahrenheit,
  });

  /// Tema con el que se dibuja la app.
  final ThemeMode themeMode;

  /// `true` para mostrar Fahrenheit, `false` para Celsius.
  final bool useFahrenheit;

  /// Valores por defecto, usados antes de leer lo guardado en disco.
  static const AppSettings defaults = AppSettings(
    themeMode: ThemeMode.system,
    useFahrenheit: false,
  );

  AppSettings copyWith({ThemeMode? themeMode, bool? useFahrenheit}) {
    return AppSettings(
      themeMode: themeMode ?? this.themeMode,
      useFahrenheit: useFahrenheit ?? this.useFahrenheit,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is AppSettings &&
          other.themeMode == themeMode &&
          other.useFahrenheit == useFahrenheit);

  @override
  int get hashCode => Object.hash(themeMode, useFahrenheit);
}
