import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/routing/app_router.dart';
import '../../../../core/services/notification_service.dart';
import '../../../../core/theme/app_theme.dart';
import '../../data/location_service.dart';
import '../../domain/prayer_models.dart';
import '../controllers/prayer_providers.dart';

/// Shown until a location and method are configured.
class PrayerSetupView extends ConsumerWidget {
  const PrayerSetupView({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final location = ref.watch(savedLocationProvider);
    return ListView(
      padding: const EdgeInsets.all(24),
      children: [
        Icon(Icons.access_time_rounded, size: 56, color: context.reading.accent),
        const SizedBox(height: 16),
        Text(l10n.prayerSetupTitle, style: theme.textTheme.headlineSmall, textAlign: TextAlign.center),
        const SizedBox(height: 8),
        Text(l10n.prayerSetupBody, style: theme.textTheme.bodyMedium, textAlign: TextAlign.center),
        const SizedBox(height: 24),
        if (location == null) ...[
          const UseCurrentLocationButton(),
          const SizedBox(height: 12),
          OutlinedButton.icon(
            onPressed: () => context.push(Routes.prayerLocation),
            icon: const Icon(Icons.search_rounded),
            label: Text(l10n.chooseCity),
          ),
        ] else ...[
          ListTile(
            leading: const Icon(Icons.place_outlined),
            title: Text(location.label),
            trailing: TextButton(onPressed: () => context.push(Routes.prayerLocation), child: Text(l10n.change)),
          ),
          const SizedBox(height: 8),
          FilledButton(
            onPressed: () => context.push(Routes.prayerSettings),
            child: Text(l10n.chooseCalculationMethod),
          ),
        ],
      ],
    );
  }
}

/// Requests location permission and saves the device position.
class UseCurrentLocationButton extends ConsumerStatefulWidget {
  const UseCurrentLocationButton({super.key, this.onDone});

  final VoidCallback? onDone;

  @override
  ConsumerState<UseCurrentLocationButton> createState() => _UseCurrentLocationButtonState();
}

class _UseCurrentLocationButtonState extends ConsumerState<UseCurrentLocationButton> {
  bool _busy = false;

  Future<void> _locate() async {
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final service = ref.read(locationServiceProvider);
    setState(() => _busy = true);
    try {
      final location = await service.current();
      await ref.read(savedLocationProvider.notifier).set(location);
      await ref.read(notificationSchedulerProvider).reschedule();
      widget.onDone?.call();
    } on LocationException catch (e) {
      messenger.showSnackBar(SnackBar(
        content: Text(switch (e.reason) {
          LocationFailure.serviceDisabled => l10n.locationServicesOff,
          LocationFailure.denied => l10n.locationDenied,
          LocationFailure.deniedForever => l10n.locationDeniedForever,
          LocationFailure.unavailable => l10n.locationUnavailable,
        }),
        action: switch (e.reason) {
          LocationFailure.serviceDisabled =>
            SnackBarAction(label: l10n.openSettings, onPressed: service.openLocationSettings),
          LocationFailure.deniedForever => SnackBarAction(label: l10n.openSettings, onPressed: service.openSettings),
          _ => null,
        },
      ));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return FilledButton.icon(
      onPressed: _busy ? null : _locate,
      icon: _busy
          ? const SizedBox.square(dimension: 18, child: CircularProgressIndicator(strokeWidth: 2))
          : const Icon(Icons.my_location_rounded),
      label: Text(l10n.useCurrentLocation),
    );
  }
}

/// Search the offline city list, or use the device location.
class LocationPickerScreen extends ConsumerStatefulWidget {
  const LocationPickerScreen({super.key});

  @override
  ConsumerState<LocationPickerScreen> createState() => _LocationPickerScreenState();
}

class _LocationPickerScreenState extends ConsumerState<LocationPickerScreen> {
  final _field = TextEditingController();
  Timer? _debounce;
  List<SavedLocation> _results = const [];

  @override
  void dispose() {
    _debounce?.cancel();
    _field.dispose();
    super.dispose();
  }

  void _search(String q) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 200), () async {
      final results = await ref.read(cityRepositoryProvider).search(q);
      if (mounted) setState(() => _results = results);
    });
  }

  Future<void> _choose(SavedLocation location) async {
    await ref.read(savedLocationProvider.notifier).set(location);
    await ref.read(notificationSchedulerProvider).reschedule();
    if (mounted) context.pop();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(l10n.prayerLocation)),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
            child: UseCurrentLocationButton(onDone: () => context.pop()),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
            child: TextField(
              controller: _field,
              onChanged: _search,
              textInputAction: TextInputAction.search,
              decoration: InputDecoration(
                hintText: l10n.searchCity,
                prefixIcon: const Icon(Icons.search_rounded),
                border: const OutlineInputBorder(borderRadius: BorderRadius.all(Radius.circular(14))),
              ),
            ),
          ),
          Expanded(
            child: ListView.builder(
              itemCount: _results.length + 1,
              itemBuilder: (context, i) {
                if (i == _results.length) {
                  return Padding(
                    padding: const EdgeInsets.all(20),
                    child: Text(l10n.citySourceNote, style: theme.textTheme.bodySmall),
                  );
                }
                final c = _results[i];
                return ListTile(
                  leading: const Icon(Icons.location_city_rounded),
                  title: Text(c.name),
                  subtitle: Text([if (c.region.isNotEmpty) c.region, c.countryName].join(', ')),
                  trailing: Text(c.timezone, style: theme.textTheme.bodySmall),
                  onTap: () => _choose(c),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
