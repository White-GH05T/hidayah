import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';

/// A verse's character range inside a rendered Arabic paragraph.
@immutable
class VerseSegment {
  const VerseSegment(this.ayah, this.start, this.end);

  final int ayah;
  final int start;
  final int end;
}

/// Result of hit-testing a finger position against the Arabic on screen.
@immutable
class ArabicHit {
  const ArabicHit(this.ayah, this.word);

  final int ayah;

  /// Word range within the verse's own text (segment-relative).
  final TextRange? word;
}

/// Tracks every [HighlightableArabicText] currently on screen so the reader
/// can find which verse and word lies under a global position.
class ArabicHitRegistry {
  final _entries = <_HighlightableArabicTextState>{};

  void _add(_HighlightableArabicTextState s) => _entries.add(s);
  void _remove(_HighlightableArabicTextState s) => _entries.remove(s);

  /// Verse + word under [global]; null if the point is not over Arabic text.
  /// [slop] extends each paragraph vertically so the gap between lines (and
  /// a finger resting just under a line) still counts.
  ArabicHit? hitTest(Offset global, {double slop = 12}) {
    for (final entry in _entries) {
      final hit = entry._hitTest(global, slop);
      if (hit != null) return hit;
    }
    return null;
  }
}

class ArabicHitRegistryScope extends InheritedWidget {
  const ArabicHitRegistryScope({super.key, required this.registry, required super.child});

  final ArabicHitRegistry registry;

  static ArabicHitRegistry? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<ArabicHitRegistryScope>()?.registry;

  @override
  bool updateShouldNotify(ArabicHitRegistryScope old) => old.registry != registry;
}

/// Right-to-left Arabic paragraph that can paint highlights behind ranges of
/// its text without splitting the text (so letter joining is never affected),
/// and registers itself for finger hit-testing.
class HighlightableArabicText extends StatefulWidget {
  const HighlightableArabicText({
    super.key,
    required this.span,
    required this.segments,
    this.highlights = const [],
    this.textAlign = TextAlign.right,
    this.style,
  });

  /// The text to render (may contain coloured child spans, e.g. tajweed).
  final InlineSpan span;
  final List<VerseSegment> segments;

  /// Ranges (paragraph offsets) to paint behind, with their colours.
  final List<(TextRange, Color)> highlights;
  final TextAlign textAlign;
  final TextStyle? style;

  @override
  State<HighlightableArabicText> createState() => _HighlightableArabicTextState();
}

class _HighlightableArabicTextState extends State<HighlightableArabicText> {
  final _textKey = GlobalKey();
  ArabicHitRegistry? _registry;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final registry = ArabicHitRegistryScope.maybeOf(context);
    if (registry != _registry) {
      _registry?._remove(this);
      _registry = registry?.._add(this);
    }
  }

  @override
  void dispose() {
    _registry?._remove(this);
    super.dispose();
  }

  RenderParagraph? get _paragraph {
    final ro = _textKey.currentContext?.findRenderObject();
    return ro is RenderParagraph && ro.attached && ro.hasSize ? ro : null;
  }

  ArabicHit? _hitTest(Offset global, double slop) {
    final p = _paragraph;
    if (p == null) return null;
    final local = p.globalToLocal(global);
    if (local.dy < -slop || local.dy > p.size.height + slop || local.dx < -48 || local.dx > p.size.width + 48) {
      return null;
    }
    final clamped = Offset(local.dx.clamp(0, p.size.width), local.dy.clamp(0, p.size.height - 1));
    final position = p.getPositionForOffset(clamped);
    final segment = widget.segments.firstWhere(
      (s) => position.offset >= s.start && position.offset < s.end,
      orElse: () => widget.segments.lastWhere(
        (s) => position.offset >= s.start,
        orElse: () => widget.segments.first,
      ),
    );
    final word = p.getWordBoundary(position);
    final valid = word.start >= segment.start && word.end <= segment.end && word.end > word.start;
    return ArabicHit(
      segment.ayah,
      valid ? TextRange(start: word.start - segment.start, end: word.end - segment.start) : null,
    );
  }

  @override
  Widget build(BuildContext context) {
    final text = Text.rich(
      widget.span,
      key: _textKey,
      textDirection: TextDirection.rtl,
      textAlign: widget.textAlign,
      locale: const Locale('ar'),
      style: widget.style,
    );
    if (widget.highlights.isEmpty) return text;
    return CustomPaint(painter: _RangePainter(_textKey, widget.highlights), child: text);
  }
}

class _RangePainter extends CustomPainter {
  _RangePainter(this.textKey, this.highlights);

  final GlobalKey textKey;
  final List<(TextRange, Color)> highlights;

  @override
  void paint(Canvas canvas, Size size) {
    final ro = textKey.currentContext?.findRenderObject();
    if (ro is! RenderParagraph || !ro.hasSize) return;
    for (final (range, color) in highlights) {
      if (!range.isValid || range.isCollapsed) continue;
      final paint = Paint()..color = color;
      for (final box in ro.getBoxesForSelection(TextSelection(baseOffset: range.start, extentOffset: range.end))) {
        canvas.drawRRect(
          RRect.fromRectAndRadius(box.toRect().inflate(2), const Radius.circular(6)),
          paint,
        );
      }
    }
  }

  @override
  bool shouldRepaint(_RangePainter old) => true;
}
