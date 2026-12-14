import 'package:go_router/go_router.dart';

import '../models/city.dart';

/// Rutas con nombre de la app.
///
/// Se centralizan las direcciones para no repartir cadenas sueltas por las
/// pantallas y para que un cambio de ruta se haga en un solo archivo.
class AppRoutes {
  const AppRoutes._();

  static const String home = '/';
  static const String favorites = '/favoritos';
  static const String settings = '/ajustes';

  /// Patron de la pantalla de detalle. El identificador es `latitud,longitud`.
  static const String cityDetailPattern = '/ciudad/:id';

  /// Arma la direccion de detalle de una ciudad.
  ///
  /// El nombre viaja como parametro de consulta para que la URL siga siendo
  /// legible y para no tener que escapar barras dentro del segmento.
  static String cityDetail(City city) {
    final String name = Uri.encodeComponent(city.name);
    return '/ciudad/${city.routeId}?nombre=$name';
  }
}

/// Extension con atajos de navegacion.
///
/// Evita repetir la construccion de la ruta en cada pantalla y deja una sola
/// forma de abrir el detalle.
extension AppNavigation on GoRouter {
  /// Abre el detalle de [city] pasando el objeto completo por `extra`, con la
  /// ruta como respaldo para enlaces profundos.
  void openCity(City city) {
    push<void>(AppRoutes.cityDetail(city), extra: city);
  }
}
