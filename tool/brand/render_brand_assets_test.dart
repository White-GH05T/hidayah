// Renders the brand SVGs (and the primary wordmark lockups) to PNG.
//
// Run with Flutter's renderer so output is pixel-identical to the app:
//   dart run tool/brand/generate_brand_svgs.dart
//   flutter test tool/brand/render_brand_assets_test.dart
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/painting.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:flutter_test/flutter_test.dart';

const _emerald = Color(0xFF0E4D3B);
const _ivory = Color(0xFFF7F1E3);
const _gold = Color(0xFFC6A15B);

Future<void> _loadFont(String family, List<String> files) async {
  final loader = FontLoader(family);
  for (final f in files) {
    loader.addFont(Future.value(ByteData.sublistView(File(f).readAsBytesSync())));
  }
  await loader.load();
}

Future<ui.Picture> _svg(String path) async {
  final info = await vg.loadPicture(SvgStringLoader(File(path).readAsStringSync()), null);
  return info.picture;
}

Future<void> _writePng(ui.Picture picture, int w, int h, String out) async {
  final image = await picture.toImage(w, h);
  final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
  File(out)
    ..createSync(recursive: true)
    ..writeAsBytesSync(bytes!.buffer.asUint8List());
  // ignore: avoid_print
  print('wrote $out (${w}x$h)');
}

Future<void> _renderSymbol(String svg, String out, int size) async {
  final pic = await _svg('assets/brand/svg/$svg');
  final rec = ui.PictureRecorder();
  Canvas(rec)
    ..scale(size / 512)
    ..drawPicture(pic);
  await _writePng(rec.endRecording(), size, size, 'assets/brand/png/$out');
}

TextPainter _text(String s, TextStyle style, {TextDirection dir = TextDirection.ltr}) =>
    TextPainter(text: TextSpan(text: s, style: style), textDirection: dir)..layout();

/// Horizontal lockup: symbol + "Hidayah" + "هداية" on one line, tagline below.
Future<void> _renderLockup(String svg, Color text, Color accent, String out) async {
  const w = 1580, h = 600;
  final pic = await _svg('assets/brand/svg/$svg');
  final rec = ui.PictureRecorder();
  final canvas = Canvas(rec);
  canvas
    ..save()
    ..translate(20, 44)
    ..scale(512 / 512)
    ..drawPicture(pic)
    ..restore();

  final latin = _text('Hidayah',
      TextStyle(fontFamily: 'NotoSans', fontSize: 168, fontWeight: FontWeight.w600, color: text, letterSpacing: -2));
  final arabic = _text('هداية',
      TextStyle(fontFamily: 'NotoNaskhArabic', fontSize: 104, fontWeight: FontWeight.w700, color: accent),
      dir: TextDirection.rtl);
  final tagline = _text('YOUR PATH TO GUIDANCE',
      TextStyle(fontFamily: 'NotoSans', fontSize: 40, fontWeight: FontWeight.w500, color: accent, letterSpacing: 8));

  const x = 600.0;
  latin.paint(canvas, const Offset(x, 96));
  arabic.paint(canvas, Offset(x + latin.width + 44, 96 + (latin.height - arabic.height) / 2));
  tagline.paint(canvas, Offset(x + 6, 96 + latin.height + 10));
  await _writePng(rec.endRecording(), w, h, 'assets/brand/png/$out');
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('render brand assets', (tester) async {
    await tester.runAsync(() async {
      await _loadFont('NotoSans', [
        'assets/fonts/noto_sans/NotoSans-Medium.ttf',
        'assets/fonts/noto_sans/NotoSans-SemiBold.ttf',
      ]);
      await _loadFont('NotoNaskhArabic', ['assets/fonts/noto_naskh_arabic/NotoNaskhArabic-Bold.ttf']);

      await _renderSymbol('app_icon.svg', 'app_icon_1024.png', 1024);
      await _renderSymbol('app_icon_foreground.svg', 'app_icon_foreground_1024.png', 1024);
      await _renderSymbol('symbol_light.svg', 'symbol_light_1024.png', 1024);
      await _renderSymbol('symbol_dark.svg', 'symbol_dark_1024.png', 1024);
      await _renderSymbol('symbol_mono.svg', 'symbol_mono_1024.png', 1024);
      await _renderSymbol('app_icon_monochrome.svg', 'symbol_mono_adaptive_1024.png', 1024);
      await _renderSymbol('symbol_light.svg', 'splash_logo_light.png', 768);
      await _renderSymbol('symbol_dark.svg', 'splash_logo_dark.png', 768);
      await _renderSymbol('splash_android12_light.svg', 'splash_android12_light.png', 1152);
      await _renderSymbol('splash_android12_dark.svg', 'splash_android12_dark.png', 1152);

      // Android status-bar notification icon: white silhouette per density.
      for (final (density, size) in [('mdpi', 24), ('hdpi', 36), ('xhdpi', 48), ('xxhdpi', 72), ('xxxhdpi', 96)]) {
        final pic = await _svg('assets/brand/svg/symbol_mono.svg');
        final rec = ui.PictureRecorder();
        final canvas = Canvas(rec)..scale(size / 512);
        canvas.saveLayer(null, Paint()..colorFilter = const ColorFilter.mode(Color(0xFFFFFFFF), BlendMode.srcIn));
        canvas
          ..drawPicture(pic)
          ..restore();
        final image = await rec.endRecording().toImage(size, size);
        final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
        File('android/app/src/main/res/drawable-$density/ic_stat_hidayah.png')
          ..createSync(recursive: true)
          ..writeAsBytesSync(bytes!.buffer.asUint8List());
      }

      await _renderLockup('symbol_light.svg', _emerald, _gold, 'logo_primary_light.png');
      await _renderLockup('symbol_dark.svg', _ivory, _gold, 'logo_primary_dark.png');
    });
  });
}
