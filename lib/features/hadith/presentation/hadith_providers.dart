import 'dart:convert';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hidayah/core/services/sql.dart';

import '../../../core/services/database_files.dart';
import '../../../core/services/database_providers.dart';
import '../../../core/services/preferences_service.dart';
import '../../prayer_times/presentation/controllers/prayer_providers.dart';
import '../data/hadith_repository.dart';
import '../domain/hadith.dart';

/// Opened when a Hadith screen or the daily hadith first needs it. The first
/// time, the database is unpacked in a background isolate, so the dashboard
/// appears at once and the daily hadith joins it when ready.
final hadithDatabaseProvider = FutureProvider<Database>((ref) async {
  final db = await DatabaseFiles.openHadith();
  ref.onDispose(db.close);
  return db;
});

final hadithRepositoryProvider = FutureProvider<HadithRepository>(
  (ref) async => HadithRepository(await ref.watch(hadithDatabaseProvider.future)),
);

final hadithMarksRepositoryProvider = Provider<HadithMarksRepository>(
  (ref) => HadithMarksRepository(ref.watch(userDatabaseProvider)),
);

class _Revision extends Notifier<int> {
  @override
  int build() => 0;
  void bump() => state++;
}

final hadithMarksRevisionProvider = NotifierProvider<_Revision, int>(_Revision.new);

final hadithMarkProvider = Provider.family<HadithMark?, String>((ref, key) {
  ref.watch(hadithMarksRevisionProvider);
  return ref.read(hadithMarksRepositoryProvider).get(key);
});

final hadithMarksProvider = Provider<List<HadithMark>>((ref) {
  ref.watch(hadithMarksRevisionProvider);
  return ref.read(hadithMarksRepositoryProvider).all();
});

final dailyHadithProvider = FutureProvider<Hadith>((ref) async {
  final repo = await ref.watch(hadithRepositoryProvider.future);
  final now = ref.read(clockProvider)();
  return repo.daily(now);
});

/// Which translations are shown under the Arabic. Until the reader chooses,
/// the app language decides: Tamil shows Tamil, otherwise English.
@immutable
class HadithDisplay {
  const HadithDisplay({this.english, this.tamil, this.arabicSize = 22});

  factory HadithDisplay.fromJson(Map<String, dynamic> j) => HadithDisplay(
        english: j['english'] as bool?,
        tamil: j['tamil'] as bool?,
        arabicSize: (j['arabicSize'] as num?)?.toDouble() ?? 22,
      );

  final bool? english;
  final bool? tamil;
  final double arabicSize;

  bool showEnglish(String lang) => english ?? lang != 'ta';
  bool showTamil(String lang) => tamil ?? lang == 'ta';

  HadithDisplay copyWith({bool? english, bool? tamil, double? arabicSize}) => HadithDisplay(
        english: english ?? this.english,
        tamil: tamil ?? this.tamil,
        arabicSize: arabicSize ?? this.arabicSize,
      );

  Map<String, dynamic> toJson() => {'english': english, 'tamil': tamil, 'arabicSize': arabicSize};
}

class HadithDisplayController extends Notifier<HadithDisplay> {
  @override
  HadithDisplay build() {
    final raw = ref.read(preferencesServiceProvider).hadithDisplay;
    if (raw == null) return const HadithDisplay();
    try {
      return HadithDisplay.fromJson(jsonDecode(raw) as Map<String, dynamic>);
    } on FormatException {
      return const HadithDisplay();
    }
  }

  Future<void> update(HadithDisplay Function(HadithDisplay) change) async {
    state = change(state);
    await ref.read(preferencesServiceProvider).setHadithDisplay(jsonEncode(state.toJson()));
  }
}

final hadithDisplayProvider = NotifierProvider<HadithDisplayController, HadithDisplay>(HadithDisplayController.new);

extension HadithMarkActions on WidgetRef {
  void toggleHadithBookmark(Hadith h) {
    final current = read(hadithMarkProvider(h.key))?.bookmarked ?? false;
    read(hadithMarksRepositoryProvider).setBookmarked(h.key, !current);
    read(hadithMarksRevisionProvider.notifier).bump();
  }

  void setHadithNote(Hadith h, String? note) {
    read(hadithMarksRepositoryProvider).setNote(h.key, note);
    read(hadithMarksRevisionProvider.notifier).bump();
  }
}

/// Builds [builder] once the Hadith database is ready.
class HadithReady extends ConsumerWidget {
  const HadithReady({super.key, required this.builder, required this.loading, required this.error});

  final Widget Function(HadithRepository repo) builder;
  final Widget loading;
  final Widget Function(Object error) error;

  @override
  Widget build(BuildContext context, WidgetRef ref) => ref.watch(hadithRepositoryProvider).when(
        data: builder,
        loading: () => loading,
        error: (e, _) => error(e),
      );
}
