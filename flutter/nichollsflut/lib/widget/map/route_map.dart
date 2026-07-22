import 'dart:async';

import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

import '../../design/app_theme.dart';
import '../../design/tokens/app_motion.dart';
import '../../domain/navigation/navigation_controller.dart';
import '../../domain/navigation/navigation_state.dart';
import '../../il8n/app_localizations.dart';
import '../../infrastructure/navigation/medellin_network.dart';

/// The map surface: route geometry, pins and the simulated vehicle.
///
/// It is a pure view of [NavigationController]. It never plans a route or
/// advances the trip — it only renders whatever state the controller currently
/// holds, which keeps the driving logic testable without a map on screen.
class RouteMap extends StatefulWidget {
  final NavigationController controller;

  /// Raised when a location request fails, so the parent can surface it in
  /// whatever way fits the screen.
  final VoidCallback? onLocationUnavailable;

  const RouteMap({
    super.key,
    required this.controller,
    this.onLocationUnavailable,
  });

  @override
  State<RouteMap> createState() => RouteMapState();
}

class RouteMapState extends State<RouteMap> {
  /// Following the vehicle on every simulation frame would queue up more camera
  /// animations than the platform view can consume; this is the minimum gap
  /// between them.
  static const Duration _cameraThrottle = Duration(milliseconds: 220);

  static const MarkerId _originMarker = MarkerId('origin');
  static const MarkerId _destinationMarker = MarkerId('destination');
  static const MarkerId _vehicleMarker = MarkerId('vehicle');
  static const MarkerId _userMarker = MarkerId('user');

  final Completer<GoogleMapController> _mapController = Completer();

  LatLng? _userPosition;
  RouteStatus _previousStatus = RouteStatus.idle;
  DateTime _lastCameraMove = DateTime.fromMillisecondsSinceEpoch(0);

  @override
  void initState() {
    super.initState();
    widget.controller.addListener(_onNavigationChanged);
  }

  @override
  void dispose() {
    widget.controller.removeListener(_onNavigationChanged);
    super.dispose();
  }

  void _onNavigationChanged() {
    if (!mounted) return;
    final state = widget.controller.value;

    // A freshly planned route should be framed in full; once the trip starts,
    // the camera switches to following the vehicle instead.
    if (state.status == RouteStatus.ready &&
        _previousStatus != RouteStatus.ready) {
      unawaited(_frameRoute(state));
    } else if (state.isMoving) {
      unawaited(_followVehicle(state));
    }

    _previousStatus = state.status;
    setState(() {});
  }

  Future<void> _frameRoute(NavigationState state) async {
    if (!state.hasRoute) return;
    final controller = await _mapController.future;
    final bounds = _boundsOf(state.polyline);
    if (bounds == null) return;
    await controller.animateCamera(CameraUpdate.newLatLngBounds(bounds, 64));
  }

  Future<void> _followVehicle(NavigationState state) async {
    final vehicle = state.vehiclePosition;
    if (vehicle == null) return;

    final now = DateTime.now();
    if (now.difference(_lastCameraMove) < _cameraThrottle) return;
    _lastCameraMove = now;

    final controller = await _mapController.future;
    await controller.moveCamera(
      CameraUpdate.newCameraPosition(
        CameraPosition(
          target: vehicle,
          zoom: 16,
          // Rotating and tilting the camera to match the heading is what makes
          // the playback read as driving rather than as a dot sliding along a
          // line.
          bearing: state.vehicleBearing,
          tilt: 45,
        ),
      ),
    );
  }

  /// Recentres on the device's own position, requesting permission if needed.
  Future<void> goToMyLocation() async {
    final position = await _currentPosition();
    if (position == null) {
      widget.onLocationUnavailable?.call();
      return;
    }

    final target = LatLng(position.latitude, position.longitude);
    if (!mounted) return;
    setState(() => _userPosition = target);

    final controller = await _mapController.future;
    await controller.animateCamera(CameraUpdate.newLatLngZoom(target, 15));
  }

  /// Frames the whole route again after the user has panned away.
  Future<void> recentreOnRoute() => _frameRoute(widget.controller.value);

  Future<Position?> _currentPosition() async {
    if (!await Geolocator.isLocationServiceEnabled()) return null;

    var permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }
    if (permission == LocationPermission.denied ||
        permission == LocationPermission.deniedForever) {
      return null;
    }

    try {
      return await Geolocator.getCurrentPosition();
    } catch (_) {
      return null;
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = widget.controller.value;

    return GoogleMap(
      onMapCreated: (controller) {
        if (!_mapController.isCompleted) _mapController.complete(controller);
      },
      initialCameraPosition: const CameraPosition(
        target: MedellinNetwork.defaultCenter,
        zoom: 13,
      ),
      myLocationEnabled: true,
      myLocationButtonEnabled: false,
      zoomControlsEnabled: false,
      compassEnabled: false,
      // The trip panel covers the bottom of the map; this keeps the controls
      // and the copyright notice clear of it.
      padding: const EdgeInsets.only(bottom: 180, top: 8),
      markers: _buildMarkers(context, state),
      polylines: _buildPolylines(context, state),
    );
  }

  Set<Marker> _buildMarkers(BuildContext context, NavigationState state) {
    final l10n = AppLocalizations.of(context)!;
    final markers = <Marker>{};

    if (_userPosition != null) {
      markers.add(
        Marker(
          markerId: _userMarker,
          position: _userPosition!,
          icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueCyan),
          infoWindow: InfoWindow(title: l10n.myLocation),
        ),
      );
    }

    final origin = state.origin;
    if (origin != null) {
      markers.add(
        Marker(
          markerId: _originMarker,
          position: origin.position,
          icon: BitmapDescriptor.defaultMarkerWithHue(
            BitmapDescriptor.hueGreen,
          ),
          infoWindow: InfoWindow(title: l10n.originPin, snippet: origin.name),
        ),
      );
    }

    final destination = state.destination;
    if (destination != null) {
      markers.add(
        Marker(
          markerId: _destinationMarker,
          position: destination.position,
          infoWindow: InfoWindow(
            title: l10n.destinationPin,
            snippet: destination.name,
          ),
        ),
      );
    }

    // The vehicle only exists once a trip is under way; showing it on a merely
    // planned route would imply movement that has not started.
    final vehicle = state.vehiclePosition;
    if (vehicle != null && state.isTripActive) {
      markers.add(
        Marker(
          markerId: _vehicleMarker,
          position: vehicle,
          rotation: state.vehicleBearing,
          anchor: const Offset(0.5, 0.5),
          flat: true,
          zIndexInt: 10,
          icon: BitmapDescriptor.defaultMarkerWithHue(
            BitmapDescriptor.hueAzure,
          ),
          infoWindow: InfoWindow(title: l10n.vehiclePin),
        ),
      );
    }

    return markers;
  }

  Set<Polyline> _buildPolylines(BuildContext context, NavigationState state) {
    if (!state.hasRoute) return const {};
    final colors = context.colors;

    return {
      // The full route, drawn underneath.
      Polyline(
        polylineId: const PolylineId('route'),
        points: state.polyline,
        color: colors.routeLine,
        width: 6,
        startCap: Cap.roundCap,
        endCap: Cap.roundCap,
        jointType: JointType.round,
      ),
      // The covered section, drawn on top in a muted colour so the remaining
      // distance is readable at a glance.
      if (state.progress > 0)
        Polyline(
          polylineId: const PolylineId('route_travelled'),
          points: state.travelledPolyline,
          color: colors.routeLineTravelled,
          width: 6,
          zIndex: 1,
          startCap: Cap.roundCap,
          endCap: Cap.roundCap,
          jointType: JointType.round,
        ),
    };
  }

  static LatLngBounds? _boundsOf(List<LatLng> points) {
    if (points.length < 2) return null;

    var minLat = points.first.latitude;
    var maxLat = points.first.latitude;
    var minLng = points.first.longitude;
    var maxLng = points.first.longitude;

    for (final point in points.skip(1)) {
      if (point.latitude < minLat) minLat = point.latitude;
      if (point.latitude > maxLat) maxLat = point.latitude;
      if (point.longitude < minLng) minLng = point.longitude;
      if (point.longitude > maxLng) maxLng = point.longitude;
    }

    return LatLngBounds(
      southwest: LatLng(minLat, minLng),
      northeast: LatLng(maxLat, maxLng),
    );
  }
}

/// A circular map control that matches the app's surfaces.
class MapControlButton extends StatelessWidget {
  final IconData icon;
  final String tooltip;
  final VoidCallback onPressed;

  const MapControlButton({
    super.key,
    required this.icon,
    required this.tooltip,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return Tooltip(
      message: tooltip,
      child: Material(
        color: colors.surfaceRaised,
        shape: const CircleBorder(),
        elevation: 3,
        child: InkWell(
          customBorder: const CircleBorder(),
          onTap: onPressed,
          child: SizedBox(
            height: 48,
            width: 48,
            child: Icon(icon, color: colors.textPrimary, size: 22),
          ),
        ),
      ),
    );
  }
}

/// Fades map controls out while the trip is running, so the playback is not
/// competing with buttons the user is not going to press.
class MapControlsFader extends StatelessWidget {
  final bool visible;
  final Widget child;

  const MapControlsFader({
    super.key,
    required this.visible,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return AnimatedOpacity(
      opacity: visible ? 1 : 0,
      duration: AppMotion.duration(context, AppDuration.medium),
      curve: AppCurves.standard,
      child: IgnorePointer(ignoring: !visible, child: child),
    );
  }
}
