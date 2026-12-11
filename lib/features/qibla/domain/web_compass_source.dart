import 'dart:async';
import 'dart:js_interop';
import 'dart:js_interop_unsafe';

import 'package:web/web.dart' as web;

import 'compass_source.dart';

CompassSource createWebCompassSource() => WebCompassSource();

/// Compass in the browser, from device-orientation events:
///  * Safari (iOS) reports `webkitCompassHeading` and its accuracy, after the
///    user allows motion sensors with a tap ([CompassPermission]).
///  * Chrome (Android) reports `deviceorientationabsolute`, whose `alpha` is
///    counter-clockwise from north.
/// Browsers report magnetic north; the local declination is small in most of
/// the world and the accuracy notice still applies.
class WebCompassSource implements CompassSource, CompassPermission {
  static bool _granted = false;

  static JSObject? get _eventClass => web.window.getProperty<JSObject?>('DeviceOrientationEvent'.toJS);

  static bool get _iosPermissionApi => _eventClass?.has('requestPermission') ?? false;

  @override
  bool get hasSensor => _eventClass != null && web.window.navigator.maxTouchPoints > 0;

  @override
  bool get needsPermission => _iosPermissionApi && !_granted;

  @override
  Future<bool> requestPermission() async {
    if (!_iosPermissionApi) return true;
    try {
      final result = await _eventClass!.callMethod<JSPromise<JSString>>('requestPermission'.toJS).toDart;
      _granted = result.toDart == 'granted';
    } catch (_) {
      _granted = false;
    }
    return _granted;
  }

  @override
  Stream<CompassReading?> readings({required double latitude, required double longitude}) {
    final absolute = web.window.has('ondeviceorientationabsolute');
    final eventName = absolute ? 'deviceorientationabsolute' : 'deviceorientation';
    late final StreamController<CompassReading?> controller;
    final listener = ((web.DeviceOrientationEvent e) {
      final ios = e.getProperty<JSAny?>('webkitCompassHeading'.toJS);
      if (ios.isA<JSNumber>()) {
        final heading = (ios as JSNumber).toDartDouble;
        final acc = e.getProperty<JSAny?>('webkitCompassAccuracy'.toJS);
        final accuracy = acc.isA<JSNumber>() ? (acc as JSNumber).toDartDouble : null;
        controller.add(heading < 0
            ? null
            : CompassReading(heading: heading % 360, accuracy: accuracy == null || accuracy < 0 ? null : accuracy));
        return;
      }
      final alpha = e.alpha;
      if (alpha == null || !(absolute || e.absolute)) {
        controller.add(null);
        return;
      }
      final screenAngle = web.window.screen.orientation.angle;
      controller.add(CompassReading(heading: (360 - alpha + screenAngle) % 360));
    }).toJS;
    controller = StreamController<CompassReading?>(
      onListen: () => web.window.addEventListener(eventName, listener),
      onCancel: () => web.window.removeEventListener(eventName, listener),
    );
    return controller.stream;
  }
}
