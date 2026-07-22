import 'package:google_maps_flutter/google_maps_flutter.dart';

/// A searchable location the user can pick as an origin or destination.
class Place {
  final String id;

  /// Short name shown as the primary line of a suggestion.
  final String name;

  /// Secondary line: neighbourhood, city or street.
  final String description;

  final LatLng position;

  const Place({
    required this.id,
    required this.name,
    required this.description,
    required this.position,
  });
}

/// Address lookup.
///
/// The in-memory implementation searches a fixed catalogue; the HTTP one calls
/// a places endpoint. Both are interchangeable from the caller's perspective.
abstract interface class PlacesRepository {
  /// Suggestions for a partial [query]. An empty query returns the most
  /// commonly used places rather than nothing, so the sheet is never blank.
  Future<List<Place>> search(String query);
}
