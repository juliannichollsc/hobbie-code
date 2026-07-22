import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

import 'geo.dart';

/// A sample taken from the route while the simulated trip advances.
class RouteSample {
  /// Fraction of the total route covered, 0–1.
  final double progress;

  /// Interpolated position along the polyline.
  final LatLng position;

  /// Heading toward the next point, degrees clockwise from north.
  final double bearing;

  const RouteSample({
    required this.progress,
    required this.position,
    required this.bearing,
  });
}

/// Drives a marker along a polyline to simulate driving the route.
///
/// The simulator works in *distance* rather than in polyline indices: progress
/// is a fraction of the route's total length, so the marker moves at a constant
/// speed whether the next node is 80 m or 3 km away. Without that, the marker
/// would crawl across long segments and jump across short ones.
class RouteSimulator {
  /// Roughly the average speed of city traffic, used to derive the ETA the user
  /// is shown.
  static const double averageSpeedKmh = 32;

  /// How much faster the simulation runs than the estimated trip. A 25-minute
  /// route should be watchable in well under a minute.
  static const double timeScale = 90;

  /// Bounds on the simulated playback so very short routes are still followable
  /// and very long ones do not outstay their welcome.
  static const Duration minPlayback = Duration(seconds: 8);
  static const Duration maxPlayback = Duration(seconds: 40);

  /// ~60 fps. Marker updates any faster would be dropped by the map anyway.
  static const Duration _tick = Duration(milliseconds: 16);

  final List<LatLng> _points;

  /// Cumulative distance from the first point to each point, in metres.
  final List<double> _cumulative;

  final double _totalMeters;
  final Duration _playback;
  final void Function(RouteSample sample) _onSample;
  final VoidCallback _onArrived;

  Timer? _timer;

  /// Progress already banked by previous play sessions, so pausing and resuming
  /// continues from where the vehicle stopped.
  double _baseProgress = 0;
  final Stopwatch _stopwatch = Stopwatch();

  RouteSimulator._({
    required List<LatLng> points,
    required List<double> cumulative,
    required double totalMeters,
    required Duration playback,
    required void Function(RouteSample) onSample,
    required VoidCallback onArrived,
  })  : _points = points,
        _cumulative = cumulative,
        _totalMeters = totalMeters,
        _playback = playback,
        _onSample = onSample,
        _onArrived = onArrived;

  /// Builds a simulator for [points], or null if there is nothing to traverse.
  static RouteSimulator? forRoute({
    required List<LatLng> points,
    required Duration estimatedDuration,
    required void Function(RouteSample sample) onSample,
    required VoidCallback onArrived,
  }) {
    if (points.length < 2) return null;

    final cumulative = <double>[0];
    var total = 0.0;
    for (var i = 1; i < points.length; i++) {
      total += Geo.distance(points[i - 1], points[i]);
      cumulative.add(total);
    }
    if (total <= 0) return null;

    final scaled = Duration(
      milliseconds: (estimatedDuration.inMilliseconds / timeScale).round(),
    );
    final playback = Duration(
      milliseconds: scaled.inMilliseconds.clamp(
        minPlayback.inMilliseconds,
        maxPlayback.inMilliseconds,
      ),
    );

    return RouteSimulator._(
      points: points,
      cumulative: cumulative,
      totalMeters: total,
      playback: playback,
      onSample: onSample,
      onArrived: onArrived,
    );
  }

  /// Travel time a driver would actually experience on this route.
  static Duration estimateDuration(double meters) {
    final hours = meters / 1000 / averageSpeedKmh;
    return Duration(milliseconds: (hours * 3600 * 1000).round());
  }

  bool get isRunning => _timer != null;

  /// Starts, or resumes after [pause].
  void play() {
    if (isRunning) return;
    _stopwatch.start();
    _timer = Timer.periodic(_tick, (_) => _onTick());
  }

  /// Freezes the vehicle where it is, banking the progress made so far.
  void pause() {
    if (!isRunning) return;
    _timer?.cancel();
    _timer = null;
    _stopwatch.stop();
    _baseProgress = _currentProgress();
    _stopwatch.reset();
  }

  /// Returns the vehicle to the start of the route.
  void reset() {
    _timer?.cancel();
    _timer = null;
    _stopwatch
      ..stop()
      ..reset();
    _baseProgress = 0;
    _onSample(sampleAt(0));
  }

  void dispose() {
    _timer?.cancel();
    _timer = null;
    _stopwatch.stop();
  }

  void _onTick() {
    final progress = _currentProgress();
    _onSample(sampleAt(progress));

    if (progress >= 1) {
      _timer?.cancel();
      _timer = null;
      _stopwatch.stop();
      _baseProgress = 1;
      _onArrived();
    }
  }

  double _currentProgress() {
    final elapsed = _stopwatch.elapsedMilliseconds / _playback.inMilliseconds;
    return (_baseProgress + elapsed).clamp(0.0, 1.0);
  }

  /// Position and heading at [progress] along the route.
  ///
  /// Public so the map can render a scrubbed position without the timer
  /// running, and so the behaviour can be unit-tested directly.
  RouteSample sampleAt(double progress) {
    final clamped = progress.clamp(0.0, 1.0);
    final target = _totalMeters * clamped;

    // Walk to the segment containing `target`. Routes here have tens of
    // points, so a linear scan costs less than maintaining an index.
    var segment = 0;
    while (segment < _cumulative.length - 2 &&
        _cumulative[segment + 1] < target) {
      segment++;
    }

    final segmentStart = _cumulative[segment];
    final segmentLength = _cumulative[segment + 1] - segmentStart;
    final localT =
        segmentLength <= 0 ? 0.0 : (target - segmentStart) / segmentLength;

    final from = _points[segment];
    final to = _points[segment + 1];

    return RouteSample(
      progress: clamped,
      position: Geo.lerp(from, to, localT),
      bearing: Geo.bearing(from, to),
    );
  }
}
