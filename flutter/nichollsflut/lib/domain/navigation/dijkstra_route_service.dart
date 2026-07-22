import 'navigation_graph.dart';
import 'navigation_path.dart';
import 'navigation_point.dart';

abstract class DijkstraRouteService {
  Future<NavigationPath?> compute(
    NavigationGraph graph,
    NavigationPoint origin,
    NavigationPoint destination,
  );
}

