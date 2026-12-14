import 'package:material_ui/material_ui.dart';

import '../core/utils/formatters.dart';
import '../models/daily_forecast.dart';

/// Tarjeta con las horas de sol, el indice UV y la altitud del dia.
class TodayDetailsCard extends StatelessWidget {
  const TodayDetailsCard({
    super.key,
    required this.today,
    required this.elevation,
  });

  final DailyForecast today;
  final double elevation;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 16),
        child: Row(
          children: <Widget>[
            _DetailCell(
              icon: Icons.wb_twilight_rounded,
              label: 'Amanece',
              value: today.sunrise.isEmpty
                  ? '--:--'
                  : Formatters.time(today.sunrise),
            ),
            _DetailCell(
              icon: Icons.nightlight_outlined,
              label: 'Anochece',
              value: today.sunset.isEmpty
                  ? '--:--'
                  : Formatters.time(today.sunset),
            ),
            _DetailCell(
              icon: Icons.wb_sunny_outlined,
              label: 'UV',
              value: today.uvIndex.toStringAsFixed(1),
            ),
            _DetailCell(
              icon: Icons.terrain_rounded,
              label: 'Altitud',
              value: '${elevation.round()} m',
            ),
          ],
        ),
      ),
    );
  }
}

/// Celda individual de la fila de detalles.
class _DetailCell extends StatelessWidget {
  const _DetailCell({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    return Expanded(
      child: Column(
        children: <Widget>[
          Icon(icon, size: 20, color: scheme.primary),
          const SizedBox(height: 6),
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: TextStyle(fontSize: 11, color: scheme.onSurfaceVariant),
          ),
        ],
      ),
    );
  }
}
