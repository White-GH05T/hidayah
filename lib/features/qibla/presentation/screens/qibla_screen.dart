import 'dart:async';

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/routing/app_router.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../prayer_times/domain/prayer_calculator.dart';
import '../../../prayer_times/domain/prayer_models.dart';
import '../../../prayer_times/presentation/controllers/prayer_providers.dart';
import '../../../prayer_times/presentation/screens/location_setup.dart';
import '../../domain/compass_source.dart';
import '../../domain/web_compass_source_stub.dart' if (dart.library.js_interop) '../../domain/web_compass_source.dart';
import '../widgets/qibla_compass.dart';

final compassSourceProvider = Provider<CompassSource>(
  (ref) => kIsWeb ? createWebCompassSource() : DeviceCompassSource(),
);

/// Live Qibla direction. Works offline once a location is known: the bearing
/// is a great-circle calculation and the heading comes from device sensors.
class QiblaScreen extends ConsumerWidget {
  const QiblaScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final location = ref.watch(savedLocationProvider);
    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.qiblaFinder),
        actions: [
          IconButton(
            tooltip: l10n.calibrateCompass,
            onPressed: () => showCalibrationSheet(context),
            icon: const Icon(Icons.screen_rotation_alt_rounded),
          ),
        ],
      ),
      body: location == null ? const _NeedLocation() : _QiblaView(location: location),
    );
  }
}

class _NeedLocation extends StatelessWidget {
  const _NeedLocation();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    return ListView(
      padding: const EdgeInsets.all(24),
      children: [
        Icon(Icons.explore_outlined, size: 56, color: context.reading.accent),
        const SizedBox(height: 16),
        Text(l10n.qiblaNeedsLocation, textAlign: TextAlign.center, style: theme.textTheme.bodyLarge),
        const SizedBox(height: 24),
        const UseCurrentLocationButton(),
        const SizedBox(height: 12),
        OutlinedButton.icon(
          onPressed: () => context.push(Routes.prayerLocation),
          icon: const Icon(Icons.search_rounded),
          label: Text(l10n.chooseCity),
        ),
      ],
    );
  }
}

class _QiblaView extends ConsumerStatefulWidget {
  const _QiblaView({required this.location});

  final SavedLocation location;

  @override
  ConsumerState<_QiblaView> createState() => _QiblaViewState();
}

class _QiblaViewState extends ConsumerState<_QiblaView> {
  StreamSubscription<CompassReading?>? _sub;
  double? _heading;
  double? _accuracy;
  bool _sawReading = false;
  bool _wasAligned = false;

  static const _alignTolerance = 3.0;

  @override
  void initState() {
    super.initState();
    _listen();
  }

  @override
  void didUpdateWidget(_QiblaView old) {
    super.didUpdateWidget(old);
    if (old.location != widget.location) _listen();
  }

  /// The compass sensor runs only while the app is in the foreground.
  late final AppLifecycleListener _lifecycle = AppLifecycleListener(
    onResume: _listen,
    onPause: _stop,
    onHide: _stop,
  );

  void _stop() {
    _sub?.cancel();
    _sub = null;
  }

  void _listen() {
    _lifecycle;
    _sub?.cancel();
    final source = ref.read(compassSourceProvider);
    if (!source.hasSensor || _waitingForPermission(source)) return;
    _sub = source
        .readings(latitude: widget.location.latitude, longitude: widget.location.longitude)
        .listen((r) {
      if (!mounted) return;
      setState(() {
        if (r == null) {
          _heading = null;
          return;
        }
        _sawReading = true;
        // Smooth jitter, handling the 359° -> 0° wrap.
        final prev = _heading;
        _heading = prev == null ? r.heading : (prev + QiblaMath.angleDelta(prev, r.heading) * 0.25 + 360) % 360;
        _accuracy = r.accuracy;
        final bearing = QiblaMath.bearing(widget.location.latitude, widget.location.longitude);
        final aligned = QiblaMath.angleDelta(_heading!, bearing).abs() <= _alignTolerance;
        if (aligned && !_wasAligned) HapticFeedback.mediumImpact();
        _wasAligned = aligned;
      });
    });
  }

  static bool _waitingForPermission(CompassSource source) =>
      source is CompassPermission && (source as CompassPermission).needsPermission;

  Future<void> _allowCompass(CompassPermission source) async {
    if (await source.requestPermission() && mounted) {
      setState(() {});
      _listen();
    }
  }

  @override
  void dispose() {
    _sub?.cancel();
    _lifecycle.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final reading = context.reading;
    final loc = widget.location;
    final bearing = QiblaMath.bearing(loc.latitude, loc.longitude);
    final distance = QiblaMath.distanceKm(loc.latitude, loc.longitude);
    final source = ref.watch(compassSourceProvider);
    final heading = _heading;
    final delta = heading == null ? null : QiblaMath.angleDelta(heading, bearing);
    final aligned = delta != null && delta.abs() <= _alignTolerance;
    final needsCalibration = _accuracy != null && _accuracy! > 30;

    final String guidance;
    if (!source.hasSensor) {
      guidance = l10n.noCompassSensor(bearing.toStringAsFixed(0));
    } else if (heading == null) {
      guidance = _sawReading ? l10n.compassNoTrueNorth : l10n.compassStarting;
    } else if (aligned) {
      guidance = l10n.facingQibla;
    } else {
      final deg = delta!.abs().round();
      guidance = delta > 0 ? l10n.turnRight(deg) : l10n.turnLeft(deg);
    }

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
      children: [
        Row(
          children: [
            Icon(Icons.place_outlined, size: 18, color: reading.accent),
            const SizedBox(width: 6),
            Expanded(child: Text(loc.label, style: theme.textTheme.titleSmall)),
            TextButton(onPressed: () => context.push(Routes.prayerLocation), child: Text(l10n.change)),
          ],
        ),
        Text(
          '${loc.latitude.toStringAsFixed(4)}°, ${loc.longitude.toStringAsFixed(4)}°',
          style: theme.textTheme.bodySmall,
        ),
        const SizedBox(height: 16),
        Semantics(
          liveRegion: true,
          label: guidance,
          child: ExcludeSemantics(
            child: QiblaCompass(
              bearing: bearing,
              heading: heading,
              aligned: aligned,
              ringColor: reading.verseHighlightBorder,
              accent: reading.accent,
              ink: theme.colorScheme.onSurface,
              surface: theme.colorScheme.surface,
              cardinals: [l10n.north, l10n.east, l10n.south, l10n.west],
            ),
          ),
        ),
        const SizedBox(height: 16),
        Text(
          guidance,
          textAlign: TextAlign.center,
          style: theme.textTheme.titleLarge?.copyWith(color: aligned ? const Color(0xFF2E9E6A) : null),
        ),
        if (source.hasSensor && _waitingForPermission(source))
          Padding(
            padding: const EdgeInsets.only(top: 12),
            child: Center(
              child: FilledButton.icon(
                onPressed: () => _allowCompass(source as CompassPermission),
                icon: const Icon(Icons.explore_outlined),
                label: Text(l10n.enableCompass),
              ),
            ),
          ),
        const SizedBox(height: 8),
        Text(
          '${l10n.qiblaBearing(bearing.toStringAsFixed(1))} · ${l10n.distanceToMakkah(distance.round())}',
          textAlign: TextAlign.center,
          style: theme.textTheme.bodyMedium,
        ),
        if (needsCalibration || (source.hasSensor && heading == null && _sawReading))
          Padding(
            padding: const EdgeInsets.only(top: 16),
            child: Card(
              color: reading.verseHighlight,
              child: ListTile(
                leading: const Icon(Icons.warning_amber_rounded),
                title: Text(needsCalibration ? l10n.compassLowAccuracy : l10n.compassNoTrueNorth),
                trailing: TextButton(onPressed: () => showCalibrationSheet(context), child: Text(l10n.calibrate)),
              ),
            ),
          ),
        const SizedBox(height: 16),
        Text(l10n.qiblaTips, style: theme.textTheme.bodySmall),
      ],
    );
  }
}

Future<void> showCalibrationSheet(BuildContext context) => showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (context) {
        final l10n = AppLocalizations.of(context);
        final theme = Theme.of(context);
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(l10n.calibrateCompass, style: theme.textTheme.titleLarge),
                const SizedBox(height: 8),
                FigureEightAnimation(color: context.reading.accent),
                const SizedBox(height: 8),
                Text(l10n.calibrationSteps, style: theme.textTheme.bodyMedium),
              ],
            ),
          ),
        );
      },
    );
