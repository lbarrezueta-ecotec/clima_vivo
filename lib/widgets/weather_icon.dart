import 'package:material_ui/material_ui.dart';

import '../core/utils/weather_code_mapper.dart';

/// Icono que representa una condicion del clima.
///
/// El mapper devuelve un nombre logico y este widget lo traduce a un `IconData`
/// de Material. Se aisla aqui para que el resto de la app no dependa del set de
/// iconos elegido.
class WeatherIcon extends StatelessWidget {
  const WeatherIcon({
    super.key,
    required this.code,
    required this.isDay,
    this.size = 32,
    this.color,
  });

  final int code;
  final bool isDay;
  final double size;
  final Color? color;

  IconData get _icon {
    switch (WeatherCodeMapper.icon(code, isDay: isDay)) {
      case 'clear_day':
        return Icons.wb_sunny_rounded;
      case 'clear_night':
        return Icons.nightlight_round;
      case 'partly_cloudy_day':
        return Icons.wb_cloudy_rounded;
      case 'partly_cloudy_night':
        return Icons.nights_stay_rounded;
      case 'fog':
        return Icons.foggy;
      case 'rain':
        return Icons.water_drop_rounded;
      case 'snow':
        return Icons.ac_unit_rounded;
      case 'shower':
        return Icons.grain_rounded;
      case 'thunderstorm':
        return Icons.thunderstorm_rounded;
      case 'cloud':
      default:
        return Icons.cloud_rounded;
    }
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    return Icon(
      _icon,
      size: size,
      color: color ?? scheme.primary,
      semanticLabel: WeatherCodeMapper.label(code),
    );
  }
}
