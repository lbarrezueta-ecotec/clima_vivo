import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../models/city.dart';
import '../providers/favorites_provider.dart';
import '../router/app_routes.dart';
import '../widgets/city_tile.dart';
import '../widgets/status_views.dart';

/// Pantalla con las ciudades que el usuario guardo.
///
/// Los favoritos se leen de `shared_preferences`, asi que la lista sigue aqui
/// despues de cerrar y volver a abrir la app.
class FavoritesScreen extends ConsumerWidget {
  const FavoritesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AsyncValue<List<City>> favoritesState = ref.watch(favoritesProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Favoritos'),
      ),
      body: switch (favoritesState) {
        AsyncValue<List<City>>(:final List<City>? value) when value != null =>
          _buildList(context, ref, value),
        AsyncValue<List<City>>(:final Object? error) when error != null =>
          ErrorView(
            message: 'No se pudieron leer los favoritos guardados.',
            onRetry: () => ref.invalidate(favoritesProvider),
          ),
        _ => const LoadingView(message: 'Leyendo favoritos...'),
      },
    );
  }

  Widget _buildList(
    BuildContext context,
    WidgetRef ref,
    List<City> cities,
  ) {
    if (cities.isEmpty) {
      return const EmptyView(
        icon: Icons.favorite_border_rounded,
        title: 'Aún no tienes favoritos',
        description: 'Abre el clima de una ciudad y toca el corazon. '
            'Aparecerá aquí para consultarla rápido.',
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
      itemCount: cities.length,
      itemBuilder: (BuildContext context, int index) {
        final City city = cities[index];
        return Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: Dismissible(
            key: ValueKey<String>(city.routeId + city.name),
            direction: DismissDirection.endToStart,
            background: _deleteBackground(context),
            onDismissed: (_) {
              ref.read(favoritesProvider.notifier).remove(city);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('${city.name} salió de favoritos')),
              );
            },
            child: CityTile(
              city: city,
              leadingIcon: Icons.favorite_rounded,
              onTap: () => context.push<void>(
                AppRoutes.cityDetail(city),
                extra: city,
              ),
              trailingIcon: Icons.close_rounded,
              onTrailingPressed: () =>
                  ref.read(favoritesProvider.notifier).remove(city),
            ),
          ),
        );
      },
    );
  }

  Widget _deleteBackground(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    return Container(
      alignment: Alignment.centerRight,
      padding: const EdgeInsets.only(right: 22),
      decoration: BoxDecoration(
        color: scheme.errorContainer,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Icon(Icons.delete_outline_rounded, color: scheme.onErrorContainer),
    );
  }
}
