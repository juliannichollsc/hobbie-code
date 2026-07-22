import 'package:google_maps_flutter/google_maps_flutter.dart';

import 'navigation_path.dart';
import 'place.dart';

/// Where the journey currently is.
enum RouteStatus {
  /// Nothing planned yet.
  idle,

  /// Origin and destination chosen, route being computed.
  planning,

  /// A route exists and is drawn, but the trip has not started.
  ready,

  /// The simulated trip is advancing.
  navigating,

  /// The simulated trip is held at its current position.
  paused,

  /// The vehicle reached the destination.
  arrived,

  /// Planning failed; [NavigationState.errorKey] says why.
  failed,
}

/// Everything the map and the trip panel need to render, in one immutable
/// value.
///
/// Keeping this as a single object means the UI can never observe a
/// half-updated trip — for example a new destination paired with the previous
/// route's polyline.
class NavigationState {
  final RouteStatus status;

  final Place? origin;
  final Place? destination;

  /// The nodes Dijkstra selected.
  final NavigationPath? path;

  /// The route geometry drawn on the map.
  final List<LatLng> polyline;

  /// Ground length of [polyline], in metres.
  final double distanceMeters;

  /// Travel time estimated from [distanceMeters] at city speed.
  final Duration estimatedDuration;

  /// How much of the route has been covered, 0–1.
  final double progress;

  /// Where the vehicle marker sits right now.
  final LatLng? vehiclePosition;

  /// Heading of the vehicle marker, degrees clockwise from north.
  final double vehicleBearing;

  /// Localisation key describing a planning failure.
  final String? errorKey;

  const NavigationState({
    this.status = RouteStatus.idle,
    this.origin,
    this.destination,
    this.path,
    this.polyline = const [],
    this.distanceMeters = 0,
    this.estimatedDuration = Duration.zero,
    this.progress = 0,
    this.vehiclePosition,
    this.vehicleBearing = 0,
    this.errorKey,
  });

  bool get hasRoute => polyline.length >= 2;

  bool get isPlanning => status == RouteStatus.planning;

  /// True while the trip is advancing on its own.
  bool get isMoving => status == RouteStatus.navigating;

  /// True once a trip has begun, whether or not it is currently advancing.
  bool get isTripActive =>
      status == RouteStatus.navigating ||
      status == RouteStatus.paused ||
      status == RouteStatus.arrived;

  /// Distance still ahead of the vehicle.
  double get remainingMeters => distanceMeters * (1 - progress);

  /// Time still ahead of the vehicle.
  Duration get remainingDuration => Duration(
        milliseconds:
            (estimatedDuration.inMilliseconds * (1 - progress)).round(),
      );

  /// The already-covered portion of [polyline], drawn in a muted colour so the
  /// user can see at a glance how much of the trip is behind them.
  List<LatLng> get travelledPolyline {
    if (!hasRoute || progress <= 0) return const [];
    final vehicle = vehiclePosition;
    if (vehicle == null) return const [];

    final covered = <LatLng>[];
    final lastIndex = (progress * (polyline.length - 1)).floor();
    for (var i = 0; i <= lastIndex && i < polyline.length; i++) {
      covered.add(polyline[i]);
    }
    covered.add(vehicle);
    return covered;
  }

  NavigationState copyWith({
    RouteStatus? status,
    Place? origin,
    Place? destination,
    NavigationPath? path,
    List<LatLng>? polyline,
    double? distanceMeters,
    Duration? estimatedDuration,
    double? progress,
    LatLng? vehiclePosition,
    double? vehicleBearing,
    String? errorKey,
    bool clearError = false,
  }) {
    return NavigationState(
      status: status ?? this.status,
      origin: origin ?? this.origin,
      destination: destination ?? this.destination,
      path: path ?? this.path,
      polyline: polyline ?? this.polyline,
      distanceMeters: distanceMeters ?? this.distanceMeters,
      estimatedDuration: estimatedDuration ?? this.estimatedDuration,
      progress: progress ?? this.progress,
      vehiclePosition: vehiclePosition ?? this.vehiclePosition,
      vehicleBearing: vehicleBearing ?? this.vehicleBearing,
      errorKey: clearError ? null : (errorKey ?? this.errorKey),
    );
  }
}
