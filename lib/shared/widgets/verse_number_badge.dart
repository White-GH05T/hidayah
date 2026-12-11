import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';

/// Verse number inside a small eight-point star, echoing the logo.
class VerseNumberBadge extends StatelessWidget {
  const VerseNumberBadge({super.key, required this.number, this.active = false});

  final int number;
  final bool active;

  @override
  Widget build(BuildContext context) {
    final reading = context.reading;
    final wide = number >= 100;
    final square = wide ? 28.0 : 24.0;
    return SizedBox.square(
      dimension: wide ? 40 : 34,
      child: Stack(
        alignment: Alignment.center,
        children: [
          for (final angle in [0.0, 0.785398])
            Transform.rotate(
              angle: angle,
              child: Container(
                width: square,
                height: square,
                decoration: BoxDecoration(
                  color: active ? reading.accent : Colors.transparent,
                  border: Border.all(color: reading.accent, width: 1.2),
                  borderRadius: BorderRadius.circular(3),
                ),
              ),
            ),
          Text(
            '$number',
            style: Theme.of(context).textTheme.labelMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                  fontSize: wide ? 10.5 : null,
                  letterSpacing: wide ? -0.3 : null,
                  color: active ? Theme.of(context).colorScheme.surface : reading.accent,
                ),
          ),
        ],
      ),
    );
  }
}
