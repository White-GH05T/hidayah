import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/theme/app_theme.dart';
import '../../domain/finger_reading_preferences.dart';

String fingerActionLabel(AppLocalizations l10n, FingerReadingAction a) => switch (a) {
      FingerReadingAction.highlightOnly => l10n.fingerHighlightOnly,
      FingerReadingAction.highlightAndRecite => l10n.fingerHighlightRecite,
      FingerReadingAction.highlightAndTranslation => l10n.fingerHighlightTranslation,
      FingerReadingAction.reciteAndAdvance => l10n.fingerReciteAdvance,
    };

/// Large, simple controls shown at the bottom while Finger Reading is on.
class FingerReadingControls extends ConsumerWidget {
  const FingerReadingControls({
    super.key,
    required this.onPrevious,
    required this.onNext,
    required this.onExit,
  });

  final VoidCallback? onPrevious;
  final VoidCallback? onNext;
  final VoidCallback onExit;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final prefs = ref.watch(fingerReadingPreferencesProvider);

    return Material(
      color: context.reading.surfaceAlt,
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(8, 8, 8, 8),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(l10n.fingerHint, textAlign: TextAlign.center, style: theme.textTheme.bodySmall),
              const SizedBox(height: 6),
              Row(
                children: [
                  _BigButton(icon: Icons.arrow_upward_rounded, label: l10n.previousVerse, onPressed: onPrevious),
                  const SizedBox(width: 8),
                  Expanded(
                    child: OutlinedButton.icon(
                      style: OutlinedButton.styleFrom(minimumSize: const Size(0, 56)),
                      onPressed: () => showFingerReadingSettings(context),
                      icon: Container(
                        width: 14,
                        height: 14,
                        decoration: BoxDecoration(color: prefs.color, shape: BoxShape.circle),
                      ),
                      label: Text(
                        fingerActionLabel(l10n, prefs.action),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  _BigButton(icon: Icons.arrow_downward_rounded, label: l10n.nextVerse, onPressed: onNext),
                  const SizedBox(width: 8),
                  _BigButton(icon: Icons.close_rounded, label: l10n.exitFingerReading, onPressed: onExit),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _BigButton extends StatelessWidget {
  const _BigButton({required this.icon, required this.label, required this.onPressed});

  final IconData icon;
  final String label;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) => SizedBox.square(
        dimension: 56,
        child: IconButton.filledTonal(tooltip: label, onPressed: onPressed, icon: Icon(icon, size: 28)),
      );
}

Future<void> showFingerReadingSettings(BuildContext context) => showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      useSafeArea: true,
      builder: (_) => const _FingerReadingSettings(),
    );

class _FingerReadingSettings extends ConsumerWidget {
  const _FingerReadingSettings();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final prefs = ref.watch(fingerReadingPreferencesProvider);
    final controller = ref.read(fingerReadingPreferencesProvider.notifier);

    Widget heading(String t) => Padding(
          padding: const EdgeInsets.fromLTRB(4, 20, 4, 8),
          child: Text(t.toUpperCase(), style: theme.textTheme.labelSmall),
        );

    return ListView(
      shrinkWrap: true,
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 32),
      children: [
        Text(l10n.fingerReadingMode, style: theme.textTheme.titleLarge),
        const SizedBox(height: 4),
        Text(l10n.fingerReadingIntro, style: theme.textTheme.bodyMedium),
        heading(l10n.fingerWhenTouching),
        RadioGroup<FingerReadingAction>(
          groupValue: prefs.action,
          onChanged: (a) {
            if (a != null) controller.update((p) => p.copyWith(action: a));
          },
          child: Column(
            children: [
              for (final a in FingerReadingAction.values)
                RadioListTile<FingerReadingAction>(
                  value: a,
                  contentPadding: const EdgeInsets.symmetric(horizontal: 4),
                  title: Text(fingerActionLabel(l10n, a)),
                ),
            ],
          ),
        ),
        heading(l10n.highlightColor),
        Wrap(
          spacing: 12,
          children: [
            for (final (i, c) in fingerHighlightColors.indexed)
              Semantics(
                button: true,
                selected: prefs.colorIndex == i,
                label: '${l10n.highlightColor} ${i + 1}',
                child: InkResponse(
                  onTap: () => controller.update((p) => p.copyWith(colorIndex: i)),
                  radius: 28,
                  child: Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: c,
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: prefs.colorIndex == i ? theme.colorScheme.onSurface : Colors.transparent,
                        width: 3,
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(height: 12),
        SwitchListTile(
          contentPadding: const EdgeInsets.symmetric(horizontal: 4),
          title: Text(l10n.highlightWord),
          value: prefs.highlightWord,
          onChanged: (v) => controller.update((p) => p.copyWith(highlightWord: v)),
        ),
        SwitchListTile(
          contentPadding: const EdgeInsets.symmetric(horizontal: 4),
          title: Text(l10n.hapticFeedback),
          subtitle: Text(l10n.hapticFeedbackBody),
          value: prefs.haptics,
          onChanged: (v) => controller.update((p) => p.copyWith(haptics: v)),
        ),
      ],
    );
  }
}
