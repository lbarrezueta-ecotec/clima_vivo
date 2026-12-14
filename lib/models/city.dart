/// Ciudad devuelta por el servicio de geocodificacion de Open-Meteo.
class City {
  const City({
    required this.id,
    required this.name,
    required this.latitude,
    required this.longitude,
    this.country,
    this.countryCode,
    this.admin1,
    this.timezone,
    this.population,
    this.featureCode,
  });

  /// Identificador numerico que entrega la API.
  final String id;

  /// Nombre de la ciudad, tal como lo escribe la fuente.
  final String name;

  final double latitude;
  final double longitude;

  /// Pais y provincia. pueden venir vacios para algunos lugares.
  final String? country;
  final String? countryCode;
  final String? admin1;
  final String? timezone;
  final int? population;
  final String? featureCode;

  /// Construye la ciudad a partir del JSON de `/v1/search`.
  ///
  /// La API omite campos segun el tipo de lugar, asi que todos los valores
  /// opcionales se leen con un cast defensivo que devuelve `null` en vez de
  /// romper la conversion.
  factory City.fromJson(Map<String, dynamic> json) {
    return City(
      id: json['id']?.toString() ?? '',
      name: (json['name'] as String?) ?? 'Ciudad desconocida',
      latitude: _toDouble(json['latitude']),
      longitude: _toDouble(json['longitude']),
      country: json['country'] as String?,
      countryCode: json['country_code'] as String?,
      admin1: json['admin1'] as String?,
      timezone: json['timezone'] as String?,
      population: _toInt(json['population']),
      featureCode: json['feature_code'] as String?,
    );
  }

  /// Reconstruye la ciudad desde el identificador de la ruta.
  ///
  /// El identificador tiene la forma `latitud,longitud`. El nombre llega como
  /// parametro de consulta `nombre`, que puede faltar cuando se abre la URL
  /// directamente.
  factory City.fromRoute({required String id, String? name}) {
    final List<String> parts = id.split(',');
    return City(
      id: id,
      name: name ?? 'Ciudad',
      latitude: double.tryParse(parts.isNotEmpty ? parts[0] : '') ?? 0,
      longitude: double.tryParse(parts.length > 1 ? parts[1] : '') ?? 0,
    );
  }

  /// Serializa la ciudad para guardarla en `shared_preferences`.
  Map<String, dynamic> toJson() => <String, dynamic>{
    'id': id,
    'name': name,
    'latitude': latitude,
    'longitude': longitude,
    'country': country,
    'country_code': countryCode,
    'admin1': admin1,
    'timezone': timezone,
    'population': population,
    'feature_code': featureCode,
  };

  /// Texto que se ve bajo el nombre de la ciudad.
  String get subtitle {
    final List<String> parts = <String>[];
    if (admin1 != null && admin1!.isNotEmpty) parts.add(admin1!);
    if (country != null && country!.isNotEmpty) parts.add(country!);
    if (parts.isEmpty) return 'Coordenadas ${_formatCoord(latitude)}, ${_formatCoord(longitude)}';
    return parts.join(', ');
  }

  /// Comprobacion de igualdad geografica.
  ///
  /// La API puede devolver la misma ciudad con identificadores distintos
  /// segun como se escriba el nombre, por eso se comparan las coordenadas.
  bool isSamePlace(City other) {
    return (latitude - other.latitude).abs() < 0.01 &&
        (longitude - other.longitude).abs() < 0.01;
  }

  /// Identificador estable para usar como clave de lista y en la ruta.
  String get routeId => '$latitude,$longitude';

  static String _formatCoord(double value) => value.toStringAsFixed(2);

  static double _toDouble(Object? value) {
    if (value is num) return value.toDouble();
    return double.tryParse(value?.toString() ?? '') ?? 0;
  }

  static int? _toInt(Object? value) {
    if (value is num) return value.toInt();
    return int.tryParse(value?.toString() ?? '');
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) || (other is City && other.isSamePlace(this));

  @override
  int get hashCode => Object.hash(
    latitude.toStringAsFixed(2),
    longitude.toStringAsFixed(2),
  );

  @override
  String toString() => 'City($name, $latitude, $longitude)';
}
