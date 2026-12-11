// Finishes `flutter build web` for deployment:
//   dart run tool/web/finalize_build.dart [build/web]
//
// Writes the precache list and a build hash into `sw.js` and removes
// Flutter's own service worker files, which Hidayah does not use.
import 'dart:convert';
import 'dart:io';

import 'package:crypto/crypto.dart';

/// Loaded on demand and cached when first used, instead of on install.
const _lazy = {
  'assets/assets/db/hadith.db.gz',
  'assets/NOTICES', // licence page only
};

/// Not needed by the browser at run time.
bool _skip(String path) =>
    path == 'sw.js' ||
    path == 'flutter_service_worker.js' ||
    path == '.last_build_id' ||
    path == 'vercel.json' ||
    path.startsWith('.vercel/') ||
    path.endsWith('.map') ||
    path.endsWith('.symbols') ||
    path.startsWith('assets/assets/audio/') ||
    path.startsWith('canvaskit/') && path.contains('skwasm') && !_usesWasm ||
    _lazy.contains(path);

late final bool _usesWasm;

void main(List<String> args) {
  final root = Directory(args.isEmpty ? 'build/web' : args.first);
  final sw = File('${root.path}/sw.js');
  if (!sw.existsSync()) {
    stderr.writeln('${sw.path} not found: run `flutter build web` first.');
    exit(1);
  }
  _usesWasm = File('${root.path}/main.dart.wasm').existsSync();
  final flutterWorker = File('${root.path}/flutter_service_worker.js');
  if (flutterWorker.existsSync()) flutterWorker.deleteSync();

  final files = root
      .listSync(recursive: true)
      .whereType<File>()
      .map((f) => f.path.substring(root.path.length + 1).replaceAll(Platform.pathSeparator, '/'))
      .toList()
    ..sort();

  final digest = AccumulatorSink<Digest>();
  final hasher = sha256.startChunkedConversion(digest);
  final precache = <String>[];
  var bytes = 0;
  for (final path in files) {
    final file = File('${root.path}/$path');
    if (path != 'sw.js') {
      hasher
        ..add(utf8.encode(path))
        ..add(file.readAsBytesSync());
    }
    if (_skip(path)) continue;
    precache.add(Uri(path: path).toString());
    bytes += file.lengthSync();
  }
  hasher.close();
  final build = digest.events.single.toString().substring(0, 16);

  final source = sw.readAsStringSync();
  if (!source.contains('__HIDAYAH_PRECACHE__')) {
    stderr.writeln('sw.js was already finalized.');
    exit(1);
  }
  sw.writeAsStringSync(source
      .replaceFirst("'__HIDAYAH_BUILD__'", jsonEncode(build))
      .replaceFirst('__HIDAYAH_PRECACHE__', const JsonEncoder.withIndent('  ').convert(precache)));
  stdout.writeln('sw.js: build $build, ${precache.length} files precached '
      '(${(bytes / 1024 / 1024).toStringAsFixed(1)} MB).');
}

class AccumulatorSink<T> implements Sink<T> {
  final events = <T>[];
  @override
  void add(T event) => events.add(event);
  @override
  void close() {}
}
