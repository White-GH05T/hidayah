import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_theme.dart';
import '../controllers/prayer_providers.dart';
import 'prayer_labels.dart';

/// Next prayer with a live countdown. Ticks itself every second, so only
/// this card rebuilds – and only while it is on screen and the app is in the
/// foreground (the dashboard stays mounted under every other screen).
class NextPrayerCard extends ConsumerStatefulWidget {
  const NextPrayerCard({super.key, this.onTap, this.compact = false});

  final VoidCallback? onTap;
  final bool compact;

  @override
  ConsumerState<NextPrayerCard> createState() => _NextPrayerCardState();
}

class _NextPrayerCardState extends ConsumerState<NextPrayerCard> {
  Timer? _timer;
  ValueListenable<bool>? _visible;
  late final AppLifecycleListener _lifecycle = AppLifecycleListener(onStateChange: (_) => _sync());

  @override
  void initState() {
    super.initState();
    _lifecycle;
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final visible = TickerMode.getNotifier(context);
    if (visible != _visible) {
      _visible?.removeListener(_sync);
      _visible = visible..addListener(_sync);
    }
    _sync();
  }

  void _sync() {
    final lifecycle = WidgetsBinding.instance.lifecycleState;
    final run = (_visible?.value ?? true) && (lifecycle == null || lifecycle == AppLifecycleState.resumed);
    if (run && _timer == null) {
      _timer = Timer.periodic(const Duration(seconds: 1), (_) {
        if (mounted) setState(() {});
      });
      if (mounted) setState(() {}); // catch up after a pause
    } else if (!run) {
      _timer?.cancel();
      _timer = null;
    }
  }

  /// For tests: whether the countdown is currently ticking.
  @visibleForTesting
  bool get isTicking => _timer != null;

  @override
  void dispose() {
    _timer?.cancel();
    _visible?.removeListener(_sync);
    _lifecycle.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final config = ref.watch(prayerConfigProvider);
    if (config == null) return const SizedBox.shrink();
    final now = ref.read(clockProvider)();
    final next = ref.read(prayerCalculatorProvider).next(now, config.$1, config.$2);
    final remaining = next.time.difference(now);

    final dark = theme.brightness == Brightness.dark;
    final bg = dark ? context.reading.surfaceAlt : theme.colorScheme.primary;
    final fg = dark ? theme.colorScheme.onSurface : theme.colorScheme.onPrimary;
    final accent = dark ? context.reading.accent : AppColors.goldSoft;

    return Semantics(
      container: true,
      label: '${l10n.nextPrayer}: ${prayerLabel(l10n, next.prayer)} ${formatPrayerTime(context, next.time)}, '
          '${l10n.inDuration(formatCountdown(remaining))}',
      excludeSemantics: true,
      child: Material(
        color: bg,
        borderRadius: BorderRadius.circular(24),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: widget.onTap,
          child: Padding(
            padding: EdgeInsets.all(widget.compact ? 16 : 20),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(l10n.nextPrayer.toUpperCase(), style: theme.textTheme.labelSmall?.copyWith(color: accent)),
                      const SizedBox(height: 4),
                      Text(prayerLabel(l10n, next.prayer), style: theme.textTheme.headlineSmall?.copyWith(color: fg)),
                      Text(
                        formatPrayerTime(context, next.time),
                        style: theme.textTheme.titleMedium?.copyWith(color: fg.withValues(alpha: 0.85)),
                      ),
                    ],
                  ),
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(l10n.remaining, style: theme.textTheme.bodySmall?.copyWith(color: fg.withValues(alpha: 0.75))),
                    Text(
                      formatCountdown(remaining),
                      style: theme.textTheme.headlineSmall?.copyWith(
                        color: accent,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
