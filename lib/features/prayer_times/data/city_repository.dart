import 'package:flutter/services.dart';

import '../domain/prayer_calculator.dart';
import '../domain/prayer_models.dart';

/// Offline city list (GeoNames cities15000, CC BY 4.0), sorted by population.
class CityRepository {
  CityRepository(this._bundle);

  final AssetBundle _bundle;
  static const asset = 'assets/data/cities.tsv';

  List<_City>? _cities;

  Future<List<_City>> _load() async {
    if (_cities != null) return _cities!;
    final raw = await _bundle.loadString(asset);
    final list = <_City>[];
    for (final line in raw.split('\n')) {
      if (line.isEmpty || line.startsWith('#')) continue;
      final p = line.split('\t');
      if (p.length < 9) continue;
      list.add(_City(p[0], p[1], p[2], p[3], p[4], double.parse(p[5]), double.parse(p[6]), p[7], int.tryParse(p[8]) ?? 0));
    }
    return _cities = list;
  }

  static String _fold(String s) => s.toLowerCase().replaceAll(RegExp(r'[^a-z0-9\u0080-￿]'), '');

  /// Cities whose name starts with (then contains) [query]; most populous first.
  Future<List<SavedLocation>> search(String query, {int limit = 40}) async {
    final q = _fold(query.trim());
    if (q.length < 2) return const [];
    final cities = await _load();
    final starts = <_City>[], contains = <_City>[];
    for (final c in cities) {
      final name = _fold(c.name), ascii = _fold(c.ascii);
      if (name.startsWith(q) || ascii.startsWith(q)) {
        starts.add(c);
      } else if (contains.length < limit && (name.contains(q) || ascii.contains(q))) {
        contains.add(c);
      }
      if (starts.length >= limit) break;
    }
    return [...starts, ...contains].take(limit).map((c) => c.toLocation(LocationSource.manual)).toList();
  }

  /// City used to name a GPS position and pick its timezone: the most
  /// populous listed city within [metroKm] (so a point inside a metropolis is
  /// named after the city, not a neighbourhood listed separately), otherwise
  /// the nearest one. Returns the distance to the chosen city.
  Future<(SavedLocation, double)?> nearest(double latitude, double longitude, {double metroKm = 25}) async {
    final cities = await _load();
    _City? nearest, largest;
    var nearestKm = double.infinity, largestKm = double.infinity;
    for (final c in cities) {
      // Cheap pre-filter before the exact distance.
      if ((c.lat - latitude).abs() > 3 || (c.lng - longitude).abs() > 3) continue;
      final km = QiblaMath.haversineKm(latitude, longitude, c.lat, c.lng);
      if (km < nearestKm) {
        nearestKm = km;
        nearest = c;
      }
      if (km <= metroKm && (largest == null || c.population > largest.population)) {
        largest = c;
        largestKm = km;
      }
    }
    if (largest != null) return (largest.toLocation(LocationSource.gps), largestKm);
    return nearest == null ? null : (nearest.toLocation(LocationSource.gps), nearestKm);
  }
}

class _City {
  _City(this.name, this.ascii, this.region, this.countryCode, this.countryName, this.lat, this.lng, this.timezone,
      this.population);

  final String name, ascii, region, countryCode, countryName, timezone;
  final double lat, lng;
  final int population;

  SavedLocation toLocation(LocationSource source) => SavedLocation(
        name: name,
        region: region,
        countryCode: countryCode,
        countryName: countryName,
        latitude: lat,
        longitude: lng,
        timezone: timezone,
        source: source,
      );
}
