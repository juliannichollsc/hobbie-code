import 'package:flutter/foundation.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

import 'dijkstra_route_service.dart';
import 'geo.dart';
import 'navigation_point.dart';
import 'navigation_state.dart';
import 'place.dart';
import 'route_graph_repository.dart';
import 'route_simulator.dart';

/// Owns the trip: planning it, drawing it and simulating driving it.
///
/// The controller depends on abstractions only ([RouteGraphRepository],
/// [DijkstraRouteService]), so the same logic runs against the bundled graph or
/// a routing backend without changing. Widgets listen to [value] and never
/// reach past it.
class NavigationController extends ValueNotifier<NavigationState> {
  final RouteGraphRepository _graphRepository;
  final DijkstraRouteService _routeService;

  RouteSimulator? _simulator;

  NavigationController({
    required RouteGraphRepository graphRepository,
    required DijkstraRouteService routeService,
  })  : _graphRepository = graphRepository,
        _routeService = routeService,
        super(const NavigationState());

  /// Computes the shortest route between two places and gets it ready to drive.
  ///
  /// Any trip already in progress is dropped first: planning a new route while
  /// the previous one is still animating would leave the marker travelling a
  /// polyline that is no longer on screen.
  Future<void> planRoute({
    required Place origin,
    required Place destination,
  }) async {
    _disposeSimulator();

    value = NavigationState(
      status: RouteStatus.planning,
      origin: origin,
      destination: destination,
    );

    try {
      final graph = await _graphRepository.loadGraph();

      final originNode = _nearestNode(graph.nodes.values, origin.position);
      final destinationNode =
          _nearestNode(graph.nodes.values, destination.position);

      if (originNode == null || destinationNode == null) {
        _fail('routeNoPathFound');
        return;
      }

      if (originNode.id == destinationNode.id) {
        _fail('routeSameOriginDestination');
        return;
      }

      final path = await _routeService.compute(
        graph,
        originNode,
        destinationNode,
      );

      if (path == null || path.points.length < 2) {
        _fail('routeNoPathFound');
        return;
      }

      // The drawn route starts and ends at what the user actually picked, with
      // the graph nodes in between — otherwise the line would visibly detach
      // from the origin and destination pins.
      final polyline = <LatLng>[
        origin.position,
        ...path.points.map((point) => point.position),
        destination.position,
      ];
      final geometry = _dedupe(polyline);

      final distance = Geo.pathLength(geometry);

      value = value.copyWith(
        status: RouteStatus.ready,
        path: path,
        polyline: geometry,
        distanceMeters: distance,
        estimatedDuration: RouteSimulator.estimateDuration(distance),
        progress: 0,
        vehiclePosition: geometry.first,
        vehicleBearing: Geo.bearing(geometry.first, geometry[1]),
        clearError: true,
      );
    } catch (_) {
      _fail('routePlanningFailed');
    }
  }

  /// Starts the simulated trip, or resumes a paused one.
  void startNavigation() {
    if (!value.hasRoute) return;

    if (value.status == RouteStatus.arrived) {
      restart();
      return;
    }

    _simulator ??= RouteSimulator.forRoute(
      points: value.polyline,
      estimatedDuration: value.estimatedDuration,
      onSample: _onSample,
      onArrived: _onArrived,
    );

    if (_simulator == null) return;

    _simulator!.play();
    value = value.copyWith(status: RouteStatus.navigating);
  }

  /// Holds the vehicle in place without discarding the route.
  void pauseNavigation() {
    if (!value.isMoving) return;
    _simulator?.pause();
    value = value.copyWith(status: RouteStatus.paused);
  }

  /// Sends the vehicle back to the origin, keeping the route on screen.
  void restart() {
    if (!value.hasRoute) return;
    _simulator?.reset();
    value = value.copyWith(
      status: RouteStatus.ready,
      progress: 0,
      vehiclePosition: value.polyline.first,
    );
  }

  /// Clears the route entirely.
  void clear() {
    _disposeSimulator();
    value = const NavigationState();
  }

  @override
  void dispose() {
    _disposeSimulator();
    super.dispose();
  }

  void _onSample(RouteSample sample) {
    value = value.copyWith(
      progress: sample.progress,
      vehiclePosition: sample.position,
      vehicleBearing: sample.bearing,
    );
  }

  void _onArrived() {
    value = value.copyWith(
      status: RouteStatus.arrived,
      progress: 1,
      vehiclePosition: value.polyline.isEmpty ? null : value.polyline.last,
    );
  }

  void _fail(String errorKey) {
    value = value.copyWith(status: RouteStatus.failed, errorKey: errorKey);
  }

  void _disposeSimulator() {
    _simulator?.dispose();
    _simulator = null;
  }

  /// The graph node closest to [position] on the ground.
  ///
  /// Places the user picks do not have to be graph nodes themselves, so the
  /// route is computed between whichever nodes sit nearest to them.
  static NavigationPoint? _nearestNode(
    Iterable<NavigationPoint> nodes,
    LatLng position,
  ) {
    NavigationPoint? best;
    var bestDistance = double.infinity;

    for (final node in nodes) {
      final distance = Geo.distance(node.position, position);
      if (distance < bestDistance) {
        bestDistance = distance;
        best = node;
      }
    }
    return best;
  }

  /// Drops consecutive duplicates, which would otherwise create zero-length
  /// segments the simulator has to skip over.
  static List<LatLng> _dedupe(List<LatLng> points) {
    final result = <LatLng>[];
    for (final point in points) {
      if (result.isEmpty || Geo.distance(result.last, point) > 1) {
        result.add(point);
      }
    }
    return result;
  }
}
