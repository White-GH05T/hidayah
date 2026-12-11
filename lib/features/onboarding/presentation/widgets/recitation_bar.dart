import 'package:flutter/material.dart';

import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../recitation/domain/recitation_player.dart';

/// Play / pause the whole recitation and credit the reciter.
class RecitationBar extends StatelessWidget {
  const RecitationBar({
    super.key,
    required this.state,
    required this.reciter,
    required this.onToggle,
  });

  final RecitationPlaybackState state;
  final String reciter;
  final VoidCallback onToggle;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final reading = context.reading;

    return Container(
      padding: const EdgeInsets.fromLTRB(8, 8, 16, 8),
      decoration: BoxDecoration(
        color: reading.surfaceAlt,
        borderRadius: BorderRadius.circular(40),
      ),
      child: Row(
        children: [
          SizedBox.square(
            dimension: 52,
            child: IconButton.filled(
              tooltip: state.isPlaying ? l10n.pause : l10n.listen,
              onPressed: onToggle,
              icon: Icon(state.isPlaying ? Icons.pause_rounded : Icons.play_arrow_rounded, size: 28),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  state.hasError
                      ? l10n.audioError
                      : state.isPlaying
                          ? l10n.pause
                          : l10n.listen,
                  style: theme.textTheme.titleSmall?.copyWith(
                    color: state.hasError ? theme.colorScheme.error : null,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                Text(
                  l10n.recitationBy(reciter),
                  style: theme.textTheme.bodySmall,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
