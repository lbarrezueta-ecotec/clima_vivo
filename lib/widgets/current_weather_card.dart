import 'package:material_ui/material_ui.dart';

import '../core/utils/formatters.dart';
import '../core/utils/weather_code_mapper.dart';
import '../models/city.dart';
import '../models/current_weather.dart';
import 'weather_icon.dart';

/// Tarjeta grande con el clima actual de una ciudad.
///
/// El fondo cambia entre un degradado de dia y uno de noche para que la
/// pantalla se sienta viva sin sumar una imagen extra al paquete.
class CurrentWeatherCard extends StatelessWidget {
  const CurrentWeatherCard({
    super.key,
    required this.city,
    required this.current,
    required this.useFahrenheit,
    this.isFavorite = false,
    this.onToggleFavorite,
  });

  final City city;
  final CurrentWeather current;
  final bool useFahrenheit;
  final bool isFavorite;
  final VoidCallback? onToggleFavorite;

  List<Color> _gradient() {
    if (current.isDay) {
      return const <Color>[Color(0xFF2D6CB5), Color(0xFF4FA3D9)];
    }
    return const <Color>[Color(0xFF12223A), Color(0xFF2A4368)];
  }

  @override
  Widget build(BuildContext context) {
    final String condition = WeatherCodeMapper.label(current.weatherCode);

    return Container(
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: _gradient(),
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(26),
        boxShadow: <BoxShadow>[
          BoxShadow(
            color: _gradient().first.withValues(alpha: 0.30),
            blurRadius: 24,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      city.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 22,
                        fontWeight: FontWeight.w700,
                        letterSpacing: -0.3,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      city.subtitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.80),
                        fontSize: 13,
                      ),
                    ),
                  ],
                ),
              ),
              if (onToggleFavorite != null)
                IconButton(
                  onPressed: onToggleFavorite,
                  tooltip: isFavorite
                      ? 'Quitar de favoritos'
                      : 'Agregar a favoritos',
                  icon: Icon(
                    isFavorite ? Icons.favorite_rounded : Icons.favorite_border_rounded,
                    color: Colors.white,
                  ),
                ),
            ],
          ),
          const SizedBox(height: 18),
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: <Widget>[
              WeatherIcon(
                code: current.weatherCode,
                isDay: current.isDay,
                size: 66,
                color: Colors.white,
              ),
              const SizedBox(width: 16),
              Flexible(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      Formatters.temperature(
                        current.temperature,
                        fahrenheit: useFahrenheit,
                      ),
                      maxLines: 1,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 46,
                        height: 1.0,
                        fontWeight: FontWeight.w800,
                        letterSpacing: -1.5,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      condition,
                      style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.95),
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            'Sensación ${Formatters.temperature(current.apparentTemperature, fahrenheit: useFahrenheit)}',
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.78),
              fontSize: 13,
            ),
          ),
          const SizedBox(height: 20),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: <Widget>[
              _MetricChip(
                icon: Icons.water_drop_outlined,
                label: 'Humedad',
                value: Formatters.percent(current.humidity),
              ),
              _MetricChip(
                icon: Icons.air_rounded,
                label: 'Viento',
                value: '${current.windSpeed.toStringAsFixed(1)} km/h',
              ),
              _MetricChip(
                icon: Icons.umbrella_outlined,
                label: 'Lluvia',
                value: '${current.precipitation.toStringAsFixed(1)} mm',
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Chip translucido con un dato del clima.
class _MetricChip extends StatelessWidget {
  const _MetricChip({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.16),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Icon(icon, size: 16, color: Colors.white.withValues(alpha: 0.9)),
          const SizedBox(width: 8),
          Text(
            '$label · $value',
            style: const TextStyle(
              color: Colors.white,
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
