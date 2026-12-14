/// Direcciones base de los servicios de Open-Meteo.
///
/// Open-Meteo no pide clave de API: basta con armar la URL con los parametros
/// correctos. Se dejo todo en un solo archivo para poder cambiar de proveedor
/// sin tocar el codigo de las pantallas.
class ApiConfig {
  const ApiConfig._();

  /// Servicio de geocodificacion: convierte el texto que escribe el usuario
  /// en una lista de ciudades con sus coordenadas.
  static const String geocodingBaseUrl =
      'https://geocoding-api.open-meteo.com/v1/search';

  /// Servicio de pronóstico: devuelve el clima actual y los siguientes dias.
  static const String forecastBaseUrl = 'https://api.open-meteo.com/v1/forecast';

  /// Cantidad máxima de ciudades que se piden por busqueda.
  static const int searchResultLimit = 10;

  /// Dias que se incluyen en el pronóstico diario.
  static const int forecastDays = 7;

  /// Tiempo maximo de espera de una peticion, en segundos.
  static const int requestTimeoutSeconds = 12;
}
