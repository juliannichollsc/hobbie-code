# Nichollsflut

Una prueba técnica de Flutter: rastrear coordenadas, trazar una ruta entre dos puntos y simular la navegación sobre ella, con soporte multi-idioma persistente y acceso a la cámara en el registro.

**[Español](#español) · [English](#english)**

> Sin backend. Todo corre en el dispositivo, pero la capa HTTP está implementada y lista: pasar de datos locales a un servidor real es un flag, no una refactorización.

---

<a id="español"></a>

## Español

### Qué es esto

Empecé este proyecto como un ejercicio para resolver tres cosas que en una app de movilidad suelen quedar mal hechas: el cálculo de ruta, la simulación del recorrido y la gestión del idioma. El resto de la app (login, registro, verificación, perfil, ajustes) está para darles un marco realista.

No hay servidor. En vez de dejar la parte de red sin hacer, la escribí completa contra `dio` y puse dos implementaciones de cada repositorio: una que habla HTTP y otra que responde desde memoria. El composition root decide cuál se usa. La app funciona hoy sin conexión, y el día que exista un backend no hay que tocar ni una pantalla.

### Qué hace

1. **Login / registro / verificación por código.** Validación al salir del campo (no en cada tecla), estados de carga, errores por campo y un código de ejemplo `123456`.
2. **Registro con foto.** Cámara o galería, con la imagen redimensionada antes de guardarla en memoria.
3. **Mapa.** Se centra en tu posición real vía GPS, previa solicitud de permisos.
4. **Planificar ruta.** Buscas origen y destino sobre un catálogo de 17 puntos de Medellín, con búsqueda que ignora tildes y debounce de 280 ms.
5. **Trazado.** Dijkstra calcula el camino más corto sobre un grafo ponderado y se dibuja la polilínea.
6. **Simulación de navegación.** Un marcador recorre la ruta con orientación real, la cámara lo sigue con inclinación y rumbo, y el panel muestra distancia restante, tiempo y progreso. Play / pausa / reinicio.
7. **Idioma.** Cuatro idiomas (en, es, de, zh) que se cambian en caliente y se persisten. El tema claro/oscuro también.

### Vista previa

| Login | Home sin clave de Maps | Selector de idioma |
|:---:|:---:|:---:|
| <img src="docs/screenshots/login.png" width="240" alt="Pantalla de login en tema oscuro"> | <img src="docs/screenshots/home-map-placeholder.png" width="240" alt="Home mostrando la tarjeta que avisa que falta la API key"> | <img src="docs/screenshots/settings-language.png" width="240" alt="Ajustes con el selector de los cuatro idiomas abierto"> |

| Perfil (tema claro) | Menú lateral (tema claro) |
|:---:|:---:|
| <img src="docs/screenshots/profile-light.png" width="240" alt="Pantalla de perfil en tema claro"> | <img src="docs/screenshots/menu-light.png" width="240" alt="Menú lateral en tema claro"> |

Las dos últimas son el mismo diseño en tema claro: los temas se definieron por separado, no invirtiendo uno.

### Requisitos

- Flutter **3.44.x** o superior (Dart 3.11+). El proyecto no resuelve con SDK anteriores porque `go_router 17` exige Dart ≥ 3.9.
- Android SDK, o Xcode si vas a iOS.
- Una API key de Google Maps **solo si quieres ver el mapa**. Sin ella la app arranca y se navega entera; en lugar del mapa verás una tarjeta que explica qué falta.

Comprueba tu entorno con:

```bash
flutter doctor
```

### Configurar la API key de Google Maps

Consíguela en la [Google Cloud Console](https://console.cloud.google.com/google/maps-apis) habilitando **Maps SDK for Android** y/o **Maps SDK for iOS**.

**Sin clave la app funciona igual.** Donde iría el mapa aparece una tarjeta que explica que falta la clave y señala los archivos a editar. Eso es deliberado, y no es solo estético: en Android, cuando la `meta-data` de la clave no existe, el SDK de Maps no degrada a mapa gris — lanza *"API key not found"* al inicializar la vista nativa y se lleva la app por delante. Desde Dart no se puede leer el manifest para detectarlo, así que el mapa viene **desactivado por defecto** y se activa explícitamente. Clonar y ejecutar el proyecto siempre funciona.

En el repositorio la clave aparece como el texto literal `YOUR_API_KEY`. Son **dos archivos y un flag**:

#### 1. Android → `android/app/src/main/AndroidManifest.xml`

Ojo con esto, porque es el error más fácil de cometer: el bloque **está comentado**. No basta con pegar la clave, hay que descomentarlo. Busca las líneas 51-55, dentro de `<application>`:

```xml
<!-- Google Maps API Key -->
<!-- <meta-data
    android:name="com.google.android.geo.API_KEY"
    android:value="YOUR_API_KEY"
/>      -->
```

Y déjalo así:

```xml
<!-- Google Maps API Key -->
<meta-data
    android:name="com.google.android.geo.API_KEY"
    android:value="AIza...tu_clave_real" />
```

#### 2. iOS → `ios/Runner/AppDelegate.swift`

Aquí la línea también está comentada. Es la línea 11:

```swift
//GMSServices.provideAPIKey("YOUR_API_KEY")
```

Quítale las barras y pon tu clave:

```swift
GMSServices.provideAPIKey("AIza...tu_clave_real")
```

#### 3. Activar el mapa al ejecutar

Con la clave puesta, hay que decirle a la app que ya puede construir el mapa:

```bash
flutter run --dart-define=MAPS_ENABLED=true
```

Si se te olvida este paso seguirás viendo la tarjeta del placeholder aunque la clave esté bien configurada.

Y ojo: los cambios de los pasos 1 y 2 son **configuración nativa**. Ni `r` ni `R` los recogen — hay que parar el proceso y volver a lanzarlo.

> **No subas tu clave a un repositorio público.** Si vas más allá de una prueba local, muévela a `local.properties` con `manifestPlaceholders` en Android y a un `.xcconfig` ignorado en iOS, y restringe la clave por huella SHA-1 y bundle ID desde la consola de Google.

### Cómo levantarlo

```bash
flutter pub get
flutter run
```

La app arranca en el login. Cualquier correo con formato válido y una contraseña de 6 caracteres o más entra. Para el registro, el código de verificación es `123456`.

Los flags de compilación disponibles:

| Flag | Por defecto | Para qué |
|---|---|---|
| `MAPS_ENABLED` | `false` | Construir el mapa real en vez del placeholder. Requiere haber configurado la clave |
| `USE_REMOTE_API` | `false` | Usar los repositorios HTTP en lugar de los locales |
| `API_BASE_URL` | `https://api.nichollsflut.local/v1` | Raíz de la API |
| `VERBOSE_HTTP_LOGS` | `true` | Trazas de peticiones en compilaciones de debug |

Si quieres apuntar a un backend real:

```bash
flutter run \
  --dart-define=USE_REMOTE_API=true \
  --dart-define=API_BASE_URL=https://tu-api.com/v1
```

### Costes de Google: cero llamadas facturables

Vale la pena decirlo claro, porque es la primera duda que aparece al ver un mapa en un proyecto de prueba. Esta app **no consume ninguna API de pago de Google**:

| API facturable | ¿Se usa? | Qué hace el proyecto en su lugar |
|---|---|---|
| Geocoding API | No | Catálogo de lugares en memoria (`InMemoryPlacesRepository`) |
| Directions / Routes API | No | Dijkstra ejecutándose en el dispositivo |
| Places API | No | Búsqueda local sobre esos mismos 17 nodos |
| Distance Matrix API | No | Haversine local en `Geo.distance` |
| Maps SDK Android / iOS | Solo el render | Las cargas de mapa en los SDK móviles no se facturan |

La cámara que sigue al vehículo usa `moveCamera`, que es una operación local de renderizado, y aun así está limitada a una actualización cada 220 ms para no saturar la vista nativa.

**Cuidado con la web.** Lo anterior vale para Android e iOS. La **Maps JavaScript API sí cobra por carga de mapa**, así que si compilas para web con una clave real cada recarga de la página cuesta. El objetivo de prueba pensado para este proyecto es un emulador o un dispositivo físico.

### Arquitectura

Cuatro capas, con las dependencias apuntando siempre hacia adentro:

```
lib/
├── core/            configuración, composition root, mapeo de errores a texto
├── domain/          contratos y modelos. No conoce Flutter, HTTP ni Google
├── data/            dio, interceptores, DTOs, repositorios HTTP
├── infrastructure/  implementaciones locales (grafo, Dijkstra, catálogo)
├── design/          tokens y sistema de movimiento
├── widget/          componentes reutilizables
└── screens/         pantallas
```

El punto importante: `domain/` define interfaces (`AuthRepository`, `PlacesRepository`, `RouteGraphRepository`, `DijkstraRouteService`) y **nadie más sabe qué implementación está detrás**. `ServiceLocator` es el único archivo que decide, y lo hace leyendo un flag de compilación:

```dart
authRepository: AppConfig.useRemoteApi
    ? HttpAuthRepository(api: apiClient, tokenStore: tokenStore)
    : InMemoryAuthRepository(tokenStore: tokenStore),
```

Las dependencias bajan por el árbol con un `InheritedWidget` (`AppServices`), no con un singleton global. Es lo que permite montar una pantalla en un test con repositorios falsos sin arrancar la app entera.

### Decisiones que vale la pena explicar

**Por qué `dio` y no `http`.** Necesitaba interceptores. El token de sesión, el `X-Request-Id` para correlacionar con logs de servidor, los reintentos y la traducción de errores son preocupaciones transversales: si no viven en un interceptor, terminan copiadas en cada repositorio. `ApiClient` las configura una vez.

**Los reintentos solo aplican a verbos idempotentes.** GET, HEAD, PUT y DELETE se reintentan con backoff exponencial más jitter. POST no: reintentar un POST puede crear el mismo recurso dos veces. Es el tipo de detalle que no duele hasta que duele en producción.

**`DioException` nunca sale de la capa de datos.** Un interceptor lo convierte en `ApiException`, que lleva un enum (`network`, `timeout`, `unauthorized`, `validation`, `server`...) y un mapa de errores por campo. Las pantallas hacen `switch` sobre eso. Si mañana cambio `dio` por otra librería, la UI ni se entera.

**Dijkstra con un min-heap binario.** El grafo tiene 17 nodos, así que honestamente una implementación ingenua habría bastado. Lo hice con heap porque el coste de escribirlo es bajo y deja de ser un problema si el grafo crece a miles de nodos.

**La simulación avanza por distancia, no por índice de polilínea.** Esto es sutil y es la parte de la que estoy más contento. Si mueves el marcador de un punto al siguiente en tiempo constante, en un tramo de 3 km va lentísimo y en uno de 80 m salta. `RouteSimulator` calcula la distancia acumulada de la ruta y toma muestras sobre esa longitud total, así que la velocidad aparente es constante. Hay un test que lo comprueba: en una ruta cuyo primer tramo es el 90 % del recorrido, la mitad del progreso tiene que caer *dentro* de ese tramo.

**Tokens de diseño, no colores sueltos.** Los colores viven en un `ThemeExtension` con nombres semánticos (`accent`, `surface`, `textMuted`, `routeLine`), no como hex repartidos por las pantallas. Los temas claro y oscuro se diseñaron juntos, no invirtiendo uno; el acento oscuro es `#34D399` y el claro `#047857`, porque el mismo verde no da contraste suficiente sobre blanco.

**El movimiento significa algo.** Las transiciones tienen dirección según el tipo de navegación: avanzar en un flujo entra desde el borde, cambiar de pestaña es un desplazamiento lateral corto, y la verificación sube desde abajo porque conceptualmente está *encima* del registro. Todo respeta el ajuste de "reducir movimiento" del sistema: cuando está activo, las animaciones colapsan a un fundido en vez de desaparecer, para que nada que dependa de un callback se quede colgado.

**El idioma se persiste junto al resto de preferencias.** `LocaleState` y `ThemeState` se cargan *antes* de `runApp`, así que la primera pantalla ya sale en el idioma correcto. Nada de un parpadeo en inglés antes de aplicar la preferencia.

### Tests

```bash
flutter test
```

32 tests, sin dependencias externas ni mocks generados:

- **Dijkstra** — que prefiera el camino largo barato sobre la arista directa cara, grafos desconectados, origen igual a destino, nodos fuera del grafo, y una travesía completa del grafo real en ambos sentidos.
- **`RouteSimulator`** — interpolación por distancia, clamping del progreso, rumbo, estimación de tiempo y control de reproducción.
- **`ApiException`** — mapeo de códigos de estado y de fallos de transporte, extracción de errores por campo, y un cuerpo de respuesta con forma inesperada.
- **i18n** — que los cuatro `.arb` tengan exactamente las mismas claves. Una clave que falta en una traducción cae silenciosamente al inglés en runtime, y es facilísimo publicarlo sin darse cuenta.
- **Widget** — la pantalla de login: validación, y que unas credenciales correctas abran sesión.

### Limitaciones conocidas

Es una prueba, no un producto, y prefiero señalar yo mismo dónde están las costuras:

- El catálogo de lugares y el grafo son fijos. Un backend real serviría ambos; los repositorios HTTP ya están escritos para consumirlos.
- La sesión se guarda en `SharedPreferences`. Para producción iría al keychain / keystore, que es un cambio contenido en `AuthTokenStore`.
- La foto de perfil vive en memoria y se pierde al cerrar la app. Falta el endpoint de subida.
- No hay refresh de token todavía. El interceptor detecta el 401 y cierra la sesión, que es el comportamiento seguro pero no el más cómodo.
- El `applicationId` sigue siendo `com.example.nichollsflut`.

### Licencia

Apache License 2.0. Ver [LICENSE](LICENSE).

---

<a id="english"></a>

## English

### What this is

I started this project as an exercise to solve three things that mobility apps usually get wrong: route calculation, trip simulation and language handling. Everything else in the app (login, register, verification, profile, settings) exists to give those three a realistic frame.

There is no server. Rather than leave the networking half-done, I wrote it fully against `dio` and gave every repository two implementations: one that speaks HTTP and one that answers from memory. The composition root picks. The app works offline today, and the day a backend exists, not a single screen has to change.

### What it does

1. **Login / register / code verification.** Validation on blur (not on every keystroke), loading states, per-field errors, and a sample code `123456`.
2. **Register with a photo.** Camera or gallery, resized before it is held in memory.
3. **Map.** Centres on your real GPS position after asking for permission.
4. **Trip planning.** Search an origin and a destination across a catalogue of 17 Medellín landmarks, with accent-insensitive matching and a 280 ms debounce.
5. **Route drawing.** Dijkstra finds the shortest path on a weighted graph and the polyline is drawn.
6. **Navigation simulation.** A marker drives the route with a real heading, the camera follows it with tilt and bearing, and the panel reports remaining distance, time and progress. Play / pause / restart.
7. **Language.** Four locales (en, es, de, zh), switched live and persisted. The light/dark theme too.

### Preview

| Login | Home without a Maps key | Language picker |
|:---:|:---:|:---:|
| <img src="docs/screenshots/login.png" width="240" alt="Login screen in dark theme"> | <img src="docs/screenshots/home-map-placeholder.png" width="240" alt="Home showing the card that reports the missing API key"> | <img src="docs/screenshots/settings-language.png" width="240" alt="Settings with the four-language picker open"> |

| Profile (light theme) | Drawer (light theme) |
|:---:|:---:|
| <img src="docs/screenshots/profile-light.png" width="240" alt="Profile screen in light theme"> | <img src="docs/screenshots/menu-light.png" width="240" alt="Navigation drawer in light theme"> |

The last two are the same design in light theme: the two themes were defined separately rather than by inverting one.

### Requirements

- Flutter **3.44.x** or newer (Dart 3.11+). Older SDKs will not resolve, because `go_router 17` requires Dart ≥ 3.9.
- Android SDK, or Xcode if you are targeting iOS.
- A Google Maps API key **only if you want to see the map**. Without one the app runs and every screen is reachable; in the map's place you get a card explaining what is missing.

Check your setup with:

```bash
flutter doctor
```

### Setting up the Google Maps API key

Get one from the [Google Cloud Console](https://console.cloud.google.com/google/maps-apis) by enabling **Maps SDK for Android** and/or **Maps SDK for iOS**.

**The app runs fine without a key.** Where the map would be, a card explains that the key is missing and names the files to edit. That is deliberate, and not merely cosmetic: on Android, when the key's `meta-data` is absent, the Maps SDK does not fall back to a grey tile — it raises *"API key not found"* while initialising the native view and takes the app down with it. Dart cannot read the manifest to detect that, so the map ships **disabled by default** and is switched on explicitly. Cloning and running the project always works.

In this repository the key appears as the literal string `YOUR_API_KEY`. It takes **two files and one flag**:

#### 1. Android → `android/app/src/main/AndroidManifest.xml`

Watch out for this one, it is the easiest mistake to make: the block **is commented out**. Pasting your key is not enough, you also have to uncomment it. Look for lines 51-55, inside `<application>`:

```xml
<!-- Google Maps API Key -->
<!-- <meta-data
    android:name="com.google.android.geo.API_KEY"
    android:value="YOUR_API_KEY"
/>      -->
```

Leave it like this:

```xml
<!-- Google Maps API Key -->
<meta-data
    android:name="com.google.android.geo.API_KEY"
    android:value="AIza...your_real_key" />
```

#### 2. iOS → `ios/Runner/AppDelegate.swift`

This line is commented out as well. It is line 11:

```swift
//GMSServices.provideAPIKey("YOUR_API_KEY")
```

Drop the slashes and add your key:

```swift
GMSServices.provideAPIKey("AIza...your_real_key")
```

#### 3. Switch the map on when you run

With the key in place, the app still needs telling that it may build the map:

```bash
flutter run --dart-define=MAPS_ENABLED=true
```

Forget this step and you keep seeing the placeholder card even though the key is configured correctly.

Note that steps 1 and 2 are **native configuration**. Neither `r` nor `R` picks them up — stop the process and launch it again.

> **Do not push your key to a public repository.** If you take this beyond a local trial, move it to `local.properties` with `manifestPlaceholders` on Android and to a git-ignored `.xcconfig` on iOS, and restrict the key by SHA-1 fingerprint and bundle ID in the Google console.

### Running it

```bash
flutter pub get
flutter run
```

The app opens on the login screen. Any well-formed email with a password of 6 characters or more gets you in. For registration, the verification code is `123456`.

The available build flags:

| Flag | Default | What it does |
|---|---|---|
| `MAPS_ENABLED` | `false` | Build the real map instead of the placeholder. Requires the key to be configured |
| `USE_REMOTE_API` | `false` | Use the HTTP repositories rather than the local ones |
| `API_BASE_URL` | `https://api.nichollsflut.local/v1` | Root of the API |
| `VERBOSE_HTTP_LOGS` | `true` | Request tracing in debug builds |

To point at a real backend:

```bash
flutter run \
  --dart-define=USE_REMOTE_API=true \
  --dart-define=API_BASE_URL=https://your-api.com/v1
```

### Google costs: zero billable calls

Worth stating plainly, because it is the first question a map in a sample project raises. This app **does not consume any paid Google API**:

| Billable API | Used? | What the project does instead |
|---|---|---|
| Geocoding API | No | In-memory place catalogue (`InMemoryPlacesRepository`) |
| Directions / Routes API | No | Dijkstra running on the device |
| Places API | No | Local search over those same 17 nodes |
| Distance Matrix API | No | Local haversine in `Geo.distance` |
| Maps SDK Android / iOS | Render only | Map loads on the mobile SDKs are not billed |

The camera that follows the vehicle uses `moveCamera`, a local rendering operation, and even so it is throttled to one update every 220 ms so the native view is not flooded.

**A warning about the web.** The above holds for Android and iOS. The **Maps JavaScript API does bill per map load**, so building for web with a real key costs money on every page reload. The intended target for trying this project is an emulator or a physical device.

### Architecture

Four layers, with dependencies always pointing inward:

```
lib/
├── core/            configuration, composition root, error-to-text mapping
├── domain/          contracts and models. Knows nothing of Flutter, HTTP or Google
├── data/            dio, interceptors, DTOs, HTTP repositories
├── infrastructure/  local implementations (graph, Dijkstra, catalogue)
├── design/          tokens and the motion system
├── widget/          reusable components
└── screens/         screens
```

The point that matters: `domain/` defines the interfaces (`AuthRepository`, `PlacesRepository`, `RouteGraphRepository`, `DijkstraRouteService`) and **nobody else knows which implementation sits behind them**. `ServiceLocator` is the only file that decides, and it decides from a compile-time flag:

```dart
authRepository: AppConfig.useRemoteApi
    ? HttpAuthRepository(api: apiClient, tokenStore: tokenStore)
    : InMemoryAuthRepository(tokenStore: tokenStore),
```

Dependencies travel down the tree through an `InheritedWidget` (`AppServices`), not a global singleton. That is what lets a test pump a single screen with fake repositories without booting the whole app.

### Decisions worth explaining

**Why `dio` and not `http`.** I needed interceptors. The session token, the `X-Request-Id` used to correlate with server logs, retries and error translation are cross-cutting concerns: if they do not live in an interceptor, they end up copy-pasted into every repository. `ApiClient` configures them once.

**Retries only apply to idempotent verbs.** GET, HEAD, PUT and DELETE are retried with exponential backoff plus jitter. POST is not: replaying a POST can create the same resource twice. It is the kind of detail that does not hurt until it hurts in production.

**`DioException` never leaves the data layer.** An interceptor converts it into `ApiException`, which carries an enum (`network`, `timeout`, `unauthorized`, `validation`, `server`...) and a map of per-field errors. Screens switch on that. If I swap `dio` for something else tomorrow, the UI never finds out.

**Dijkstra with a binary min-heap.** The graph has 17 nodes, so honestly a naive implementation would have been enough. I used a heap because writing one is cheap and it stops being a problem if the graph ever grows to thousands of nodes.

**The simulation advances by distance, not by polyline index.** This is subtle and it is the part I am happiest with. If you move the marker from one point to the next in constant time, it crawls across a 3 km leg and jumps across an 80 m one. `RouteSimulator` builds the cumulative distance of the route and samples against that total length, so the apparent speed stays constant. There is a test for it: on a route whose first leg is 90% of the journey, half the progress has to land *inside* that leg.

**Design tokens, not loose colours.** Colours live in a `ThemeExtension` with semantic names (`accent`, `surface`, `textMuted`, `routeLine`), not as hex values scattered through screens. Light and dark were designed together rather than by inverting one: the dark accent is `#34D399` and the light one `#047857`, because the same green does not hold contrast on white.

**Motion means something.** Transitions carry direction based on the kind of navigation: moving forward in a flow enters from the edge, switching tabs is a short lateral shift, and verification rises from the bottom because it conceptually sits *on top of* registration. Everything honours the system's reduce-motion setting: when it is on, animations collapse to a crossfade instead of disappearing, so nothing that depends on a completion callback is left hanging.

**Language is persisted along with the rest of the preferences.** `LocaleState` and `ThemeState` load *before* `runApp`, so the very first screen is already in the right language. No flash of English before the preference is applied.

### Tests

```bash
flutter test
```

32 tests, no external dependencies and no generated mocks:

- **Dijkstra** — preferring a cheap multi-hop path over an expensive direct edge, disconnected graphs, identical endpoints, nodes outside the graph, and a full traversal of the real graph in both directions.
- **`RouteSimulator`** — distance-based interpolation, progress clamping, heading, duration estimation and playback control.
- **`ApiException`** — status-code and transport-failure mapping, per-field error extraction, and a response body of an unexpected shape.
- **i18n** — that all four `.arb` files define exactly the same keys. A key missing from a translation silently falls back to English at runtime, and it is very easy to ship that without noticing.
- **Widget** — the login screen: validation, and that valid credentials open a session.

### Known limitations

This is a technical exercise, not a product, and I would rather point at the seams myself:

- The place catalogue and the graph are fixed. A real backend would serve both; the HTTP repositories are already written to consume them.
- The session is stored in `SharedPreferences`. For production it belongs in the keychain / keystore, which is a change contained inside `AuthTokenStore`.
- The profile photo lives in memory and is lost when the app closes. The upload endpoint is missing.
- There is no token refresh yet. The interceptor catches the 401 and drops the session, which is the safe behaviour but not the most comfortable one.
- The `applicationId` is still `com.example.nichollsflut`.

### License

Apache License 2.0. See [LICENSE](LICENSE).

---

**Julian Nicholls C** — [LinkedIn](https://www.linkedin.com/in/jnichollsc/)
