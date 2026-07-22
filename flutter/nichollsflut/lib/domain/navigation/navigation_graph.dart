import 'navigation_edge.dart';
import 'navigation_point.dart';

class NavigationGraph {
  final Map<String, NavigationPoint> nodes;
  final Map<String, List<NavigationEdge>> adjacencyList;

  const NavigationGraph({
    required this.nodes,
    required this.adjacencyList,
  });
}

