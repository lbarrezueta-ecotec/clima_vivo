import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../models/city.dart';
import '../providers/search_provider.dart';
import '../router/app_routes.dart';
import '../widgets/city_tile.dart';
import '../widgets/search_field.dart';
import '../widgets/status_views.dart';

/// Pantalla de inicio: buscar una ciudad y abrir su clima.
class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  /// Consulta actual, para distinguir "todavia no busque" de "no hay resultados".
  String _query = '';

  /// Controlador del campo de busqueda, para que las sugerencias lo llenen.
  final TextEditingController _searchController = TextEditingController();

  /// Ciudades sugeridas para empezar sin escribir.
  static const List<String> _suggestions = <String>[
    'Quito',
    'Guayaquil',
    'Madrid',
    'Bogota',
    'Lima',
    'Buenos Aires',
  ];

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _search(String query) {
    setState(() => _query = query);
    ref.read(citySearchProvider.notifier).search(query);
  }

  /// Las sugerencias escriben el nombre en el campo y buscan de una vez.
  void _useSuggestion(String city) {
    _searchController.text = city;
    _search(city);
  }

  void _openCity(City city) {
    context.push<void>(AppRoutes.cityDetail(city), extra: city);
  }

  @override
  Widget build(BuildContext context) {
    final AsyncValue<List<City>> searchState = ref.watch(citySearchProvider);
    final bool isBusy = searchState.isLoading;

    return Scaffold(
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 18, 20, 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    'Clima Vivo',
                    style: TextStyle(
                      fontSize: 30,
                      fontWeight: FontWeight.w800,
                      letterSpacing: -0.8,
                      color: Theme.of(context).colorScheme.onSurface,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Clima actual y pronóstico de 7 dias',
                    style: TextStyle(
                      fontSize: 14,
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 18),
                  SearchField(
                    onSubmit: _search,
                    controller: _searchController,
                    isBusy: isBusy,
                  ),
                  const SizedBox(height: 14),
                  _SuggestionChips(
                    suggestions: _suggestions,
                    onSelected: _useSuggestion,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 6),
            Expanded(child: _buildResults(searchState)),
          ],
        ),
      ),
    );
  }

  Widget _buildResults(AsyncValue<List<City>> searchState) {
    // El error va primero: cuando una busqueda falla, Riverpod conserva la
    // lista anterior y sin este orden se seguiria viendo la lista vieja.
    if (searchState.hasError) {
      return ErrorView(
        message: _errorMessage(searchState.error!),
        onRetry: () => ref.read(citySearchProvider.notifier).retry(),
      );
    }
    // Mientras la consulta viaja se muestra la carga. Si no, la lista vacia de
    // la busqueda anterior aparece como "sin resultados" y confunde.
    if (searchState.isLoading) {
      return const LoadingView(message: 'Buscando ciudades...');
    }
    return _buildList(searchState.value ?? const <City>[]);
  }

  Widget _buildList(List<City> cities) {
    if (_query.isEmpty) {
      return const EmptyView(
        icon: Icons.travel_explore_rounded,
        title: 'Busca una ciudad',
        description: 'Escribe un nombre arriba o toca una sugerencia. '
            'Podrás guardar tus ciudades favoritas.',
      );
    }
    if (cities.isEmpty) {
      return EmptyView(
        icon: Icons.location_off_rounded,
        title: 'Sin resultados',
        description: 'No encontramos ninguna ciudad para "$_query". '
            'Revisa la ortografía e intenta de nuevo.',
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
      itemCount: cities.length,
      itemBuilder: (BuildContext context, int index) {
        final City city = cities[index];
        return Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: CityTile(
            city: city,
            onTap: () => _openCity(city),
          ),
        );
      },
    );
  }

  String _errorMessage(Object error) {
    final String text = error.toString();
    // En el telefono el fallo de red llega como SocketException y en el
    // navegador como ClientException, por eso se revisan los dos textos.
    if (text.contains('SocketException') ||
        text.contains('Failed host lookup') ||
        text.contains('Failed to fetch') ||
        text.contains('ClientException')) {
      return 'No hay conexión a internet. Revisa tu red e intenta de nuevo.';
    }
    if (text.contains('TimeoutException')) {
      return 'La consulta tardó demasiado. Vuelve a intentarlo.';
    }
    return 'No se pudieron cargar las ciudades. Vuelve a intentarlo.';
  }
}

/// Fila de ciudades sugeridas.
class _SuggestionChips extends StatelessWidget {
  const _SuggestionChips({
    required this.suggestions,
    required this.onSelected,
  });

  final List<String> suggestions;
  final ValueChanged<String> onSelected;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;

    return SizedBox(
      height: 34,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: suggestions.length,
        separatorBuilder: (_, _) => const SizedBox(width: 8),
        itemBuilder: (BuildContext context, int index) {
          final String label = suggestions[index];
          return ActionChip(
            label: Text(label),
            onPressed: () => onSelected(label),
            labelStyle: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: scheme.onSurface,
            ),
            backgroundColor: scheme.surface,
            side: BorderSide(color: scheme.outlineVariant),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20),
            ),
          );
        },
      ),
    );
  }
}
