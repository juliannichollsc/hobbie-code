import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../data/network/api_client.dart';
import '../../data/network/auth_token_store.dart';
import '../../data/repositories/http_auth_repository.dart';
import '../../data/repositories/http_navigation_repositories.dart';
import '../../data/repositories/in_memory_auth_repository.dart';
import '../../domain/auth/auth_repository.dart';
import '../../domain/navigation/dijkstra_route_service.dart';
import '../../domain/navigation/navigation_controller.dart';
import '../../domain/navigation/place.dart';
import '../../domain/navigation/route_graph_repository.dart';
import '../../infrastructure/navigation/dijkstra_route_service_impl.dart';
import '../../infrastructure/navigation/in_memory_places_repository.dart';
import '../../infrastructure/navigation/in_memory_route_graph_repository.dart';
import '../config/app_config.dart';

/// Composition root.
///
/// This is the only place that decides which implementation of each contract
/// the app runs with. Flipping [AppConfig.useRemoteApi] swaps every repository
/// from in-memory to HTTP at once; nothing above this layer notices.
///
/// It is deliberately a hand-written locator rather than a package: the graph
/// is small, the wiring is explicit and readable, and there is no code
/// generation step to keep in sync.
class ServiceLocator {
  final AuthTokenStore tokenStore;
  final ApiClient apiClient;
  final AuthRepository authRepository;
  final PlacesRepository placesRepository;
  final RouteGraphRepository routeGraphRepository;
  final DijkstraRouteService routeService;
  final NavigationController navigationController;

  ServiceLocator._({
    required this.tokenStore,
    required this.apiClient,
    required this.authRepository,
    required this.placesRepository,
    required this.routeGraphRepository,
    required this.routeService,
    required this.navigationController,
  });

  /// Builds a graph from parts a test supplies directly.
  ///
  /// Anything omitted falls back to the in-memory implementation, so a test
  /// only names the dependency it actually cares about.
  @visibleForTesting
  factory ServiceLocator.forTesting({
    required AuthTokenStore tokenStore,
    required ApiClient apiClient,
    required AuthRepository authRepository,
    PlacesRepository? placesRepository,
    RouteGraphRepository? routeGraphRepository,
    DijkstraRouteService? routeService,
    NavigationController? navigationController,
  }) {
    final graphRepository =
        routeGraphRepository ?? InMemoryRouteGraphRepository();
    final resolvedRouteService = routeService ?? DijkstraRouteServiceImpl();

    return ServiceLocator._(
      tokenStore: tokenStore,
      apiClient: apiClient,
      authRepository: authRepository,
      placesRepository: placesRepository ?? InMemoryPlacesRepository(),
      routeGraphRepository: graphRepository,
      routeService: resolvedRouteService,
      navigationController: navigationController ??
          NavigationController(
            graphRepository: graphRepository,
            routeService: resolvedRouteService,
          ),
    );
  }

  static ServiceLocator? _instance;

  /// The wired graph. Throws if read before [bootstrap] has completed, which
  /// surfaces an ordering mistake immediately instead of silently handing back
  /// a half-built object.
  static ServiceLocator get instance {
    final instance = _instance;
    if (instance == null) {
      throw StateError(
        'ServiceLocator.bootstrap() must be awaited before use.',
      );
    }
    return instance;
  }

  /// Builds every dependency. Called once from `main`.
  static Future<ServiceLocator> bootstrap({SharedPreferences? prefs}) async {
    final preferences = prefs ?? await SharedPreferences.getInstance();
    final tokenStore = AuthTokenStore(preferences);
    final apiClient = ApiClient(tokenStore: tokenStore);

    final routeGraphRepository = AppConfig.useRemoteApi
        ? HttpRouteGraphRepository(api: apiClient)
        : InMemoryRouteGraphRepository();

    final routeService = DijkstraRouteServiceImpl();

    final locator = ServiceLocator._(
      tokenStore: tokenStore,
      apiClient: apiClient,
      authRepository: AppConfig.useRemoteApi
          ? HttpAuthRepository(api: apiClient, tokenStore: tokenStore)
          : InMemoryAuthRepository(tokenStore: tokenStore),
      placesRepository: AppConfig.useRemoteApi
          ? HttpPlacesRepository(api: apiClient)
          : InMemoryPlacesRepository(),
      routeGraphRepository: routeGraphRepository,
      routeService: routeService,
      navigationController: NavigationController(
        graphRepository: routeGraphRepository,
        routeService: routeService,
      ),
    );

    _instance = locator;
    return locator;
  }

  /// Replaces the graph in tests.
  static set instance(ServiceLocator locator) => _instance = locator;
}
