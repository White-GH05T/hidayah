import 'dart:convert';
import 'dart:io';
import 'dart:isolate';

import 'package:flutter/services.dart';
import 'package:path_provider/path_provider.dart';
import 'package:sqlite3/sqlite3.dart';

/// Opens the two app databases:
///  * `quran.db`  – read-only content, copied from assets on first launch or
///                  when a new content version ships.
///  * `user.db`   – bookmarks, history and other personal data. Never shipped,
///                  never overwritten by content updates.
abstract final class DatabaseFiles {
  static const quranAsset = 'assets/db/quran.db';
  static const quranManifestAsset = 'assets/db/quran_db.json';

  static Future<Directory> _dir() async {
    final dir = await getApplicationSupportDirectory();
    if (!dir.existsSync()) dir.createSync(recursive: true);
    return dir;
  }

  static Future<Database> openQuran({AssetBundle? bundle}) async {
    final assets = bundle ?? rootBundle;
    final manifest = jsonDecode(await assets.loadString(quranManifestAsset)) as Map<String, dynamic>;
    final version = manifest['contentVersion'] as String;
    final dir = await _dir();
    final file = File('${dir.path}/quran_$version.db');

    if (!file.existsSync() || file.lengthSync() != manifest['bytes']) {
      final data = await assets.load(quranAsset);
      final tmp = File('${file.path}.tmp');
      await tmp.writeAsBytes(data.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes), flush: true);
      await tmp.rename(file.path);
      // Remove superseded content versions.
      for (final old in dir.listSync().whereType<File>()) {
        final name = old.uri.pathSegments.last;
        if (name.startsWith('quran_') && name.endsWith('.db') && old.path != file.path) {
          old.deleteSync();
        }
      }
    }
    return sqlite3.open(file.path, mode: OpenMode.readOnly);
  }

  static const hadithAsset = 'assets/db/hadith.db.gz';
  static const hadithManifestAsset = 'assets/db/hadith_db.json';

  /// The Hadith database ships gzip-compressed (16 MB instead of 62 MB) and
  /// is unpacked once, on first use of the Hadith module, off the UI thread.
  /// gzip's CRC check rejects a damaged asset; the size is checked as well.
  static Future<Database> openHadith({AssetBundle? bundle, Directory? directory}) async {
    final assets = bundle ?? rootBundle;
    final manifest = jsonDecode(await assets.loadString(hadithManifestAsset)) as Map<String, dynamic>;
    final version = manifest['contentVersion'] as String;
    final bytes = manifest['bytes'] as int;
    final dir = directory ?? await _dir();
    final file = File('${dir.path}/hadith_$version.db');

    if (!file.existsSync() || file.lengthSync() != bytes) {
      final data = await assets.load(hadithAsset);
      final compressed = data.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes);
      final path = file.path;
      await Isolate.run(() {
        final raw = GZipCodec().decode(compressed);
        if (raw.length != bytes) throw StateError('hadith.db: unexpected size ${raw.length}');
        final tmp = File('$path.tmp')..writeAsBytesSync(raw, flush: true);
        tmp.renameSync(path);
      });
      for (final old in dir.listSync().whereType<File>()) {
        final name = old.uri.pathSegments.last;
        if (name.startsWith('hadith_') && name.endsWith('.db') && old.path != file.path) old.deleteSync();
      }
    }
    return sqlite3.open(file.path, mode: OpenMode.readOnly);
  }

  static Future<Database> openUser() async {
    final dir = await _dir();
    return sqlite3.open('${dir.path}/user.db');
  }
}
