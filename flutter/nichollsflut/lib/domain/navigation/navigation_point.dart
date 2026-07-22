import 'package:google_maps_flutter/google_maps_flutter.dart';

class NavigationPoint {
  final String id;
  final LatLng position;
  final String label;

  const NavigationPoint({
    required this.id,
    required this.position,
    required this.label,
  });
}

