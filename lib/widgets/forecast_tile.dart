import 'package:material_ui/material_ui.dart';

import '../core/utils/formatters.dart';
import '../models/daily_forecast.dart';
import 'weather_icon.dart';

/// Fila del pronóstico de un dia.
///
/// Muestra el dia, el icono, la probabilidad de lluvia y el rango de
/// temperatura. La barra compara el rango del dia con el rango de la semana
/// para que se vea de un vistazo si hara mas o menos calor.
class ForecastTile extends StatelessWidget {
  const ForecastTile({
    super.key,
    required this.day,
    required this.useFahrenheit,
    required this.weeklyMin,
    required this.weeklyMax,
    this.isToday = false,
  });

  final DailyForecast day;
  final bool useFahrenheit;

  /// Extremos de la semana, usados para escalar la barra.
  final double weeklyMin;
  final double weeklyMax;
  final bool isToday;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 4),
      child: Row(
        children: <Widget>[
          SizedBox(
            width: 58,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  isToday ? 'Hoy' : Formatters.weekday(day.date),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: isToday ? FontWeight.w800 : FontWeight.w600,
                    color: isToday ? scheme.primary : scheme.onSurface,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  Formatters.shortDate(day.date),
                  style: TextStyle(
                    fontSize: 11,
                    color: scheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          WeatherIcon(
            code: day.weatherCode,
            isDay: true,
            size: 26,
            color: scheme.primary,
          ),
          const SizedBox(width: 10),
          SizedBox(
            width: 54,
            child: Row(
              children: <Widget>[
                Icon(
                  Icons.water_drop_outlined,
                  size: 13,
                  color: scheme.onSurfaceVariant,
                ),
                const SizedBox(width: 3),
                Text(
                  '${day.precipitationProbability}%',
                  style: TextStyle(
                    fontSize: 11,
                    color: scheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          Expanded(child: _TemperatureBar(day: day, min: weeklyMin, max: weeklyMax)),
          const SizedBox(width: 10),
          SizedBox(
            width: 96,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: <Widget>[
                Text(
                  Formatters.temperatureNumber(
                    day.temperatureMin,
                    fahrenheit: useFahrenheit,
                  ),
                  style: TextStyle(
                    fontSize: 13,
                    color: scheme.onSurfaceVariant,
                  ),
                ),
                Text(
                  '  /  ',
                  style: TextStyle(
                    fontSize: 12,
                    color: scheme.outline,
                  ),
                ),
                Text(
                  Formatters.temperatureNumber(
                    day.temperatureMax,
                    fahrenheit: useFahrenheit,
                  ),
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Barra que ubica el rango del dia dentro del rango de la semana.
class _TemperatureBar extends StatelessWidget {
  const _TemperatureBar({
    required this.day,
    required this.min,
    required this.max,
  });

  final DailyForecast day;
  final double min;
  final double max;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final double span = (max - min).abs() < 0.01 ? 1 : (max - min);
    final double start = ((day.temperatureMin - min) / span).clamp(0.0, 1.0);
    final double end = ((day.temperatureMax - min) / span).clamp(0.0, 1.0);

    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints constraints) {
        final double width = constraints.maxWidth;
        return Container(
          height: 6,
          decoration: BoxDecoration(
            color: scheme.surfaceContainerHighest,
            borderRadius: BorderRadius.circular(4),
          ),
          child: Stack(
            children: <Widget>[
              Positioned(
                left: start * width,
                width: ((end - start) * width).clamp(6.0, width),
                top: 0,
                bottom: 0,
                child: Container(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: <Color>[
                        scheme.primary.withValues(alpha: 0.45),
                        scheme.primary,
                      ],
                    ),
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
