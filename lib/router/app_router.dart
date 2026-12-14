import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../models/city.dart';
import '../screens/city_detail_screen.dart';
import '../screens/favorites_screen.dart';
import '../screens/home_screen.dart';
import '../screens/settings_screen.dart';
import '../widgets/shell_scaffold.dart';
import 'app_routes.dart';

/// Construye el enrutador de la app.
///
/// Se usa una sola instancia para toda la aplicacion. El `StatefulShellRoute`
/// mantiene el estado de cada pestaña y el detalle se abre encima, fuera del
/// shell, para que ocupa la pantalla completa.
GoRouter buildRouter() {
  return GoRouter(
    initialLocation: AppRoutes.home,
    routes: <RouteBase>[
      StatefulShellRoute.indexedStack(
        builder: (
          BuildContext context,
          GoRouterState state,
          StatefulNavigationShell navigationShell,
        ) {
          return ShellScaffold(navigationShell: navigationShell);
        },
        branches: <StatefulShellBranch>[
          StatefulShellBranch(
            routes: <RouteBase>[
              GoRoute(
                path: AppRoutes.home,
                builder: (BuildContext context, GoRouterState state) =>
                    const HomeScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: <RouteBase>[
              GoRoute(
                path: AppRoutes.favorites,
                builder: (BuildContext context, GoRouterState state) =>
                    const FavoritesScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: <RouteBase>[
              GoRoute(
                path: AppRoutes.settings,
                builder: (BuildContext context, GoRouterState state) =>
                    const SettingsScreen(),
              ),
            ],
          ),
        ],
      ),
      GoRoute(
        path: AppRoutes.cityDetailPattern,
        builder: (BuildContext context, GoRouterState state) {
          final Object? extra = state.extra;
          final City city = extra is City
              ? extra
              : City.fromRoute(
                  id: state.pathParameters['id'] ?? '',
                  name: state.uri.queryParameters['nombre'],
                );
          return CityDetailScreen(city: city);
        },
      ),
    ],
  );
}
