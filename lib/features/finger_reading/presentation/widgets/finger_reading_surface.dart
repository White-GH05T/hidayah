import 'dart:async';

import 'package:flutter/widgets.dart';

/// Touch surface for Finger Reading Mode, wrapped around the reader list.
///
/// * One finger: reports its position continuously ([onFinger]) so the reader
///   can highlight the verse and word under it. The list does not scroll.
/// * Holding the finger near the bottom / top edge scrolls gently in that
///   direction, so a reader can follow the text down the page without lifting.
/// * Two fingers: scroll the list normally.
///
/// Raw pointer events are used (no gesture arena), so taps on controls
/// outside this surface behave as usual.
class FingerReadingSurface extends StatefulWidget {
  const FingerReadingSurface({
    super.key,
    required this.scrollController,
    required this.onFinger,
    required this.onFingerUp,
    required this.child,
  });

  final ScrollController scrollController;

  /// Global position of the reading finger.
  final ValueChanged<Offset> onFinger;
  final VoidCallback onFingerUp;
  final Widget child;

  /// Fraction of the height at the top / bottom that triggers auto-scroll.
  static const edgeZone = 0.14;

  /// Maximum auto-scroll speed in logical pixels per second.
  static const maxEdgeSpeed = 520.0;

  @override
  State<FingerReadingSurface> createState() => _FingerReadingSurfaceState();
}

class _FingerReadingSurfaceState extends State<FingerReadingSurface> {
  final _pointers = <int, Offset>{};
  int? _readingPointer;
  Timer? _edgeTimer;
  double _edgeVelocity = 0;

  @override
  void dispose() {
    _edgeTimer?.cancel();
    super.dispose();
  }

  RenderBox? get _box => context.findRenderObject() as RenderBox?;

  void _onDown(PointerDownEvent e) {
    _pointers[e.pointer] = e.position;
    if (_pointers.length == 1) {
      _readingPointer = e.pointer;
      widget.onFinger(e.position);
      _updateEdge(e.position);
    } else {
      // A second finger switches to scrolling.
      _stopReading();
    }
  }

  void _onMove(PointerMoveEvent e) {
    final previous = _pointers[e.pointer];
    _pointers[e.pointer] = e.position;
    if (_pointers.length >= 2 && previous != null) {
      final dy = (e.position.dy - previous.dy) / _pointers.length;
      _scrollBy(-dy);
      return;
    }
    if (e.pointer == _readingPointer) {
      widget.onFinger(e.position);
      _updateEdge(e.position);
    }
  }

  void _onUp(PointerEvent e) {
    _pointers.remove(e.pointer);
    if (e.pointer == _readingPointer) _stopReading();
  }

  void _stopReading() {
    if (_readingPointer != null) widget.onFingerUp();
    _readingPointer = null;
    _edgeTimer?.cancel();
    _edgeTimer = null;
  }

  void _scrollBy(double delta) {
    final c = widget.scrollController;
    if (!c.hasClients) return;
    final p = c.position;
    c.jumpTo((p.pixels + delta).clamp(p.minScrollExtent, p.maxScrollExtent));
  }

  void _updateEdge(Offset global) {
    final box = _box;
    if (box == null) return;
    final y = box.globalToLocal(global).dy;
    final h = box.size.height;
    final zone = h * FingerReadingSurface.edgeZone;
    double velocity = 0;
    if (y > h - zone) {
      velocity = ((y - (h - zone)) / zone).clamp(0, 1) * FingerReadingSurface.maxEdgeSpeed;
    } else if (y < zone) {
      velocity = -((zone - y) / zone).clamp(0, 1) * FingerReadingSurface.maxEdgeSpeed;
    }
    _edgeVelocity = velocity;
    if (velocity == 0) {
      _edgeTimer?.cancel();
      _edgeTimer = null;
    } else {
      _edgeTimer ??= Timer.periodic(const Duration(milliseconds: 16), (_) {
        _scrollBy(_edgeVelocity * 0.016);
        // Content moved under a still finger: re-report its position.
        final pointer = _readingPointer;
        if (pointer != null && _pointers[pointer] != null) widget.onFinger(_pointers[pointer]!);
      });
    }
  }

  @override
  Widget build(BuildContext context) => Listener(
        behavior: HitTestBehavior.opaque,
        onPointerDown: _onDown,
        onPointerMove: _onMove,
        onPointerUp: _onUp,
        onPointerCancel: _onUp,
        child: widget.child,
      );
}
