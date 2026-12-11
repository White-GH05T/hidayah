import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';

/// A very subtle repeating eight-point-star lattice. Used behind welcome and
/// header surfaces only – never behind Quran text, where readability wins.
class GeometricPatternBackground extends StatelessWidget {
  const GeometricPatternBackground({super.key, required this.child, this.tileSize = 72});

  final Widget child;
  final double tileSize;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: _StarLatticePainter(color: context.reading.pattern, tile: tileSize),
      child: child,
    );
  }
}

class _StarLatticePainter extends CustomPainter {
  _StarLatticePainter({required this.color, required this.tile});

  final Color color;
  final double tile;

  Path _star(Offset c, double r) {
    final inner = r * math.cos(math.pi / 4) / math.cos(math.pi / 8);
    final path = Path();
    for (var i = 0; i < 16; i++) {
      final rad = i.isEven ? r : inner;
      final a = -math.pi / 2 + i * math.pi / 8;
      final p = c + Offset(rad * math.cos(a), rad * math.sin(a));
      i == 0 ? path.moveTo(p.dx, p.dy) : path.lineTo(p.dx, p.dy);
    }
    return path..close();
  }

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;
    for (var y = 0.0; y < size.height + tile; y += tile) {
      for (var x = 0.0; x < size.width + tile; x += tile) {
        canvas.drawPath(_star(Offset(x, y), tile * 0.32), paint);
      }
    }
  }

  @override
  bool shouldRepaint(_StarLatticePainter old) => old.color != color || old.tile != tile;
}
