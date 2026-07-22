import 'navigation_point.dart';

class NavigationPath {
  final List<NavigationPoint> points;
  final double totalWeight;

  const NavigationPath({
    required this.points,
    required this.totalWeight,
  });
}

