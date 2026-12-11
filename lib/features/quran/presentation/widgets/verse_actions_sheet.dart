import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../shared/widgets/quran_text.dart';
import '../../../bookmarks/domain/entities/bookmark.dart';
import '../../../bookmarks/presentation/widgets/bookmark_editor_sheet.dart';
import '../../../reminders/domain/reminder.dart';
import '../../../reminders/presentation/screens/reminders_screen.dart';
import '../../domain/entities/quran_entities.dart';
import '../controllers/quran_providers.dart';
import '../controllers/reading_preferences.dart';
import 'verse_view.dart';

/// Actions for a tapped verse: bookmark, copy, footnotes.
Future<void> showVerseActions(
  BuildContext context, {
  required Verse verse,
  required Surah surah,
  required List<Bookmark> bookmarks,
}) =>
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) => _VerseActions(host: context, verse: verse, surah: surah, bookmarks: bookmarks),
    );

class _VerseActions extends ConsumerWidget {
  const _VerseActions({required this.host, required this.verse, required this.surah, required this.bookmarks});

  /// The reader's context; the sheet's own context is gone once it closes.
  final BuildContext host;
  final Verse verse;
  final Surah surah;
  final List<Bookmark> bookmarks;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final prefs = ref.watch(readingPreferencesProvider);
    final languages = prefs.translationMode.languages;
    final footnotes = {
      for (final l in languages)
        if (verse.translations[l]?.footnotes case final String f) l: f,
    };
    final reference = '${surah.nameTransliterated} ${verse.surah}:${verse.ayah}';
    final messenger = ScaffoldMessenger.of(context);

    Future<void> copy() async {
      final sources = ref.read(quranSourcesProvider);
      final buffer = StringBuffer(verse.arabic(prefs.arabicStyle.script));
      for (final l in languages.toList()..sort()) {
        final t = verse.translations[l];
        if (t == null) continue;
        final source = sources.translations.where((s) => s.language == l).firstOrNull;
        buffer
          ..writeln()
          ..writeln()
          ..write(t.text.replaceAll(RegExp(r'\[\d+\]'), ''));
        if (source != null) buffer.write(' (${source.title})');
      }
      buffer
        ..writeln()
        ..writeln()
        ..write('— $reference · ${l10n.arabicTextSource(sources.arabicSource)}');
      await Clipboard.setData(ClipboardData(text: buffer.toString()));
      if (context.mounted) Navigator.pop(context);
      messenger.showSnackBar(SnackBar(content: Text(l10n.copied)));
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(8, 0, 8, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(reference, style: theme.textTheme.titleMedium),
                Text(
                  '${l10n.juzNumber(verse.juz)} · ${l10n.hizbQuarter(verse.hizb, verse.quarterInHizb)} · ${l10n.pageNumber(verse.page)}',
                  style: theme.textTheme.bodySmall,
                ),
                const SizedBox(height: 8),
                QuranText(verse.arabic(prefs.arabicStyle.script), fontSize: 24, textAlign: TextAlign.right),
              ],
            ),
          ),
          const Divider(height: 24),
          if (bookmarks.isEmpty)
            ListTile(
              leading: const Icon(Icons.bookmark_add_outlined),
              title: Text(l10n.addBookmark),
              onTap: () async {
                Navigator.pop(context);
                await showBookmarkEditor(
                  host,
                  surah: verse.surah,
                  ayah: verse.ayah,
                  verseCount: surah.verseCount,
                  surahName: surah.nameTransliterated,
                );
              },
            )
          else
            for (final b in bookmarks)
              ListTile(
                leading: Icon(Icons.bookmark_rounded, color: b.color != null ? Color(b.color!) : context.reading.accent),
                title: Text(l10n.editBookmark),
                subtitle: Text([b.reference, if (b.note != null) b.note!].join(' · '), maxLines: 2, overflow: TextOverflow.ellipsis),
                onTap: () async {
                  Navigator.pop(context);
                  await showBookmarkEditor(
                    host,
                    surah: verse.surah,
                    ayah: verse.ayah,
                    verseCount: surah.verseCount,
                    surahName: surah.nameTransliterated,
                    existing: b,
                  );
                },
              ),
          if (bookmarks.isNotEmpty)
            ListTile(
              leading: const Icon(Icons.bookmark_add_outlined),
              title: Text(l10n.addToAnotherCollection),
              onTap: () async {
                Navigator.pop(context);
                await showBookmarkEditor(
                  host,
                  surah: verse.surah,
                  ayah: verse.ayah,
                  verseCount: surah.verseCount,
                  surahName: surah.nameTransliterated,
                );
              },
            ),
          ListTile(
            leading: const Icon(Icons.copy_rounded),
            title: Text(l10n.copyVerse),
            onTap: copy,
          ),
          ListTile(
            leading: const Icon(Icons.alarm_add_rounded),
            title: Text(l10n.remindMeToRead),
            onTap: () async {
              Navigator.pop(context);
              await showReminderEditor(
                host,
                initial: Reminder(
                  id: 0,
                  kind: ReminderKind.verse,
                  title: l10n.readVerseReminder(reference),
                  hour: 20,
                  minute: 0,
                  route: '/quran/${verse.surah}?ayah=${verse.ayah}&highlight=1',
                ),
              );
            },
          ),
          if (footnotes.isNotEmpty)
            ExpansionTile(
              leading: const Icon(Icons.notes_rounded),
              title: Text(l10n.footnotes),
              childrenPadding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
              expandedCrossAxisAlignment: CrossAxisAlignment.start,
              children: [
                for (final MapEntry(key: lang, value: text) in footnotes.entries) ...[
                  Text(translationLabels[lang]!.toUpperCase(),
                      style: theme.textTheme.labelSmall?.copyWith(color: context.reading.accent)),
                  const SizedBox(height: 4),
                  SelectableText(text, style: theme.textTheme.bodyMedium),
                  const SizedBox(height: 12),
                ],
              ],
            ),
        ],
      ),
    );
  }
}
