import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../../core/theme/app_typography.dart';

/// Compass dial with a Qibla marker.
///
/// The dial rotates by `-heading` so north on the dial points to real north;
/// the Kaaba marker sits at the Qibla bearing on the dial, so when it reaches
/// the top indicator the device points towards the Qibla. With no heading
/// (no sensor), the dial is shown north-up.
class QiblaCompass extends StatelessWidget {
  const QiblaCompass({
    super.key,
    required this.bearing,
    required this.heading,
    required this.aligned,
    required this.ringColor,
    required this.accent,
    required this.ink,
    required this.surface,
    required this.cardinals,
  });

  final double bearing;
  final double? heading;
  final bool aligned;
  final Color ringColor;
  final Color accent;
  final Color ink;
  final Color surface;

  /// Localised N, E, S, W.
  final List<String> cardinals;

  @override
  Widget build(BuildContext context) {
    return AspectRatio(
      aspectRatio: 1,
      child: CustomPaint(
        painter: _CompassPainter(
          bearing: bearing,
          heading: heading ?? 0,
          aligned: aligned,
          ringColor: ringColor,
          accent: accent,
          ink: ink,
          surface: surface,
          cardinals: cardinals,
        ),
      ),
    );
  }
}

class _CompassPainter extends CustomPainter {
  _CompassPainter({
    required this.bearing,
    required this.heading,
    required this.aligned,
    required this.ringColor,
    required this.accent,
    required this.ink,
    required this.surface,
    required this.cardinals,
  });

  final double bearing, heading;
  final bool aligned;
  final Color ringColor, accent, ink, surface;
  final List<String> cardinals;

  static double _rad(double d) => d * math.pi / 180;

  @override
  void paint(Canvas canvas, Size size) {
    final c = size.center(Offset.zero);
    final r = size.shortestSide / 2;
    final ring = aligned ? const Color(0xFF2E9E6A) : ringColor;

    // Device direction indicator (fixed, top).
    final pointer = Path()
      ..moveTo(c.dx, c.dy - r + 2)
      ..lineTo(c.dx - 10, c.dy - r + 20)
      ..lineTo(c.dx + 10, c.dy - r + 20)
      ..close();

    canvas.drawCircle(c, r - 14, Paint()..color = surface);
    canvas.drawCircle(c, r - 14, Paint()
      ..color = ring
      ..style = PaintingStyle.stroke
      ..strokeWidth = aligned ? 5 : 2.5);

    canvas.save();
    canvas.translate(c.dx, c.dy);
    canvas.rotate(_rad(-heading));

    // Ticks every 5°, longer every 30°.
    for (var d = 0; d < 360; d += 5) {
      final long = d % 30 == 0;
      final a = _rad(d.toDouble());
      final outer = r - 22, inner = r - (long ? 40 : 30);
      canvas.drawLine(
        Offset(math.sin(a) * inner, -math.cos(a) * inner),
        Offset(math.sin(a) * outer, -math.cos(a) * outer),
        Paint()
          ..color = ink.withValues(alpha: long ? 0.7 : 0.3)
          ..strokeWidth = long ? 2 : 1,
      );
    }
    // Cardinal letters (kept upright).
    for (var i = 0; i < 4; i++) {
      final a = _rad(i * 90.0);
      final p = Offset(math.sin(a) * (r - 58), -math.cos(a) * (r - 58));
      final tp = TextPainter(
        text: TextSpan(
          text: cardinals[i],
          style: TextStyle(
            fontFamily: AppFonts.latin,
            fontFamilyFallback: AppFonts.fallback,
            color: i == 0 ? const Color(0xFFC0392B) : ink,
            fontSize: 18,
            fontWeight: FontWeight.w700,
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      canvas.save();
      canvas.translate(p.dx, p.dy);
      canvas.rotate(_rad(heading));
      tp.paint(canvas, Offset(-tp.width / 2, -tp.height / 2));
      canvas.restore();
    }

    // Qibla line and Kaaba marker at the bearing.
    final qa = _rad(bearing);
    final dir = Offset(math.sin(qa), -math.cos(qa));
    canvas.drawLine(
      dir * 18,
      dir * (r - 86),
      Paint()
        ..color = accent
        ..strokeWidth = 4
        ..strokeCap = StrokeCap.round,
    );
    final kaabaCenter = dir * (r - 70);
    canvas.save();
    canvas.translate(kaabaCenter.dx, kaabaCenter.dy);
    canvas.rotate(_rad(heading)); // keep the cube upright
    const s = 26.0;
    final cube = RRect.fromRectAndRadius(Rect.fromCenter(center: Offset.zero, width: s, height: s), const Radius.circular(3));
    canvas.drawRRect(cube, Paint()..color = const Color(0xFF111111));
    canvas.drawRect(Rect.fromLTWH(-s / 2, -s / 2 + 6, s, 4), Paint()..color = const Color(0xFFD4AF37));
    canvas.restore();
    canvas.restore();

    canvas.drawCircle(c, 8, Paint()..color = accent);
    canvas.drawPath(pointer, Paint()..color = ring);
  }

  @override
  bool shouldRepaint(_CompassPainter old) =>
      old.heading != heading || old.bearing != bearing || old.aligned != aligned || old.ringColor != ringColor;
}

/// Figure-of-eight motion used to calibrate the magnetometer.
class FigureEightAnimation extends StatefulWidget {
  const FigureEightAnimation({super.key, required this.color});

  final Color color;

  @override
  State<FigureEightAnimation> createState() => _FigureEightAnimationState();
}

class _FigureEightAnimationState extends State<FigureEightAnimation> with SingleTickerProviderStateMixin {
  late final _controller = AnimationController(vsync: this, duration: const Duration(seconds: 3))..repeat();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final still = MediaQuery.disableAnimationsOf(context);
    return SizedBox(
      height: 140,
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, _) => CustomPaint(
          size: Size.infinite,
          painter: _EightPainter(still ? 0.15 : _controller.value, widget.color),
        ),
      ),
    );
  }
}

class _EightPainter extends CustomPainter {
  _EightPainter(this.t, this.color);

  final double t;
  final Color color;

  Offset _point(double t, Size size) {
    // Lemniscate of Gerono.
    final a = 2 * math.pi * t;
    return Offset(size.width / 2 + math.sin(a) * size.width * 0.32, size.height / 2 + math.sin(2 * a) * size.height * 0.3);
  }

  @override
  void paint(Canvas canvas, Size size) {
    final path = Path();
    for (var i = 0; i <= 100; i++) {
      final p = _point(i / 100, size);
      i == 0 ? path.moveTo(p.dx, p.dy) : path.lineTo(p.dx, p.dy);
    }
    canvas.drawPath(
      path,
      Paint()
        ..color = color.withValues(alpha: 0.35)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3,
    );
    final p = _point(t, size);
    final phone = RRect.fromRectAndRadius(Rect.fromCenter(center: p, width: 22, height: 38), const Radius.circular(5));
    canvas.drawRRect(phone, Paint()..color = color);
  }

  @override
  bool shouldRepaint(_EightPainter old) => old.t != t;
}
