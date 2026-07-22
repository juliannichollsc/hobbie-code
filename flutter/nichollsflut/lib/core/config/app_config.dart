/// Build-time configuration.
///
/// Values come from `--dart-define`, so the same binary can point at a local
/// backend, staging or production without a code change:
///
/// ```
/// flutter run --dart-define=API_BASE_URL=https://api.example.com \
///             --dart-define=USE_REMOTE_API=true
/// ```
abstract final class AppConfig {
  /// Root of the HTTP API. Every endpoint is resolved relative to this.
  static const String apiBaseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'https://api.nichollsflut.local/v1',
  );

  /// When false, the repositories resolve to their in-memory implementations
  /// and the app runs end to end with no server. The HTTP implementations stay
  /// compiled and tested — flipping this flag is the only change needed once a
  /// backend exists.
  static const bool useRemoteApi = bool.fromEnvironment(
    'USE_REMOTE_API',
    defaultValue: false,
  );

  /// Whether to build the real map widget.
  ///
  /// Defaults to **false**, and that default is deliberate. The repository ships
  /// without a Maps key, and a missing key is not a soft failure on Android: the
  /// native SDK raises "API key not found" while initialising the map view and
  /// takes the app down with it. Dart cannot read the manifest to detect that
  /// ahead of time, so the safe default is to show [MapUnavailableView] and let
  /// whoever adds a key opt in:
  ///
  /// ```
  /// flutter run --dart-define=MAPS_ENABLED=true
  /// ```
  ///
  /// The upshot is that cloning and running the project always works, instead of
  /// crashing on the first screen after login.
  static const bool mapsEnabled = bool.fromEnvironment(
    'MAPS_ENABLED',
    defaultValue: false,
  );

  /// Emits request/response lines in debug builds.
  static const bool verboseHttpLogs = bool.fromEnvironment(
    'VERBOSE_HTTP_LOGS',
    defaultValue: true,
  );

  static const Duration connectTimeout = Duration(seconds: 10);
  static const Duration receiveTimeout = Duration(seconds: 20);

  /// How many times a failed idempotent request is retried before giving up.
  static const int maxRetries = 2;

  /// Base delay for the exponential backoff between retries.
  static const Duration retryBackoff = Duration(milliseconds: 400);
}
