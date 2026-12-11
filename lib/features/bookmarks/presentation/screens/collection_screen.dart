import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/routing/app_router.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../quran/domain/entities/quran_entities.dart';
import '../../../quran/presentation/controllers/quran_providers.dart';
import '../../../quran/presentation/controllers/reading_preferences.dart';
import '../../domain/entities/bookmark.dart';
import '../controllers/bookmarks_providers.dart';
import '../widgets/bookmark_editor_sheet.dart';
import 'bookmarks_screen.dart';

/// Bookmarks in one collection, with verse preview and personal note.
class CollectionScreen extends ConsumerWidget {
  const CollectionScreen({super.key, required this.collectionId});

  final int collectionId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final collection = ref.watch(collectionsProvider).where((c) => c.id == collectionId).firstOrNull;
    if (collection == null) {
      return Scaffold(appBar: AppBar(), body: Center(child: Text(l10n.collectionMissing)));
    }
    final bookmarks = ref.watch(collectionBookmarksProvider(collectionId));
    final repo = ref.watch(quranRepositoryProvider);
    final script = ref.watch(readingPreferencesProvider.select((p) => p.arabicStyle));

    return Scaffold(
      appBar: AppBar(
        title: Text(collection.name),
        actions: [CollectionMenu(collection: collection, onDeleted: () => context.pop())],
      ),
      body: bookmarks.isEmpty
          ? Center(
              child: Padding(
                padding: const EdgeInsets.all(32),
                child: Text(l10n.collectionEmpty, textAlign: TextAlign.center),
              ),
            )
          : ListView.separated(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
              itemCount: bookmarks.length,
              separatorBuilder: (_, _) => const SizedBox(height: 10),
              itemBuilder: (context, i) {
                final b = bookmarks[i];
                final surah = repo.surah(b.surah);
                final verse = repo.verse(VerseRef(b.surah, b.ayahStart));
                final color = Color(bookmarkColorValue(b, {collection.id: collection.color}));
                return Card(
                  clipBehavior: Clip.antiAlias,
                  child: InkWell(
                    onTap: () => context.push(Routes.reader(b.surah, ayah: b.ayahStart, highlight: true)),
                    child: IntrinsicHeight(
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Container(width: 5, color: color),
                          Expanded(
                            child: Padding(
                              padding: const EdgeInsets.fromLTRB(14, 12, 4, 12),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  Row(
                                    children: [
                                      Expanded(
                                        child: Text('${surah.nameTransliterated} ${b.reference}',
                                            style: theme.textTheme.titleSmall),
                                      ),
                                      IconButton(
                                        tooltip: l10n.editBookmark,
                                        icon: const Icon(Icons.edit_outlined, size: 20),
                                        onPressed: () => showBookmarkEditor(
                                          context,
                                          surah: b.surah,
                                          ayah: b.ayahStart,
                                          verseCount: surah.verseCount,
                                          surahName: surah.nameTransliterated,
                                          existing: b,
                                        ),
                                      ),
                                    ],
                                  ),
                                  Text(
                                    verse.arabic(script.script),
                                    textDirection: TextDirection.rtl,
                                    textAlign: TextAlign.right,
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                    style: AppTypography.quran(
                                      color: context.reading.arabicInk,
                                      fontSize: 22,
                                      fontFamily: script.fontFamily,
                                      height: 1.9,
                                    ),
                                  ),
                                  if (b.note != null) ...[
                                    const SizedBox(height: 6),
                                    Container(
                                      padding: const EdgeInsets.all(10),
                                      decoration: BoxDecoration(
                                        color: context.reading.surfaceAlt,
                                        borderRadius: BorderRadius.circular(10),
                                      ),
                                      child: Text(b.note!, style: theme.textTheme.bodyMedium),
                                    ),
                                  ],
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
    );
  }
}
