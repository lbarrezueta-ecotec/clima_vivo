import 'package:material_ui/material_ui.dart';

import '../models/city.dart';

/// Tarjeta de una ciudad dentro de una lista.
///
/// Se usa tanto en los resultados de busqueda como en favoritos, y por eso
/// recibe el icono y la accion como parametros en vez de asumir un contexto.
class CityTile extends StatelessWidget {
  const CityTile({
    super.key,
    required this.city,
    required this.onTap,
    this.trailingIcon,
    this.onTrailingPressed,
    this.leadingIcon = Icons.location_city_rounded,
  });

  final City city;
  final VoidCallback onTap;
  final IconData leadingIcon;

  /// Icono del boton secundario. Si es nulo, no se dibuja el boton.
  final IconData? trailingIcon;
  final VoidCallback? onTrailingPressed;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;

    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          child: Row(
            children: <Widget>[
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: scheme.primary.withValues(alpha: 0.10),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(leadingIcon, color: scheme.primary, size: 22),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      city.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      city.subtitle,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 13,
                        height: 1.25,
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              if (trailingIcon != null)
                IconButton(
                  onPressed: onTrailingPressed,
                  icon: Icon(trailingIcon),
                  tooltip: 'Quitar de favoritos',
                  color: scheme.primary,
                )
              else
                Icon(
                  Icons.chevron_right_rounded,
                  color: scheme.onSurfaceVariant,
                ),
            ],
          ),
        ),
      ),
    );
  }
}
