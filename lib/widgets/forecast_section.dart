import 'package:material_ui/material_ui.dart';

import '../core/utils/formatters.dart';
import '../models/daily_forecast.dart';
import '../models/weather_snapshot.dart';
import 'forecast_tile.dart';
import 'section_title.dart';

/// Titulo y lista con las siete filas del pronostico semanal.
class ForecastSection extends StatelessWidget {
  const ForecastSection({
    super.key,
    required this.snapshot,
    required this.useFahrenheit,
  });

  final WeatherSnapshot snapshot;
  final bool useFahrenheit;

  @override
  Widget build(BuildContext context) {
    final List<DailyForecast> days = snapshot.days;
    final String range =
        '${Formatters.temperatureNumber(snapshot.coldestTemperature, fahrenheit: useFahrenheit)}°'
        ' a ${Formatters.temperatureNumber(snapshot.warmestTemperature, fahrenheit: useFahrenheit)}°';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        SectionTitle(title: 'Próximos 7 días', subtitle: range),
        const SizedBox(height: 6),
        Card(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
            child: Column(
              children: <Widget>[
                for (int i = 0; i < days.length; i++) ...<Widget>[
                  ForecastTile(
                    day: days[i],
                    useFahrenheit: useFahrenheit,
                    weeklyMin: snapshot.coldestTemperature,
                    weeklyMax: snapshot.warmestTemperature,
                    isToday: i == 0,
                  ),
                  if (i < days.length - 1) const Divider(height: 1),
                ],
              ],
            ),
          ),
        ),
      ],
    );
  }
}
