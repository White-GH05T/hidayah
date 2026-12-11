import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/reciter.dart';
import 'recitation_providers.dart';

/// Progress of surah downloads, keyed by `reciterId:surah`.
/// Downloads continue when the sheet that started them is closed.
class SurahDownloadController extends Notifier<Map<String, int>> {
  final _cancelled = <String>{};
  final _errors = <String>{};

  @override
  Map<String, int> build() => const {};

  static String key(Reciter r, int surah) => '${r.id}:$surah';

  bool isDownloading(Reciter r, int surah) => state.containsKey(key(r, surah));
  bool hasError(Reciter r, int surah) => _errors.contains(key(r, surah));

  Future<void> download(Reciter r, int surah, int verseCount) async {
    final k = key(r, surah);
    if (state.containsKey(k)) return;
    _cancelled.remove(k);
    _errors.remove(k);
    state = {...state, k: 0};
    try {
      await ref.read(recitationRepositoryProvider).downloadSurah(
            r,
            surah,
            verseCount,
            onProgress: (done) {
              if (ref.mounted) state = {...state, k: done};
            },
            isCancelled: () => _cancelled.contains(k),
          );
    } catch (_) {
      _errors.add(k);
    } finally {
      if (ref.mounted) state = {...state}..remove(k);
    }
  }

  void cancel(Reciter r, int surah) => _cancelled.add(key(r, surah));

  /// Re-notifies listeners after files change on disk (e.g. a deletion).
  void refresh() => state = {...state};
}

final surahDownloadProvider =
    NotifierProvider<SurahDownloadController, Map<String, int>>(SurahDownloadController.new);
