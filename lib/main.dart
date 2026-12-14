import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/date_symbol_data_local.dart';

import 'app.dart';

/// Punto de entrada de Clima Vivo.
///
/// Antes de levantar la interfaz se inicializan los datos de localizacion de
/// `intl`, necesarios para escribir los dias y los meses en español. El
/// `ProviderScope` es el contenedor donde viven todos los providers de Riverpod.
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Sin esta linea, DateFormat con locale 'es' lanzaria LocaleDataException.
  await initializeDateFormatting('es', null);

  runApp(ProviderScope(child: ClimaVivoApp()));
}
