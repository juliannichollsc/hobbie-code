import 'package:google_maps_flutter/google_maps_flutter.dart';

import '../../domain/navigation/navigation_edge.dart';
import '../../domain/navigation/navigation_graph.dart';
import '../../domain/navigation/navigation_point.dart';
import '../../domain/navigation/place.dart';

/// Wire format for a place suggestion.
class PlaceDto {
  final String id;
  final String name;
  final String description;
  final double latitude;
  final double longitude;

  const PlaceDto({
    required this.id,
    required this.name,
    required this.description,
    required this.latitude,
    required this.longitude,
  });

  factory PlaceDto.fromJson(Map<String, dynamic> json) {
    return PlaceDto(
      id: json['id']?.toString() ?? '',
      name: json['name'] as String? ?? '',
      description: json['description'] as String? ?? '',
      latitude: (json['lat'] as num?)?.toDouble() ?? 0,
      longitude: (json['lng'] as num?)?.toDouble() ?? 0,
    );
  }

  Place toDomain() => Place(
        id: id,
        name: name,
        description: description,
        position: LatLng(latitude, longitude),
      );
}

/// Wire format for a routing graph node.
class GraphNodeDto {
  final String id;
  final String label;
  final double latitude;
  final double longitude;

  const GraphNodeDto({
    required this.id,
    required this.label,
    required this.latitude,
    required this.longitude,
  });

  factory GraphNodeDto.fromJson(Map<String, dynamic> json) {
    return GraphNodeDto(
      id: json['id']?.toString() ?? '',
      label: json['label'] as String? ?? '',
      latitude: (json['lat'] as num?)?.toDouble() ?? 0,
      longitude: (json['lng'] as num?)?.toDouble() ?? 0,
    );
  }

  NavigationPoint toDomain() => NavigationPoint(
        id: id,
        position: LatLng(latitude, longitude),
        label: label,
      );
}

/// Wire format for a directed, weighted edge.
class GraphEdgeDto {
  final String from;
  final String to;
  final double weight;

  const GraphEdgeDto({
    required this.from,
    required this.to,
    required this.weight,
  });

  factory GraphEdgeDto.fromJson(Map<String, dynamic> json) {
    return GraphEdgeDto(
      from: json['from']?.toString() ?? '',
      to: json['to']?.toString() ?? '',
      weight: (json['weight'] as num?)?.toDouble() ?? 0,
    );
  }

  NavigationEdge toDomain() =>
      NavigationEdge(fromId: from, toId: to, weight: weight);
}

/// Wire format for the whole graph, plus the assembly into the domain model.
class GraphDto {
  final List<GraphNodeDto> nodes;
  final List<GraphEdgeDto> edges;

  const GraphDto({required this.nodes, required this.edges});

  factory GraphDto.fromJson(Map<String, dynamic> json) {
    final nodes = (json['nodes'] as List<dynamic>? ?? const [])
        .whereType<Map<String, dynamic>>()
        .map(GraphNodeDto.fromJson)
        .toList();
    final edges = (json['edges'] as List<dynamic>? ?? const [])
        .whereType<Map<String, dynamic>>()
        .map(GraphEdgeDto.fromJson)
        .toList();
    return GraphDto(nodes: nodes, edges: edges);
  }

  /// Builds the adjacency list the routing service expects. Edges that point at
  /// an unknown node are dropped rather than crashing the traversal.
  NavigationGraph toDomain() {
    final domainNodes = <String, NavigationPoint>{
      for (final node in nodes) node.id: node.toDomain(),
    };

    final adjacency = <String, List<NavigationEdge>>{};
    for (final edge in edges) {
      if (!domainNodes.containsKey(edge.from) ||
          !domainNodes.containsKey(edge.to)) {
        continue;
      }
      adjacency.putIfAbsent(edge.from, () => []).add(edge.toDomain());
    }

    return NavigationGraph(nodes: domainNodes, adjacencyList: adjacency);
  }
}
