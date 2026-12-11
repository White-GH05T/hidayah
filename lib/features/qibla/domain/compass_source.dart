import 'dart:async';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_compass/flutter_compass.dart';

/// One compass sample, already referenced to TRUE north.
class CompassReading {
  const CompassReading({required this.heading, this.accuracy});

  /// Degrees clockwise from true north (0–360).
  final double heading;

  /// Estimated error in degrees, if the platform reports one.
  final double? accuracy;

  /// Platforms report ±15° (good) … ±45° (poor); above this we suggest
  /// calibrating.
  bool get needsCalibration => accuracy != null && accuracy! > 30;
}

enum CompassStatus { ok, unavailable, needsLocationPermission }

/// Device heading source. Abstracted so the Qibla screen can be tested and so
/// platform differences live in one place:
///  * iOS reports true heading directly (requires location permission).
///  * Android reports magnetic heading; it is corrected with the local
///    magnetic declination from Android's World Magnetic Model.
abstract interface class CompassSource {
  bool get hasSensor;
  Stream<CompassReading?> readings({required double latitude, required double longitude});
}

class DeviceCompassSource implements CompassSource {
  static const _geomagnetic = MethodChannel('hidayah/geomagnetic');

  @override
  bool get hasSensor => FlutterCompass.events != null;

  @override
  Stream<CompassReading?> readings({required double latitude, required double longitude}) async* {
    final events = FlutterCompass.events;
    if (events == null) return;
    var declination = 0.0;
    if (Platform.isAndroid) {
      try {
        declination = await _geomagnetic.invokeMethod<double>('declination', {
              'latitude': latitude,
              'longitude': longitude,
            }) ??
            0;
      } on PlatformException {
        declination = 0;
      }
    }
    await for (final e in events) {
      final h = e.heading;
      // iOS reports a negative true heading when it cannot determine true north.
      if (h == null || h.isNaN || (Platform.isIOS && h < 0)) {
        yield null;
        continue;
      }
      final accuracy = (e.accuracy == null || e.accuracy! < 0) ? null : e.accuracy;
      yield CompassReading(heading: (h + declination + 360) % 360, accuracy: accuracy);
    }
  }
}

/// Implemented by sources that need the user to allow motion sensors with a
/// tap before readings start (Safari on iPhone and iPad).
abstract interface class CompassPermission {
  bool get needsPermission;
  Future<bool> requestPermission();
}
