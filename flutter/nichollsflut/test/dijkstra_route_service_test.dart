import 'package:flutter_test/flutter_test.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:nichollsflut/domain/navigation/navigation_edge.dart';
import 'package:nichollsflut/domain/navigation/navigation_graph.dart';
import 'package:nichollsflut/domain/navigation/navigation_path.dart';
import 'package:nichollsflut/domain/navigation/navigation_point.dart';
import 'package:nichollsflut/infrastructure/navigation/dijkstra_route_service_impl.dart';
import 'package:nichollsflut/infrastructure/navigation/medellin_network.dart';

/// Builds a graph from an explicit edge list so each test states exactly the
/// topology it depends on.
NavigationGraph graphOf(
  List<String> ids,
  List<(String from, String to, double weight)> edges,
) {
  final nodes = <String, NavigationPoint>{
    for (final id in ids)
      id: NavigationPoint(id: id, position: const LatLng(0, 0), label: id),
  };

  final adjacency = <String, List<NavigationEdge>>{};
  for (final (from, to, weight) in edges) {
    adjacency
        .putIfAbsent(from, () => [])
        .add(NavigationEdge(fromId: from, toId: to, weight: weight));
  }

  return NavigationGraph(nodes: nodes, adjacencyList: adjacency);
}

void main() {
  late DijkstraRouteServiceImpl service;

  setUp(() => service = DijkstraRouteServiceImpl());

  List<String> idsOf(NavigationPath path) =>
      path.points.map((point) => point.id).toList();

  group('DijkstraRouteServiceImpl', () {
    test('prefers the cheaper multi-hop path over the direct expensive edge',
        () async {
      // a→c costs 10 directly, but 1+1 through b.
      final graph = graphOf(
        ['a', 'b', 'c'],
        [('a', 'b', 1), ('b', 'c', 1), ('a', 'c', 10)],
      );

      final path = await service.compute(
        graph,
        graph.nodes['a']!,
        graph.nodes['c']!,
      );

      expect(idsOf(path!), ['a', 'b', 'c']);
      expect(path.totalWeight, 2);
    });

    test('returns null when no path connects the endpoints', () async {
      final graph = graphOf(['a', 'b', 'c'], [('a', 'b', 1)]);

      final path = await service.compute(
        graph,
        graph.nodes['a']!,
        graph.nodes['c']!,
      );

      expect(path, isNull);
    });

    test('returns a single-point path of zero weight for identical endpoints',
        () async {
      final graph = graphOf(['a', 'b'], [('a', 'b', 1)]);

      final path = await service.compute(
        graph,
        graph.nodes['a']!,
        graph.nodes['a']!,
      );

      expect(idsOf(path!), ['a']);
      expect(path.totalWeight, 0);
    });

    test('returns null when an endpoint is not part of the graph', () async {
      final graph = graphOf(['a', 'b'], [('a', 'b', 1)]);
      const stranger = NavigationPoint(
        id: 'z',
        position: LatLng(0, 0),
        label: 'z',
      );

      expect(
        await service.compute(graph, graph.nodes['a']!, stranger),
        isNull,
      );
    });

    test('crosses the sample network end to end', () async {
      final graph = MedellinNetwork.buildGraph();

      final path = await service.compute(
        graph,
        graph.nodes['terminal_norte']!,
        graph.nodes['envigado']!,
      );

      expect(path, isNotNull);
      expect(path!.points.first.id, 'terminal_norte');
      expect(path.points.last.id, 'envigado');
      // The two ends are far apart, so the route has to hop through the middle
      // of the network rather than taking a single edge.
      expect(path.points.length, greaterThan(4));
      expect(path.totalWeight, greaterThan(0));
    });

    test('the sample network is bidirectional', () async {
      final graph = MedellinNetwork.buildGraph();

      final forward = await service.compute(
        graph,
        graph.nodes['estadio']!,
        graph.nodes['parque_lleras']!,
      );
      final backward = await service.compute(
        graph,
        graph.nodes['parque_lleras']!,
        graph.nodes['estadio']!,
      );

      expect(forward, isNotNull);
      expect(backward, isNotNull);
      expect(backward!.totalWeight, closeTo(forward!.totalWeight, 0.001));
      expect(idsOf(backward), idsOf(forward).reversed.toList());
    });
  });
}
