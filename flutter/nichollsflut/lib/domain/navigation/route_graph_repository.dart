import 'navigation_graph.dart';

abstract class RouteGraphRepository {
  Future<NavigationGraph> loadGraph();
}

