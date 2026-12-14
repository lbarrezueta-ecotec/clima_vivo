import 'package:cupertino_ui/cupertino_ui.dart' show GlobalCupertinoLocalizations;
import 'package:flutter_localizations/flutter_localizations.dart'
    show GlobalWidgetsLocalizations;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'core/theme/app_theme.dart';
import 'providers/settings_provider.dart';
import 'router/app_router.dart';

/// Raiz de la aplicacion.
///
/// El tema se lee del provider de ajustes, de modo que al cambiarlo en la
/// pantalla de ajustes toda la app se vuelve a dibujar sin reiniciar.
class ClimaVivoApp extends ConsumerWidget {
  ClimaVivoApp({super.key});

  /// El enrutador se crea una sola vez para conservar el estado de las
  /// pestañas entre reconstrucciones del arbol de widgets.
  final GoRouter _router = buildRouter();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ThemeMode themeMode =
        ref.watch(settingsProvider).value?.themeMode ?? ThemeMode.system;

    return MaterialApp.router(
      title: 'Clima Vivo',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      themeMode: themeMode,
      routerConfig: _router,
      locale: const Locale('es', 'EC'),
      supportedLocales: const <Locale>[
        Locale('es', 'EC'),
        Locale('es'),
        Locale('en'),
      ],
      localizationsDelegates: const <LocalizationsDelegate<dynamic>>[
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
    );
  }
}
