import '../../domain/navigation/place.dart';
import 'medellin_network.dart';

/// [PlacesRepository] over the bundled landmark catalogue.
///
/// Matching is diacritic-insensitive so "jardin" finds "Jardín", and results
/// are ordered by how early the match occurs — a name that *starts* with the
/// query is a better suggestion than one that merely contains it.
class InMemoryPlacesRepository implements PlacesRepository {
  static const Duration _latency = Duration(milliseconds: 180);
  static const int _maxResults = 6;

  final List<Place> _catalogue = MedellinNetwork.places();

  @override
  Future<List<Place>> search(String query) async {
    await Future<void>.delayed(_latency);

    final normalized = _normalize(query);
    if (normalized.isEmpty) {
      return _catalogue.take(_maxResults).toList();
    }

    final matches = <(int rank, Place place)>[];
    for (final place in _catalogue) {
      final nameIndex = _normalize(place.name).indexOf(normalized);
      final descriptionIndex =
          _normalize(place.description).indexOf(normalized);

      if (nameIndex >= 0) {
        matches.add((nameIndex, place));
      } else if (descriptionIndex >= 0) {
        // Description hits rank below every name hit.
        matches.add((descriptionIndex + 1000, place));
      }
    }

    matches.sort((a, b) => a.$1.compareTo(b.$1));
    return matches.take(_maxResults).map((match) => match.$2).toList();
  }

  static const Map<String, String> _accents = {
    'á': 'a',
    'é': 'e',
    'í': 'i',
    'ó': 'o',
    'ú': 'u',
    'ü': 'u',
    'ñ': 'n',
  };

  static String _normalize(String value) {
    var result = value.trim().toLowerCase();
    for (final entry in _accents.entries) {
      result = result.replaceAll(entry.key, entry.value);
    }
    return result;
  }
}
