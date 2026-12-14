import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../models/app_settings.dart';
import '../providers/settings_provider.dart';

/// Pantalla de ajustes: tema y unidades.
///
/// Los cambios se guardan al instante en `shared_preferences` a traves del
/// provider, por lo que no hay boton de guardar.
class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AsyncValue<AppSettings> settingsState = ref.watch(settingsProvider);
    final ColorScheme scheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(title: const Text('Ajustes')),
      body: switch (settingsState) {
        AsyncValue<AppSettings>(:final AppSettings? value) when value != null =>
          _SettingsList(settings: value),
        _ => const Center(child: CircularProgressIndicator()),
      },
      bottomNavigationBar: null,
      backgroundColor: scheme.surface,
    );
  }
}

/// Lista de ajustes disponible cuando las preferencias ya se cargaron.
class _SettingsList extends ConsumerWidget {
  const _SettingsList({required this.settings});

  final AppSettings settings;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final bool isDark = settings.themeMode == ThemeMode.dark;
    final bool followsSystem = settings.themeMode == ThemeMode.system;

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
      children: <Widget>[
        const _SectionLabel('Apariencia'),
        Card(
          child: Column(
            children: <Widget>[
              SwitchListTile.adaptive(
                value: isDark,
                onChanged: (_) =>
                    ref.read(settingsProvider.notifier).toggleDarkMode(),
                title: const Text('Tema oscuro'),
                subtitle: Text(
                  followsSystem
                      ? 'Ahora sigue el tema del sistema'
                      : 'Se guarda y se recuerda al reabrir la app',
                ),
                secondary: Icon(
                  isDark ? Icons.dark_mode_rounded : Icons.light_mode_rounded,
                  color: scheme.primary,
                ),
              ),
              const Divider(height: 1),
              ListTile(
                leading: Icon(Icons.brightness_auto_rounded, color: scheme.primary),
                title: const Text('Volver a seguir el sistema'),
                subtitle: const Text('Usa el tema claro u oscuro del teléfono'),
                trailing: Icon(Icons.chevron_right_rounded, color: scheme.outline),
                onTap: () => ref
                    .read(settingsProvider.notifier)
                    .setThemeMode(ThemeMode.system),
              ),
            ],
          ),
        ),
        const SizedBox(height: 24),
        const _SectionLabel('Unidades'),
        Card(
          child: SwitchListTile.adaptive(
            value: settings.useFahrenheit,
            onChanged: (bool value) =>
                ref.read(settingsProvider.notifier).setUseFahrenheit(value),
            title: const Text('Usar grados Fahrenheit'),
            subtitle: Text(
              settings.useFahrenheit
                  ? 'Las temperaturas se muestran en °F'
                  : 'Las temperaturas se muestran en °C',
            ),
            secondary: Icon(Icons.thermostat_rounded, color: scheme.primary),
          ),
        ),
        const SizedBox(height: 24),
        const _SectionLabel('Acerca de'),
        Card(
          child: Column(
            children: <Widget>[
              ListTile(
                leading: Icon(Icons.cloud_rounded, color: scheme.primary),
                title: const Text('Clima Vivo'),
                subtitle: const Text('Versión 1.0.0'),
              ),
              const Divider(height: 1),
              ListTile(
                leading: Icon(Icons.public_rounded, color: scheme.primary),
                title: const Text('Fuente de datos'),
                subtitle: const Text('Open-Meteo (gratuito, sin clave)'),
              ),
              const Divider(height: 1),
              ListTile(
                leading: Icon(Icons.school_rounded, color: scheme.primary),
                title: const Text('Proyecto académico'),
                subtitle: const Text(
                  'Programación para Dispositivos Móviles - Ecotec',
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// Etiqueta pequena que separa secciones.
class _SectionLabel extends StatelessWidget {
  const _SectionLabel(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(left: 4, bottom: 10),
      child: Text(
        text.toUpperCase(),
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w700,
          letterSpacing: 0.6,
          color: Theme.of(context).colorScheme.onSurfaceVariant,
        ),
      ),
    );
  }
}
