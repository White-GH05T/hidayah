// Generates the Hidayah brand symbol in every colour variant.
//
// Usage: dart run tool/brand/generate_brand_svgs.dart
//
// The symbol: a pointed Islamic arch (guidance, the mihrab) framing a single
// eight-point star with one point at its centre (the guiding star of Hidayah – and the Oneness of
// Allah), resting on an open book (the Quran and knowledge).
import 'dart:io';
import 'dart:math' as math;

const emerald = '#0E4D3B';
const emeraldDeep = '#08261D';
const gold = '#C6A15B';
const ivory = '#F7F1E3';

const _cx = 256.0;
const _cy = 246.0;

String _f(double v) => v.toStringAsFixed(2).replaceAll(RegExp(r'\.?0+$'), '');

/// Outline of two overlapping squares (an octagram) as a single path.
String _starPath({double outer = 70}) {
  final inner = outer * math.cos(math.pi / 4) / math.cos(math.pi / 8);
  final pts = <String>[];
  for (var i = 0; i < 16; i++) {
    final r = i.isEven ? outer : inner;
    final a = -math.pi / 2 + i * math.pi / 8;
    pts.add('${_f(_cx + r * math.cos(a))} ${_f(_cy + r * math.sin(a))}');
  }
  return 'M${pts.join(' L')} Z';
}

String _circlePath(double r) =>
    'M${_f(_cx - r)} ${_f(_cy)} a$r $r 0 1 0 ${_f(2 * r)} 0 a$r $r 0 1 0 ${_f(-2 * r)} 0 Z';

const _arch = 'M150 368 V238 C150 170 200 126 256 86 C312 126 362 170 362 238 V368';
const _leftPage =
    'M250 404 C210 382 160 376 108 386 L108 414 C160 404 210 410 250 432 Z';
const _rightPage =
    'M262 404 C302 382 352 376 404 386 L404 414 C352 404 302 410 262 432 Z';

/// [scale] shrinks the drawing around the canvas centre (for icon safe zones).
String symbolSvg({
  required String archColor,
  required String starColor,
  required String dotColor,
  required String bookColor,
  String? background,
  double scale = 1,
  bool knockoutDot = false,
}) {
  final t = (1 - scale) * 256;
  final bg = background == null
      ? ''
      : '<rect width="512" height="512" fill="$background"/>';
  final star = knockoutDot
      ? '<path fill="$starColor" fill-rule="evenodd" d="${_starPath()} ${_circlePath(13)}"/>'
      : '<path fill="$starColor" d="${_starPath()}"/>'
          '<path fill="$dotColor" d="${_circlePath(13)}"/>';
  return '''
<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 512 512" width="512" height="512">
  $bg
  <g transform="translate(${_f(t)} ${_f(t)}) scale($scale)">
    <path d="$_arch" fill="none" stroke="$archColor" stroke-width="16" stroke-linecap="round" stroke-linejoin="round"/>
    $star
    <path fill="$bookColor" d="$_leftPage"/>
    <path fill="$bookColor" d="$_rightPage"/>
  </g>
</svg>
''';
}

void main() {
  final dir = Directory('assets/brand/svg')..createSync(recursive: true);
  final variants = <String, String>{
    // For light (ivory / white) backgrounds.
    'symbol_light.svg': symbolSvg(
        archColor: emerald, starColor: gold, dotColor: emerald, bookColor: emerald),
    // For dark (emerald / black) backgrounds.
    'symbol_dark.svg': symbolSvg(
        archColor: gold, starColor: gold, dotColor: ivory, bookColor: ivory),
    // Single colour; tint at runtime with a ColorFilter.
    'symbol_mono.svg': symbolSvg(
        archColor: '#000000',
        starColor: '#000000',
        dotColor: '#000000',
        bookColor: '#000000',
        knockoutDot: true),
    // Full-bleed square app icon (iOS masks the corners itself).
    'app_icon.svg': symbolSvg(
        archColor: gold,
        starColor: gold,
        dotColor: ivory,
        bookColor: ivory,
        background: emerald,
        scale: 0.78),
    // Android adaptive-icon foreground: content kept inside the 66% safe zone.
    'app_icon_foreground.svg': symbolSvg(
        archColor: gold, starColor: gold, dotColor: ivory, bookColor: ivory, scale: 0.58),
    // Android 13+ themed (monochrome) icon layer, same safe zone as foreground.
    'app_icon_monochrome.svg': symbolSvg(
        archColor: '#000000',
        starColor: '#000000',
        dotColor: '#000000',
        bookColor: '#000000',
        knockoutDot: true,
        scale: 0.58),
    // Android 12+ splash icon: visible area is the inner circle (~2/3).
    'splash_android12_light.svg': symbolSvg(
        archColor: emerald, starColor: gold, dotColor: emerald, bookColor: emerald, scale: 0.6),
    'splash_android12_dark.svg': symbolSvg(
        archColor: gold, starColor: gold, dotColor: ivory, bookColor: ivory, scale: 0.6),
  };
  variants.forEach((name, svg) {
    File('${dir.path}/$name').writeAsStringSync(svg.trim());
    stdout.writeln('wrote ${dir.path}/$name');
  });
}
