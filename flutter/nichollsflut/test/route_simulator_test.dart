import 'package:flutter_test/flutter_test.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:nichollsflut/domain/navigation/geo.dart';
import 'package:nichollsflut/domain/navigation/route_simulator.dart';

void main() {
  // A route whose first leg is far longer than its second, which is what
  // exposes index-based interpolation as wrong.
  final unevenRoute = <LatLng>[
    const LatLng(6.20, -75.60),
    const LatLng(6.30, -75.60),
    const LatLng(6.31, -75.60),
  ];

  RouteSimulator build(List<LatLng> points) {
    final simulator = RouteSimulator.forRoute(
      points: points,
      estimatedDuration: const Duration(minutes: 10),
      onSample: (_) {},
      onArrived: () {},
    );
    expect(simulator, isNotNull);
    return simulator!;
  }

  group('RouteSimulator.forRoute', () {
    test('rejects routes with nothing to traverse', () {
      expect(
        RouteSimulator.forRoute(
          points: [const LatLng(6.2, -75.6)],
          estimatedDuration: Duration.zero,
          onSample: (_) {},
          onArrived: () {},
        ),
        isNull,
      );
    });

    test('rejects a route whose points are all the same place', () {
      expect(
        RouteSimulator.forRoute(
          points: [const LatLng(6.2, -75.6), const LatLng(6.2, -75.6)],
          estimatedDuration: Duration.zero,
          onSample: (_) {},
          onArrived: () {},
        ),
        isNull,
      );
    });
  });

  group('RouteSimulator.sampleAt', () {
    test('starts at the origin and ends at the destination', () {
      final simulator = build(unevenRoute);

      expect(simulator.sampleAt(0).position.latitude, closeTo(6.20, 1e-9));
      expect(simulator.sampleAt(1).position.latitude, closeTo(6.31, 1e-9));
    });

    test('clamps progress outside 0–1', () {
      final simulator = build(unevenRoute);

      expect(simulator.sampleAt(-5).progress, 0);
      expect(simulator.sampleAt(5).progress, 1);
    });

    test('advances by distance, not by polyline index', () {
      final simulator = build(unevenRoute);

      // The first leg is ~11 km of a ~12 km route, so halfway along the route
      // must still be inside it — an index-based walk would already be on the
      // second leg.
      final midpoint = simulator.sampleAt(0.5).position;

      expect(midpoint.latitude, greaterThan(6.20));
      expect(midpoint.latitude, lessThan(6.30));
    });

    test('covers half the ground distance at half progress', () {
      final simulator = build(unevenRoute);
      final total = Geo.pathLength(unevenRoute);

      final covered = Geo.distance(
        unevenRoute.first,
        simulator.sampleAt(0.5).position,
      );

      expect(covered, closeTo(total / 2, total * 0.01));
    });

    test('reports a heading along the direction of travel', () {
      final simulator = build(unevenRoute);

      // The route runs due north, so the bearing should be ~0°.
      expect(simulator.sampleAt(0.25).bearing, closeTo(0, 1));
    });
  });

  group('RouteSimulator.estimateDuration', () {
    test('scales linearly with distance', () {
      final short = RouteSimulator.estimateDuration(1000);
      final long = RouteSimulator.estimateDuration(2000);

      expect(long.inMilliseconds, closeTo(short.inMilliseconds * 2, 2));
    });

    test('uses the documented average speed', () {
      // 32 km at 32 km/h is one hour.
      final duration = RouteSimulator.estimateDuration(
        RouteSimulator.averageSpeedKmh * 1000,
      );

      expect(duration.inMinutes, 60);
    });
  });

  group('playback control', () {
    test('reset returns the vehicle to the origin', () {
      var lastProgress = -1.0;
      final simulator = RouteSimulator.forRoute(
        points: unevenRoute,
        estimatedDuration: const Duration(minutes: 10),
        onSample: (sample) => lastProgress = sample.progress,
        onArrived: () {},
      )!;

      simulator.play();
      expect(simulator.isRunning, isTrue);

      simulator.reset();
      expect(simulator.isRunning, isFalse);
      expect(lastProgress, 0);

      simulator.dispose();
    });

    test('pause stops the timer', () {
      final simulator = build(unevenRoute);

      simulator.play();
      simulator.pause();

      expect(simulator.isRunning, isFalse);
      simulator.dispose();
    });
  });
}
