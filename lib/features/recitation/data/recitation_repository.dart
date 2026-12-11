import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart' show kIsWeb;

import '../domain/recitation_player.dart';
import '../domain/reciter.dart';

/// Locates verse audio: a downloaded file when available, otherwise the
/// EveryAyah stream. Downloads are stored per reciter under
/// `<app support>/recitations/<folder>/SSSAAA.mp3`.
///
/// In the browser there is no file system: verses always stream, and the
/// service worker keeps recently played verses for offline use.
class RecitationRepository {
  RecitationRepository(this._root, {HttpClient Function()? httpClient})
      : _httpClient = httpClient ?? HttpClient.new;

  final Directory _root;
  final HttpClient Function() _httpClient;

  static const baseUrl = 'https://everyayah.com/data';

  static String fileName(int surah, int ayah) =>
      '${surah.toString().padLeft(3, '0')}${ayah.toString().padLeft(3, '0')}.mp3';

  Uri remoteUri(Reciter r, int surah, int ayah) =>
      Uri.parse('$baseUrl/${r.everyAyahFolder}/${fileName(surah, ayah)}');

  Directory _dir(Reciter r) => Directory('${_root.path}/recitations/${r.everyAyahFolder}');

  File localFile(Reciter r, int surah, int ayah) => File('${_dir(r).path}/${fileName(surah, ayah)}');

  /// False in the browser, where per-surah downloads are not offered.
  static bool get supportsDownloads => !kIsWeb;

  AudioTrack track(Reciter r, int surah, int ayah) {
    if (!supportsDownloads) return UrlTrack(remoteUri(r, surah, ayah));
    final file = localFile(r, surah, ayah);
    return file.existsSync() ? FileTrack(file.path) : UrlTrack(remoteUri(r, surah, ayah));
  }

  int downloadedCount(Reciter r, int surah, int verseCount) {
    if (!supportsDownloads) return 0;
    var n = 0;
    for (var a = 1; a <= verseCount; a++) {
      if (localFile(r, surah, a).existsSync()) n++;
    }
    return n;
  }

  bool isSurahDownloaded(Reciter r, int surah, int verseCount) =>
      downloadedCount(r, surah, verseCount) == verseCount;

  /// Downloads every missing verse of [surah]. [onProgress] receives the
  /// number of verses available offline. Completes early if [isCancelled]
  /// becomes true. Files are written atomically (temp file, then rename).
  Future<void> downloadSurah(
    Reciter r,
    int surah,
    int verseCount, {
    void Function(int done)? onProgress,
    bool Function()? isCancelled,
  }) async {
    if (!supportsDownloads) throw UnsupportedError('Downloads are not available in the browser');
    final dir = _dir(r)..createSync(recursive: true);
    final client = _httpClient()..connectionTimeout = const Duration(seconds: 20);
    try {
      var done = downloadedCount(r, surah, verseCount);
      onProgress?.call(done);
      for (var a = 1; a <= verseCount; a++) {
        if (isCancelled?.call() ?? false) return;
        final target = localFile(r, surah, a);
        if (target.existsSync()) continue;
        final request = await client.getUrl(remoteUri(r, surah, a));
        final response = await request.close();
        if (response.statusCode != 200) {
          await response.drain<void>();
          throw HttpException('HTTP ${response.statusCode}', uri: remoteUri(r, surah, a));
        }
        final tmp = File('${dir.path}/${fileName(surah, a)}.part');
        await response.pipe(tmp.openWrite());
        await tmp.rename(target.path);
        onProgress?.call(++done);
      }
    } finally {
      client.close(force: true);
    }
  }

  void deleteSurah(Reciter r, int surah, int verseCount) {
    if (!supportsDownloads) return;
    for (var a = 1; a <= verseCount; a++) {
      final f = localFile(r, surah, a);
      if (f.existsSync()) f.deleteSync();
    }
  }

  /// Total bytes of downloaded audio for every reciter.
  int downloadedBytes() {
    if (!supportsDownloads) return 0;
    final dir = Directory('${_root.path}/recitations');
    if (!dir.existsSync()) return 0;
    return dir
        .listSync(recursive: true)
        .whereType<File>()
        .where((f) => f.path.endsWith('.mp3'))
        .fold(0, (sum, f) => sum + f.lengthSync());
  }

  void deleteAll() {
    if (!supportsDownloads) return;
    final dir = Directory('${_root.path}/recitations');
    if (dir.existsSync()) dir.deleteSync(recursive: true);
  }
}
