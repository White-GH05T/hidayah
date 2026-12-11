import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:geolocator/geolocator.dart';

import '../domain/prayer_models.dart';
import 'city_repository.dart';

enum LocationFailure { serviceDisabled, denied, deniedForever, unavailable }

class LocationException implements Exception {
  const LocationException(this.reason);
  final LocationFailure reason;
}

/// Device position -> [SavedLocation]. The place name and timezone come from
/// the nearest city in the offline list (no network needed); if no city is
/// close, the device timezone and raw coordinates are used.
class LocationService {
  LocationService(this._cities);

  final CityRepository _cities;

  Future<SavedLocation> current() async {
    if (!await Geolocator.isLocationServiceEnabled()) {
      throw const LocationException(LocationFailure.serviceDisabled);
    }
    var permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }
    if (permission == LocationPermission.denied) throw const LocationException(LocationFailure.denied);
    if (permission == LocationPermission.deniedForever) {
      throw const LocationException(LocationFailure.deniedForever);
    }

    final Position position;
    try {
      position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(accuracy: LocationAccuracy.medium, timeLimit: Duration(seconds: 20)),
      );
    } catch (_) {
      // Browsers have no last-known position.
      final last = kIsWeb ? null : await Geolocator.getLastKnownPosition();
      if (last == null) throw const LocationException(LocationFailure.unavailable);
      return _fromPosition(last);
    }
    return _fromPosition(position);
  }

  Future<SavedLocation> _fromPosition(Position p) async {
    final nearest = await _cities.nearest(p.latitude, p.longitude);
    final deviceZone = (await FlutterTimezone.getLocalTimezone()).identifier;
    final city = nearest != null && nearest.$2 < 60 ? nearest.$1 : null;
    return SavedLocation(
      name: city?.name ?? '${p.latitude.toStringAsFixed(3)}, ${p.longitude.toStringAsFixed(3)}',
      region: city?.region ?? '',
      countryCode: city?.countryCode ?? '',
      countryName: city?.countryName ?? '',
      // Keep the precise GPS coordinates; only the name comes from the city.
      latitude: p.latitude,
      longitude: p.longitude,
      timezone: city?.timezone ?? deviceZone,
      source: LocationSource.gps,
    );
  }

  Future<void> openSettings() => Geolocator.openAppSettings();
  Future<void> openLocationSettings() => Geolocator.openLocationSettings();
}
