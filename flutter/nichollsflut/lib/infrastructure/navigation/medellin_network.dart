import 'package:google_maps_flutter/google_maps_flutter.dart';

import '../../domain/navigation/geo.dart';
import '../../domain/navigation/navigation_edge.dart';
import '../../domain/navigation/navigation_graph.dart';
import '../../domain/navigation/navigation_point.dart';
import '../../domain/navigation/place.dart';

/// The sample road network used while there is no routing backend.
///
/// It models landmarks around Medellín as graph nodes joined by the corridors
/// that actually connect them. The mesh is intentionally not a straight line:
/// several pairs have more than one viable path, so Dijkstra has a real choice
/// to make instead of returning the only option available.
abstract final class MedellinNetwork {
  /// Where the map opens before the user has picked anything.
  static const LatLng defaultCenter = LatLng(6.2442, -75.5812);

  static const Map<String, _NodeSeed> _seeds = {
    'terminal_norte': _NodeSeed(
      'Terminal del Norte',
      'Transport terminal · Aranjuez',
      LatLng(6.2841, -75.5678),
    ),
    'parque_deseos': _NodeSeed(
      'Parque de los Deseos',
      'Public square · Universidad',
      LatLng(6.2695, -75.5657),
    ),
    'jardin_botanico': _NodeSeed(
      'Jardín Botánico',
      'Park · Universidad',
      LatLng(6.2707, -75.5645),
    ),
    'universidad_antioquia': _NodeSeed(
      'Universidad de Antioquia',
      'Campus · Ciudad Universitaria',
      LatLng(6.2679, -75.5686),
    ),
    'prado_centro': _NodeSeed(
      'Prado Centro',
      'Heritage district · Comuna 10',
      LatLng(6.2612, -75.5665),
    ),
    'parque_berrio': _NodeSeed(
      'Parque Berrío',
      'Historic centre · Comuna 10',
      LatLng(6.2518, -75.5686),
    ),
    'museo_antioquia': _NodeSeed(
      'Museo de Antioquia',
      'Museum · Plaza Botero',
      LatLng(6.2529, -75.5695),
    ),
    'estadio': _NodeSeed(
      'Estadio Atanasio Girardot',
      'Stadium · Laureles',
      LatLng(6.2564, -75.5896),
    ),
    'laureles': _NodeSeed(
      'Primer Parque de Laureles',
      'Neighbourhood · Laureles',
      LatLng(6.2455, -75.5931),
    ),
    'pueblito_paisa': _NodeSeed(
      'Pueblito Paisa',
      'Viewpoint · Cerro Nutibara',
      LatLng(6.2308, -75.5786),
    ),
    'belen': _NodeSeed(
      'Belén La Palma',
      'Neighbourhood · Belén',
      LatLng(6.2277, -75.5988),
    ),
    'aeropuerto_olaya': _NodeSeed(
      'Aeropuerto Olaya Herrera',
      'Regional airport · Guayabal',
      LatLng(6.2196, -75.5906),
    ),
    'terminal_sur': _NodeSeed(
      'Terminal del Sur',
      'Transport terminal · Guayabal',
      LatLng(6.2166, -75.5885),
    ),
    'estacion_poblado': _NodeSeed(
      'Estación Poblado',
      'Metro station · El Poblado',
      LatLng(6.2124, -75.5776),
    ),
    'parque_lleras': _NodeSeed(
      'Parque Lleras',
      'Nightlife · El Poblado',
      LatLng(6.2088, -75.5679),
    ),
    'centro_comercial_santafe': _NodeSeed(
      'Centro Comercial Santafé',
      'Shopping centre · El Poblado',
      LatLng(6.1978, -75.5745),
    ),
    'envigado': _NodeSeed(
      'Parque de Envigado',
      'Town square · Envigado',
      LatLng(6.1746, -75.5910),
    ),
  };

  /// Undirected connections. Each pair becomes two directed edges weighted by
  /// the ground distance between its endpoints.
  static const List<(String, String)> _connections = [
    ('terminal_norte', 'parque_deseos'),
    ('parque_deseos', 'jardin_botanico'),
    ('parque_deseos', 'universidad_antioquia'),
    ('jardin_botanico', 'universidad_antioquia'),
    ('universidad_antioquia', 'prado_centro'),
    ('prado_centro', 'parque_berrio'),
    ('parque_berrio', 'museo_antioquia'),
    ('parque_berrio', 'pueblito_paisa'),
    ('museo_antioquia', 'estadio'),
    ('estadio', 'laureles'),
    ('estadio', 'universidad_antioquia'),
    ('laureles', 'belen'),
    ('laureles', 'pueblito_paisa'),
    ('pueblito_paisa', 'terminal_sur'),
    ('belen', 'aeropuerto_olaya'),
    ('aeropuerto_olaya', 'terminal_sur'),
    ('terminal_sur', 'estacion_poblado'),
    ('estacion_poblado', 'parque_lleras'),
    ('estacion_poblado', 'centro_comercial_santafe'),
    ('parque_lleras', 'centro_comercial_santafe'),
    ('centro_comercial_santafe', 'envigado'),
  ];

  /// Builds the weighted, bidirectional graph.
  static NavigationGraph buildGraph() {
    final nodes = <String, NavigationPoint>{
      for (final entry in _seeds.entries)
        entry.key: NavigationPoint(
          id: entry.key,
          position: entry.value.position,
          label: entry.value.name,
        ),
    };

    final adjacency = <String, List<NavigationEdge>>{};
    for (final (from, to) in _connections) {
      final origin = nodes[from];
      final target = nodes[to];
      if (origin == null || target == null) continue;

      final weight = Geo.distance(origin.position, target.position);
      adjacency
          .putIfAbsent(from, () => [])
          .add(NavigationEdge(fromId: from, toId: to, weight: weight));
      adjacency
          .putIfAbsent(to, () => [])
          .add(NavigationEdge(fromId: to, toId: from, weight: weight));
    }

    return NavigationGraph(nodes: nodes, adjacencyList: adjacency);
  }

  /// The same landmarks exposed as searchable places.
  static List<Place> places() {
    return [
      for (final entry in _seeds.entries)
        Place(
          id: entry.key,
          name: entry.value.name,
          description: entry.value.description,
          position: entry.value.position,
        ),
    ];
  }
}

class _NodeSeed {
  final String name;
  final String description;
  final LatLng position;

  const _NodeSeed(this.name, this.description, this.position);
}
