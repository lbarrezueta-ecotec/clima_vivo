# Clima Vivo

Aplicación Flutter que consulta el clima actual y el pronóstico de siete días
de cualquier ciudad del mundo, con favoritos y tema claro/oscuro que se
conservan al cerrar la app.

## Datos del autor

| Campo | Detalle |
| --- | --- |
| Estudiante | Luis Barrezueta |
| Usuario de GitHub | [lbarrezueta-ecotec](https://github.com/lbarrezueta-ecotec) |
| Asignatura | Programación para Dispositivos Móviles |
| Docente | Gregorio Cruz |
| Institución | Ecotec |
| Modalidad | Trabajo individual |

## Capturas

| Pantalla | Qué muestra |
| --- | --- |
| ![Inicio](docs/capturas/01_inicio.png) | Búsqueda de ciudades y sugerencias |
| ![Validación](docs/capturas/02_validacion.png) | Error del formulario con el campo vacío |
| ![Resultados](docs/capturas/03_resultados.png) | Ciudades encontradas por el geocoding |
| ![Detalle](docs/capturas/04_detalle.png) | Clima actual y pronóstico de siete días |
| ![Detalle favorito](docs/capturas/05_detalle_favorito.png) | Ciudad marcada como favorita |
| ![Favoritos](docs/capturas/06_favoritos.png) | Ciudades guardadas |
| ![Ajustes](docs/capturas/07_ajustes.png) | Preferencias de unidad y tema |
| ![Ajustes oscuro](docs/capturas/08_ajustes_oscuro.png) | El tema oscuro aplicado |
| ![Persistencia](docs/capturas/09_persistencia.png) | Tema y favoritos después de recargar |
| ![Carga](docs/capturas/11_carga.png) | Indicador mientras responde la API |
| ![Error](docs/capturas/10_error.png) | Error de red en la búsqueda |
| ![Error detalle](docs/capturas/12_error_detalle.png) | Error de red con la opción de reintentar |

## Funcionalidades

La app cubre los ocho requisitos de la actividad.

**R1. Pantallas y navegación.** Hay cuatro pantallas: inicio, detalle,
favoritos y ajustes. La barra inferior mantiene el estado de cada pestaña con
`StatefulShellRoute.indexedStack` de go_router. Al abrir el detalle se pasa el
objeto `City` por `extra` y el nombre codificado en la URL, así que la ruta
`/ciudad/:id?nombre=Quito` funciona incluso si la app se abre desde un enlace
directo.

**R2. Consumo de API.** El servicio usa el paquete `http` con `await`. Primero
llama al geocoding de Open-Meteo para traducir el nombre escrito a coordenadas,
y con esas coordenadas pide el pronóstico. Cada llamada tiene su propio tiempo
límite y las excepciones se traducen a mensajes en español antes de llegar a la
interfaz.

**R3. Modelos con `fromJson` y null safety.** `City`, `CurrentWeather`,
`DailyForecast`, `WeatherSnapshot` y `AppSettings` son clases inmutables con
constructor `fromJson`. Ningún campo se marca como obligatorio si la API puede
omitirlo: los arreglos diarios se leen con `_doubleAt` y `_intAt`, que devuelven
un valor por defecto cuando el índice no existe o viene nulo.

**R4. Listas dinámicas.** El pronóstico semanal se dibuja con
`ListView.builder` dentro de `ForecastSection`, y los resultados de búsqueda y
los favoritos usan una lista de tarjetas propias (`CityTile`). Cada tarjeta
muestra temperatura mínima y máxima, y una barra que ubica ese día dentro del
rango de la semana.

**R5. Carga, error y reintento.** `LoadingView` y `ErrorView` están en
`lib/widgets/status_views.dart`. El estado del pronóstico es un `AsyncValue`,
así que la pantalla decide qué mostrar sin `if` anidados. El botón
**Reintentar** y el gesto de deslizar hacia abajo vuelven a consultar la API.
El detalle del error depende de la causa: sin red, tiempo agotado o respuesta
inválida.

**R6. Persistencia.** `shared_preferences` guarda la lista de favoritos, la
unidad de temperatura y el tema. Todo pasa por `StorageService`, que expone
métodos asíncronos y serializa las ciudades como JSON. Al reabrir la app los
favoritos y el tema siguen donde quedaron.

**R7. Formulario con validación.** `SearchField` usa `Form` y `TextFormField`
con tres reglas: no vacío, mínimo dos caracteres y solo letras, espacios,
acentos y guiones. El mensaje aparece debajo del campo y desaparece cuando la
entrada vuelve a ser válida.

**R8. Organización.** El código está separado en `models/`, `services/`,
`screens/`, `widgets/`, `providers/`, `router/` y `core/`. Ningún archivo de
pantalla pasa de 250 líneas: el más largo es `home_screen.dart` con 196. Los
bloques que se repiten viven en `widgets/`.

## Tecnologías y paquetes

| Paquete | Versión | Para qué |
| --- | --- | --- |
| Flutter | 3.50.3 | SDK base |
| Dart | 3.14.3 | Lenguaje |
| flutter_riverpod | 3.5.0 | Estado compartido (tema de investigación) |
| go_router | 18.2.0 | Rutas con nombre y parámetros |
| http | 1.5.0 | Llamadas a Open-Meteo |
| shared_preferences | 2.5.6 | Favoritos y preferencias |
| intl | 0.20.3 | Fechas en español |
| flutter_localizations | SDK | Textos de widgets del sistema |

La API es [Open-Meteo](https://open-meteo.com/). No pide clave ni registro y
devuelve el clima por coordenadas. Se usan dos servicios: `geocoding-api` para
buscar ciudades y `api` para el pronóstico de siete días.

## Cómo ejecutar el proyecto

```bash
git clone https://github.com/lbarrezueta-ecotec/clima_vivo.git
cd clima_vivo
flutter pub get
flutter run
```

Para revisar que todo esté en orden antes de entregar:

```bash
flutter analyze
flutter test
```

El proyecto no necesita archivo `.env` ni claves: la API es abierta. Si se
quiere correr en el navegador, `flutter run -d chrome` funciona igual, aunque
la versión pensada para el teléfono es la de Android.

## Investigación: gestión de estado con Riverpod

### Qué problema resuelve

El estado de esta app se comparte entre pantallas. Los favoritos se agregan en
el detalle, se muestran en la pestaña de favoritos y cambian el ícono del
AppBar. La unidad de temperatura y el tema se eligen en ajustes pero afectan al
resto de la app.

Con `setState` eso obliga a subir callbacks por el árbol de widgets y a
reconstruir pantallas completas cuando cambia un dato pequeño. En la tercera
pantalla el código deja de leerse. Riverpod saca ese estado de los widgets: los
datos viven en providers y cada pantalla se suscribe solo a lo que usa.

### Instalación y configuración

```yaml
dependencies:
  flutter_riverpod: ^3.5.0
```

`main.dart` envuelve la app en un `ProviderScope`. Una sola vez, en la raíz:

```dart
void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initializeDateFormatting('es');
  runApp(const ProviderScope(child: ClimaVivoApp()));
}
```

### Fragmento clave

`FavoritesNotifier` guarda la lista y la escribe en disco cada vez que cambia.
La pantalla que la muestra no sabe que existe `shared_preferences`.

```dart
class FavoritesNotifier extends AsyncNotifier<List<City>> {
  @override
  Future<List<City>> build() => ref.read(storageServiceProvider).readFavorites();

  Future<void> toggle(City city) async {
    final List<City> current = await future;
    final bool saved = current.any((City c) => c.isSamePlace(city));
    final List<City> next = saved
        ? current.where((City c) => !c.isSamePlace(city)).toList()
        : <City>[...current, city];
    state = AsyncValue.data(next);
    await ref.read(storageServiceProvider).saveFavorites(next);
  }
}
```

En la pantalla, el consumo es una línea:

```dart
final List<City> favorites = ref.watch(favoritesProvider).value ?? const <City>[];
```

Cuando `toggle` cambia el estado, la pestaña de favoritos y el ícono del detalle
se redibujan solos. No hay `setState` ni `InheritedWidget` escrito a mano.

### Dificultades

La versión 3 de Riverpod cambió varias cosas respecto a la 2, y casi todas las
guías que encontré en línea siguen en la 2. Tres que me costaron tiempo:

1. `AsyncValue.valueOrNull` ya no existe. El getter `value` ahora es el que
   puede devolver nulo.
2. `Ref` dejó de tener parámetro de tipo: se escribe `Ref ref` y no
   `Ref<Something> ref`.
3. `FamilyNotifier` se eliminó. Para un provider con argumento se usa
   `Notifier` o `AsyncNotifier` con un constructor que recibe el parámetro, y
   se registra con `.family`.

También aprendí a preferir `AsyncValue.guard` sobre `try/catch` manual en los
métodos del notifier: deja el error en el estado sin perder el valor anterior.

### Fuentes

Riverpod. (2026). *Providers*. https://riverpod.dev/docs/concepts/providers

Riverpod. (2026). *Migration guide: from v2 to v3*.
https://riverpod.dev/docs/whats_new

Google. (2026). *Simple app state management*. Flutter documentation.
https://docs.flutter.dev/data-and-backend/state-mgmt/simple

Rousselet, R. (2026). *flutter_riverpod* (Versión 3.5.0) [Paquete de Dart].
pub.dev. https://pub.dev/packages/flutter_riverpod

## Colaboración

El proyecto lo desarrollé de forma individual, así que la parte de colaboración
se organizó como un flujo de trabajo serio alrededor del repositorio: la rama
`main` está protegida (no acepta pushes directos, exige un Pull Request con una
aprobación y que el workflow `Flutter / build` pase), y todo cambio que yo
mismo proponga entra por rama e issue siguiendo el proceso de
[CONTRIBUTING.md](CONTRIBUTING.md).

Para dejar el flujo demostrado y no vacío, abrí un issue de mejora contra el
propio repositorio y lo resolví con un Pull Request separado de `main`, con
revisión antes del merge:

| Pull Request | Issue | Tipo | Qué cambió |
| --- | --- | --- | --- |
| PR_PROPIO | ISSUE_PROPIO | Funcional | PENDIENTE |

## Uso de IA

Usé IA como apoyo, no como reemplazo del trabajo. La declaración completa va
firmada en la última página del PDF de evidencias. Resumen:

| Campo | Respuesta |
| --- | --- |
| ¿Usé IA? | Sí |
| Herramienta | DeepSeek V4.1 (OpenCode) y utilidades locales de reescritura de texto |
| Partes | Código, README y PDF |
| Para qué | Revisar errores del analizador, comparar paquetes, ordenar ideas al redactar |
| Qué modifiqué | Corregí a mano la lógica de los modelos, cambié la forma de leer los arreglos nulos y reescribí los textos con mi propio criterio |

El código que la IA propuso lo leí, lo probé y lo ajusté. Puedo explicar
cualquier archivo del repositorio.

## Enlaces

- Repositorio: https://github.com/lbarrezueta-ecotec/clima_vivo
- Video de demostración (2:25): https://github.com/lbarrezueta-ecotec/clima_vivo/releases/tag/v1.0.0
- PDF de evidencias: `docs/informe/AI_Barrezueta_Luis.pdf`

## Historial de commits

El proyecto se armó en commits pequeños, agrupados por tema. Los mensajes
siguen Conventional Commits:

```bash
git log --oneline
```
