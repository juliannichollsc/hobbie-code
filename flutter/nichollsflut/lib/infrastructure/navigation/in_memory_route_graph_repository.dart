import '../../domain/navigation/navigation_graph.dart';
import '../../domain/navigation/route_graph_repository.dart';
import 'medellin_network.dart';

/// [RouteGraphRepository] over the bundled sample network.
///
/// The graph is built lazily and then reused: it is immutable, so rebuilding it
/// per route calculation would be pure waste.
class InMemoryRouteGraphRepository implements RouteGraphRepository {
  late final NavigationGraph _graph = MedellinNetwork.buildGraph();

  @override
  Future<NavigationGraph> loadGraph() async => _graph;
}
