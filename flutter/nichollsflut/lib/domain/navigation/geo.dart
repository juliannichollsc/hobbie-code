import 'dart:math' as math;

import 'package:google_maps_flutter/google_maps_flutter.dart';

/// Spherical geometry helpers shared by routing, the graph and the simulator.
///
/// Distances are metres and bearings are degrees clockwise from north, which is
/// the convention `GoogleMap`'s camera and marker rotation already use.
abstract final class Geo {
  static const double earthRadiusMeters = 6371000;

  static double _toRadians(double degrees) => degrees * math.pi / 180;

  static double _toDegrees(double radians) => radians * 180 / math.pi;

  /// Great-circle distance between two coordinates, in metres.
  ///
  /// Used as the edge weight so "shortest path" means shortest on the ground
  /// rather than shortest in raw degrees, which would distort with latitude.
  static double distance(LatLng a, LatLng b) {
    final lat1 = _toRadians(a.latitude);
    final lat2 = _toRadians(b.latitude);
    final deltaLat = _toRadians(b.latitude - a.latitude);
    final deltaLng = _toRadians(b.longitude - a.longitude);

    final h = math.sin(deltaLat / 2) * math.sin(deltaLat / 2) +
        math.cos(lat1) *
            math.cos(lat2) *
            math.sin(deltaLng / 2) *
            math.sin(deltaLng / 2);

    return 2 * earthRadiusMeters * math.asin(math.min(1, math.sqrt(h)));
  }

  /// Total length of a polyline, in metres.
  static double pathLength(List<LatLng> points) {
    var total = 0.0;
    for (var i = 1; i < points.length; i++) {
      total += distance(points[i - 1], points[i]);
    }
    return total;
  }

  /// Position at fraction [t] (0–1) of the way from [a] to [b].
  ///
  /// Linear interpolation is accurate enough at the distances between adjacent
  /// graph nodes, and avoids the cost of a spherical interpolation on every
  /// simulation frame.
  static LatLng lerp(LatLng a, LatLng b, double t) {
    final clamped = t.clamp(0.0, 1.0);
    return LatLng(
      a.latitude + (b.latitude - a.latitude) * clamped,
      a.longitude + (b.longitude - a.longitude) * clamped,
    );
  }

  /// Initial bearing from [a] to [b], in degrees clockwise from north.
  ///
  /// Drives the heading of the vehicle marker and the camera during
  /// simulated navigation.
  static double bearing(LatLng a, LatLng b) {
    final lat1 = _toRadians(a.latitude);
    final lat2 = _toRadians(b.latitude);
    final deltaLng = _toRadians(b.longitude - a.longitude);

    final y = math.sin(deltaLng) * math.cos(lat2);
    final x = math.cos(lat1) * math.sin(lat2) -
        math.sin(lat1) * math.cos(lat2) * math.cos(deltaLng);

    return (_toDegrees(math.atan2(y, x)) + 360) % 360;
  }

  /// Smallest bounding box containing every point in [points].
  ///
  /// Returns null for fewer than two points, where `newLatLngBounds` would
  /// throw rather than frame anything useful.
  static LatLngBounds? boundsOf(List<LatLng> points) {
    if (points.length < 2) return null;

    var minLat = points.first.latitude;
    var maxLat = points.first.latitude;
    var minLng = points.first.longitude;
    var maxLng = points.first.longitude;

    for (final point in points.skip(1)) {
      minLat = math.min(minLat, point.latitude);
      maxLat = math.max(maxLat, point.latitude);
      minLng = math.min(minLng, point.longitude);
      maxLng = math.max(maxLng, point.longitude);
    }

    return LatLngBounds(
      southwest: LatLng(minLat, minLng),
      northeast: LatLng(maxLat, maxLng),
    );
  }

  /// Formats a distance for display: metres below a kilometre, then kilometres
  /// with one decimal.
  static String formatDistance(double meters) {
    if (meters < 1000) return '${meters.round()} m';
    return '${(meters / 1000).toStringAsFixed(1)} km';
  }

  /// Formats a duration as `h m` or `m`, dropping the seconds that would only
  /// add noise to an estimate.
  static String formatDuration(Duration duration) {
    final totalMinutes = duration.inMinutes;
    if (totalMinutes < 60) return '$totalMinutes min';
    final hours = totalMinutes ~/ 60;
    final minutes = totalMinutes % 60;
    return minutes == 0 ? '$hours h' : '$hours h $minutes min';
  }
}
