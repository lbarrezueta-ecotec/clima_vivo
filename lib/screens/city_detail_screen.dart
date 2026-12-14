import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/utils/weather_code_mapper.dart';
import '../models/app_settings.dart';
import '../models/city.dart';
import '../models/daily_forecast.dart';
import '../models/weather_snapshot.dart';
import '../providers/favorites_provider.dart';
import '../providers/forecast_provider.dart';
import '../providers/settings_provider.dart';
import '../widgets/current_weather_card.dart';
import '../widgets/forecast_section.dart';
import '../widgets/status_views.dart';
import '../widgets/today_details_card.dart';

/// Pantalla de detalle: clima actual y pronóstico de 7 dias.
class CityDetailScreen extends ConsumerWidget {
  const CityDetailScreen({super.key, required this.city});

  final City city;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AsyncValue<WeatherSnapshot> forecastState =
        ref.watch(forecastProvider(city));
    final AppSettings settings =
        ref.watch(settingsProvider).value ?? AppSettings.defaults;
    final List<City> favorites =
        ref.watch(favoritesProvider).value ?? const <City>[];
    final bool isFavorite = favorites.any(
      (City saved) => saved.isSamePlace(city),
    );

    return Scaffold(
      appBar: AppBar(
        title: Text(city.name),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () => Navigator.of(context).maybePop(),
        ),
        actions: <Widget>[
          IconButton(
            tooltip: isFavorite
                ? 'Quitar de favoritos'
                : 'Agregar a favoritos',
            icon: Icon(
              isFavorite ? Icons.favorite_rounded : Icons.favorite_border_rounded,
            ),
            onPressed: () =>
                ref.read(favoritesProvider.notifier).toggle(city),
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () => ref.refresh(forecastProvider(city).future),
        child: _buildBody(context, ref, forecastState, settings),
      ),
    );
  }

  Widget _buildBody(
    BuildContext context,
    WidgetRef ref,
    AsyncValue<WeatherSnapshot> state,
    AppSettings settings,
  ) {
    // El error se revisa antes que el valor porque Riverpod conserva el
    // pronostico anterior cuando una recarga falla.
    if (state.hasError) {
      return scrollableCentered(
        ErrorView(
          message: _errorMessage(state.error!),
          onRetry: () => ref.read(forecastProvider(city).notifier).reload(),
        ),
      );
    }

    final WeatherSnapshot? snapshot = state.value;
    if (snapshot == null) {
      return scrollableCentered(
        const LoadingView(message: 'Descargando el pronóstico...'),
      );
    }

    return _ForecastContent(
      city: city,
      snapshot: snapshot,
      useFahrenheit: settings.useFahrenheit,
    );
  }

  String _errorMessage(Object error) {
    final String text = error.toString();
    if (text.contains('SocketException') ||
        text.contains('Failed host lookup') ||
        text.contains('Failed to fetch') ||
        text.contains('ClientException')) {
      return 'No hay conexión a internet. Revisa tu red y desliza para recargar.';
    }
    if (text.contains('TimeoutException')) {
      return 'El servicio del clima tardó demasiado en responder.';
    }
    return 'No se pudo cargar el pronóstico de ${city.name}.';
  }
}

/// Contenido con datos: tarjeta actual, detalles del dia y la semana.
class _ForecastContent extends StatelessWidget {
  const _ForecastContent({
    required this.city,
    required this.snapshot,
    required this.useFahrenheit,
  });

  final City city;
  final WeatherSnapshot snapshot;
  final bool useFahrenheit;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final DailyForecast? today =
        snapshot.days.isEmpty ? null : snapshot.days.first;

    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
      children: <Widget>[
        CurrentWeatherCard(
          city: city,
          current: snapshot.current,
          useFahrenheit: useFahrenheit,
        ),
        const SizedBox(height: 18),
        Text(
          WeatherCodeMapper.description(snapshot.current.weatherCode),
          style: TextStyle(
            fontSize: 14,
            height: 1.45,
            color: scheme.onSurfaceVariant,
          ),
        ),
        if (today != null) ...<Widget>[
          const SizedBox(height: 20),
          TodayDetailsCard(today: today, elevation: snapshot.elevation),
        ],
        const SizedBox(height: 24),
        ForecastSection(snapshot: snapshot, useFahrenheit: useFahrenheit),
      ],
    );
  }
}
