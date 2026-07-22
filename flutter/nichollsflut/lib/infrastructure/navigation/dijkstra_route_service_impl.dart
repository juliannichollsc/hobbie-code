import 'dart:collection';

import 'package:nichollsflut/domain/navigation/dijkstra_route_service.dart';
import 'package:nichollsflut/domain/navigation/navigation_graph.dart';
import 'package:nichollsflut/domain/navigation/navigation_path.dart';
import 'package:nichollsflut/domain/navigation/navigation_point.dart';

class DijkstraRouteServiceImpl implements DijkstraRouteService {
  @override
  Future<NavigationPath?> compute(
    NavigationGraph graph,
    NavigationPoint origin,
    NavigationPoint destination,
  ) async {
    if (!graph.nodes.containsKey(origin.id) ||
        !graph.nodes.containsKey(destination.id)) {
      return null;
    }
    if (origin.id == destination.id) {
      return NavigationPath(points: [origin], totalWeight: 0);
    }

    final distances = <String, double>{};
    final predecessors = <String, String?>{};
    final visited = <String>{};
    final queue = _MinHeap();

    for (final id in graph.nodes.keys) {
      distances[id] = double.infinity;
      predecessors[id] = null;
    }

    distances[origin.id] = 0;
    queue.insert(origin.id, 0);

    while (queue.isNotEmpty) {
      final current = queue.removeMin();
      if (current == null) {
        break;
      }
      final currentId = current.nodeId;
      if (!visited.add(currentId)) {
        continue;
      }
      if (currentId == destination.id) {
        break;
      }

      final neighbors = graph.adjacencyList[currentId];
      if (neighbors == null) {
        continue;
      }

      final currentDistance = distances[currentId] ?? double.infinity;
      if (currentDistance == double.infinity) {
        continue;
      }

      for (final edge in neighbors) {
        final nextId = edge.toId;
        if (visited.contains(nextId)) {
          continue;
        }
        final candidate = currentDistance + edge.weight;
        final existing = distances[nextId] ?? double.infinity;
        if (candidate < existing) {
          distances[nextId] = candidate;
          predecessors[nextId] = currentId;
          queue.insert(nextId, candidate);
        }
      }
    }

    final totalDistance = distances[destination.id] ?? double.infinity;
    if (totalDistance == double.infinity) {
      return null;
    }

    final pathIds = Queue<String>();
    var currentId = destination.id;
    while (currentId != origin.id) {
      pathIds.addFirst(currentId);
      final predecessor = predecessors[currentId];
      if (predecessor == null) {
        return null;
      }
      currentId = predecessor;
    }
    pathIds.addFirst(origin.id);

    final points = <NavigationPoint>[];
    for (final id in pathIds) {
      final point = graph.nodes[id];
      if (point == null) {
        return null;
      }
      points.add(point);
    }

    return NavigationPath(
      points: points,
      totalWeight: totalDistance,
    );
  }
}

class _HeapNode {
  final String nodeId;
  final double priority;

  const _HeapNode(this.nodeId, this.priority);
}

class _MinHeap {
  final List<_HeapNode> _data = [];

  bool get isNotEmpty => _data.isNotEmpty;

  void insert(String nodeId, double priority) {
    _data.add(_HeapNode(nodeId, priority));
    _bubbleUp(_data.length - 1);
  }

  _HeapNode? removeMin() {
    if (_data.isEmpty) {
      return null;
    }
    final min = _data.first;
    final last = _data.removeLast();
    if (_data.isNotEmpty) {
      _data[0] = last;
      _bubbleDown(0);
    }
    return min;
  }

  void _bubbleUp(int index) {
    while (index > 0) {
      final parent = (index - 1) >> 1;
      if (_data[index].priority >= _data[parent].priority) {
        break;
      }
      final tmp = _data[index];
      _data[index] = _data[parent];
      _data[parent] = tmp;
      index = parent;
    }
  }

  void _bubbleDown(int index) {
    final length = _data.length;
    while (true) {
      final left = (index << 1) + 1;
      final right = left + 1;
      var smallest = index;

      if (left < length &&
          _data[left].priority < _data[smallest].priority) {
        smallest = left;
      }
      if (right < length &&
          _data[right].priority < _data[smallest].priority) {
        smallest = right;
      }
      if (smallest == index) {
        break;
      }
      final tmp = _data[index];
      _data[index] = _data[smallest];
      _data[smallest] = tmp;
      index = smallest;
    }
  }
}

