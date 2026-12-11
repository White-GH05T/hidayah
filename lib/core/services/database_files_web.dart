import 'dart:convert';
import 'dart:js_interop';

import 'package:flutter/services.dart';
import 'package:sqlite3/wasm.dart';
import 'package:typed_data/typed_buffers.dart';
import 'package:web/web.dart' as web;

/// Browser version of the app databases, backed by SQLite compiled to
/// WebAssembly (`web/sqlite3.wasm`, from the sqlite3 package's release that
/// matches `pubspec.lock`).
///
///  * `quran.db` and `hadith.db` are read-only content. They are loaded from
///    the bundled assets into memory; the service worker keeps the assets
///    cached, so this also works offline.
///  * `user.db` (bookmarks, notes, history …) lives in IndexedDB, so personal
///    data survives reloads and stays on this device only.
abstract final class DatabaseFiles {
  static const quranAsset = 'assets/db/quran.db';
  static const quranManifestAsset = 'assets/db/quran_db.json';
  static const hadithAsset = 'assets/db/hadith.db.gz';
  static const hadithManifestAsset = 'assets/db/hadith_db.json';

  static Future<_WebSqlite>? _sqlite;

  static Future<_WebSqlite> _load() => _sqlite ??= () async {
        // Resolve against <base href>, not the current route (e.g. /quran/2).
        final sqlite = await WasmSqlite3.loadFromUrl(Uri.parse(web.document.baseURI).resolve('sqlite3.wasm'));
        final memory = InMemoryFileSystem(name: 'hidayah-memory');
        final persistent = await IndexedDbFileSystem.open(dbName: 'hidayah', vfsName: 'hidayah-idb');
        sqlite
          ..registerVirtualFileSystem(memory)
          ..registerVirtualFileSystem(persistent, makeDefault: true);
        return _WebSqlite(sqlite, memory, persistent);
      }();

  static Future<CommonDatabase> openQuran({AssetBundle? bundle}) async {
    final assets = bundle ?? rootBundle;
    final (s, manifest, data) = await (
      _load(),
      assets.loadString(quranManifestAsset),
      assets.load(quranAsset),
    ).wait;
    final expected = (jsonDecode(manifest) as Map<String, dynamic>)['bytes'] as int;
    final bytes = data.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes);
    if (bytes.length != expected) throw StateError('quran.db: unexpected size ${bytes.length}');
    return s.openReadOnly('/quran.db', bytes);
  }

  /// The Hadith database ships gzip-compressed (16 MB instead of 62 MB). The
  /// browser's native `DecompressionStream` unpacks it off the Dart thread.
  static Future<CommonDatabase> openHadith({AssetBundle? bundle}) async {
    final assets = bundle ?? rootBundle;
    final (s, manifest, data) = await (
      _load(),
      assets.loadString(hadithManifestAsset),
      assets.load(hadithAsset),
    ).wait;
    final expected = (jsonDecode(manifest) as Map<String, dynamic>)['bytes'] as int;
    final raw = await _gunzip(data.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes));
    if (raw.length != expected) throw StateError('hadith.db: unexpected size ${raw.length}');
    return s.openReadOnly('/hadith.db', raw);
  }

  static Future<CommonDatabase> openUser() async {
    final s = await _load();
    return s.sqlite.open('/user.db', vfs: s.persistent.name);
  }

  static Future<Uint8List> _gunzip(Uint8List compressed) async {
    final decompressor = web.DecompressionStream('gzip');
    final source = web.Blob([compressed.toJS].toJS).stream();
    final unpacked = source.pipeThrough(
      web.ReadableWritablePair(readable: decompressor.readable, writable: decompressor.writable),
    );
    final buffer = await web.Response(unpacked).arrayBuffer().toDart;
    return buffer.toDart.asUint8List();
  }
}

final class _WebSqlite {
  _WebSqlite(this.sqlite, this.memory, this.persistent);

  final WasmSqlite3 sqlite;
  final InMemoryFileSystem memory;
  final IndexedDbFileSystem persistent;

  CommonDatabase openReadOnly(String path, Uint8List bytes) {
    memory.fileData[path] = Uint8Buffer(bytes.length)..setRange(0, bytes.length, bytes);
    return sqlite.open(path, vfs: memory.name, mode: OpenMode.readOnly);
  }
}
