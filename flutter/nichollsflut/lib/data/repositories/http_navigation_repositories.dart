import '../../domain/navigation/navigation_graph.dart';
import '../../domain/navigation/place.dart';
import '../../domain/navigation/route_graph_repository.dart';
import '../dto/navigation_dto.dart';
import '../network/api_client.dart';

/// [PlacesRepository] backed by a places endpoint.
class HttpPlacesRepository implements PlacesRepository {
  static const String _searchPath = '/places/search';

  final ApiClient _api;

  const HttpPlacesRepository({required ApiClient api}) : _api = api;

  @override
  Future<List<Place>> search(String query) {
    return guardApiCall(() async {
      final json = await _api.get<Map<String, dynamic>>(
        _searchPath,
        query: {'q': query},
      );
      final results = json['results'] as List<dynamic>? ?? const [];
      return results
          .whereType<Map<String, dynamic>>()
          .map(PlaceDto.fromJson)
          .map((dto) => dto.toDomain())
          .toList();
    });
  }
}

/// [RouteGraphRepository] backed by a routing endpoint.
///
/// The graph is fetched once and cached for the session: it is large, changes
/// rarely, and every route calculation would otherwise pay for it again.
class HttpRouteGraphRepository implements RouteGraphRepository {
  static const String _graphPath = '/routing/graph';

  final ApiClient _api;

  NavigationGraph? _cached;

  HttpRouteGraphRepository({required ApiClient api}) : _api = api;

  @override
  Future<NavigationGraph> loadGraph() {
    final cached = _cached;
    if (cached != null) return Future.value(cached);

    return guardApiCall(() async {
      final json = await _api.get<Map<String, dynamic>>(_graphPath);
      final graph = GraphDto.fromJson(json).toDomain();
      _cached = graph;
      return graph;
    });
  }
}
