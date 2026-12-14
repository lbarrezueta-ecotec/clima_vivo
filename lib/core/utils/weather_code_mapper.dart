/// Traduce los codigos WMO que devuelve Open-Meteo a un texto legible.
///
/// La API responde con numeros enteros del catalogo WMO (Weather Meteorological
/// Organisation). Este mapa es la unica fuente de verdad de la app para saber
/// que significa cada numero.
class WeatherCodeMapper {
  const WeatherCodeMapper._();

  /// Texto corto que se muestra en las tarjetas.
  static String label(int code) {
    switch (code) {
      case 0:
        return 'Despejado';
      case 1:
        return 'Mayormente despejado';
      case 2:
        return 'Parcialmente nublado';
      case 3:
        return 'Nublado';
      case 45:
      case 48:
        return 'Niebla';
      case 51:
      case 53:
      case 55:
        return 'Llovizna';
      case 56:
      case 57:
        return 'Llovizna helada';
      case 61:
        return 'Lluvia ligera';
      case 63:
        return 'Lluvia';
      case 65:
        return 'Lluvia intensa';
      case 66:
      case 67:
        return 'Lluvia helada';
      case 71:
        return 'Nieve ligera';
      case 73:
        return 'Nieve';
      case 75:
        return 'Nieve intensa';
      case 77:
        return 'Granos de nieve';
      case 80:
        return 'Chubascos ligeros';
      case 81:
        return 'Chubascos';
      case 82:
        return 'Chubascos violentos';
      case 85:
        return 'Chubascos de nieve';
      case 86:
        return 'Chubascos de nieve fuertes';
      case 95:
        return 'Tormenta';
      case 96:
      case 99:
        return 'Tormenta con granizo';
      default:
        return 'Condición desconocida';
    }
  }

  /// Descripcion larga, usada en la pantalla de detalle.
  static String description(int code) {
    switch (code) {
      case 0:
        return 'Cielo despejado durante todo el día.';
      case 1:
        return 'Pocas nubes, el sol aparece la mayor parte del tiempo.';
      case 2:
        return 'Nubes dispersas que van y vienen durante la jornada.';
      case 3:
        return 'Cielo cubierto de forma continua.';
      case 45:
      case 48:
        return 'Neblina densa que reduce la visibilidad.';
      case 51:
      case 53:
      case 55:
        return 'Llovizna ligera de caída lenta.';
      case 56:
      case 57:
        return 'Llovizna que se congela al tocar el suelo.';
      case 61:
      case 63:
      case 65:
        return 'Lluvia de intensidad variable a lo largo del día.';
      case 66:
      case 67:
        return 'Lluvia que se congela en el momento de caer.';
      case 71:
      case 73:
      case 75:
        return 'Nevadas con acumulación en el suelo.';
      case 77:
        return 'Granos de nieve pequeños sin acumulación.';
      case 80:
      case 81:
      case 82:
        return 'Chubascos dispersos a lo largo de la tarde.';
      case 85:
      case 86:
        return 'Chubascos de nieve con cobertura parcial.';
      case 95:
        return 'Tormentas con descargas eléctricas.';
      case 96:
      case 99:
        return 'Tormentas con granizo en la zona.';
      default:
        return 'No hay información disponible para esta condición.';
    }
  }

  /// Nombre del icono que representa la condicion.
  ///
  /// Se separan dia y noche porque la API manda `is_day` aparte del codigo.
  /// Se devuelve un nombre y no un `IconData` para que la logica de negocio
  /// no dependa de la libreria de iconos de Flutter.
  static String icon(int code, {required bool isDay}) {
    if (code == 0) {
      return isDay ? 'clear_day' : 'clear_night';
    }
    if (code == 1) {
      return isDay ? 'partly_cloudy_day' : 'partly_cloudy_night';
    }
    if (code == 2 || code == 3) {
      return 'cloud';
    }
    if (code == 45 || code == 48) {
      return 'fog';
    }
    if (code >= 51 && code <= 67) {
      return 'rain';
    }
    if (code >= 71 && code <= 77) {
      return 'snow';
    }
    if (code >= 80 && code <= 86) {
      return 'shower';
    }
    if (code >= 95) {
      return 'thunderstorm';
    }
    return 'cloud';
  }
}
