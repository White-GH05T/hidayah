import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/services/share_service.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/theme/app_typography.dart';
import '../../data/hadith_repository.dart';
import '../../domain/hadith.dart';
import '../hadith_providers.dart';

/// "Sahih al-Bukhari 1", "Sahih Muslim 8a", "Sahih Muslim, Introduction 3",
/// or for entries the source gives no reference: "Sahih Muslim (edition no. 7555)".
String hadithReference(AppLocalizations l10n, HadithCollection? c, Hadith h, String lang) {
  final name = c?.name(lang) ?? h.collection;
  final n = h.number;
  if (n == null) return '$name (${l10n.hadithEditionNumber(h.editionNumber)})';
  if (n.startsWith('Introduction ')) return '$name, ${l10n.hadithIntroduction} ${n.substring(13)}';
  return '$name $n';
}

/// "Book 1, Hadith 1" or a note that the source gives no book reference.
String hadithInBook(AppLocalizations l10n, Hadith h) =>
    h.inBook == null ? l10n.hadithNoBookReference : l10n.hadithInBook(h.book, h.inBook!);

String bookTitle(AppLocalizations l10n, HadithBook b) =>
    b.number == 0 && b.collection == 'muslim' ? l10n.hadithIntroduction : b.nameEn;

/// One hadith: reference, Arabic original, then the chosen translations,
/// each labelled with its language and translator.
class HadithCard extends ConsumerWidget {
  const HadithCard({super.key, required this.hadith, required this.repository, this.highlighted = false});

  final Hadith hadith;
  final HadithRepository repository;
  final bool highlighted;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final reading = context.reading;
    final lang = Localizations.localeOf(context).languageCode;
    final display = ref.watch(hadithDisplayProvider);
    final mark = ref.watch(hadithMarkProvider(hadith.key));
    final collection = repository.collection(hadith.collection);

    Widget missing(String text) => Text(text, style: theme.textTheme.bodySmall?.copyWith(fontStyle: FontStyle.italic));

    Widget translation(String languageCode, String text, String label) => Padding(
          padding: const EdgeInsets.only(top: 14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label.toUpperCase(), style: theme.textTheme.labelSmall?.copyWith(color: reading.accent)),
              const SizedBox(height: 4),
              text.isEmpty
                  ? missing(l10n.hadithTranslationMissing)
                  : SelectableText(
                      text,
                      style: AppTypography.translation(color: reading.translationInk, languageCode: languageCode),
                    ),
            ],
          ),
        );

    return Card(
      shape: highlighted
          ? RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
              side: BorderSide(color: reading.verseHighlightBorder, width: 1.5),
            )
          : null,
      color: highlighted ? reading.verseHighlight : null,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 8, 4, 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(hadithReference(l10n, collection, hadith, lang), style: theme.textTheme.titleSmall),
                      Text(hadithInBook(l10n, hadith), style: theme.textTheme.bodySmall),
                    ],
                  ),
                ),
                IconButton(
                  tooltip: mark?.bookmarked == true ? l10n.removeBookmark : l10n.addBookmark,
                  onPressed: () => ref.toggleHadithBookmark(hadith),
                  icon: Icon(
                    mark?.bookmarked == true ? Icons.bookmark_rounded : Icons.bookmark_add_outlined,
                    color: mark?.bookmarked == true ? reading.accent : null,
                  ),
                ),
                IconButton(
                  tooltip: l10n.moreActions,
                  onPressed: () => showHadithActions(context, ref, hadith, repository),
                  icon: const Icon(Icons.more_vert_rounded),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Padding(
              padding: const EdgeInsets.only(right: 12),
              child: hadith.textAr.isEmpty
                  ? missing(l10n.hadithArabicMissing)
                  : SelectableText(
                      hadith.textAr,
                      textDirection: TextDirection.rtl,
                      textAlign: TextAlign.right,
                      style: TextStyle(
                        fontFamily: AppFonts.uiArabic,
                        fontSize: display.arabicSize,
                        height: 1.9,
                        color: reading.arabicInk,
                      ),
                    ),
            ),
            Padding(
              padding: const EdgeInsets.only(right: 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (display.showEnglish(lang))
                    translation('en', hadith.textEn, l10n.hadithTranslationLabel(l10n.languageEnglish, collection?.translatorEn ?? '')),
                  if (display.showTamil(lang))
                    translation('ta', hadith.textTa, l10n.hadithTranslationLabel(l10n.languageTamil, collection?.translatorTa ?? l10n.translatorNotNamed)),
                  if (mark?.hasNote == true)
                    Padding(
                      padding: const EdgeInsets.only(top: 14),
                      child: Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(color: reading.surfaceAlt, borderRadius: BorderRadius.circular(12)),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Icon(Icons.edit_note_rounded, size: 18, color: reading.accent),
                            const SizedBox(width: 8),
                            Expanded(child: Text(mark!.note!, style: theme.textTheme.bodyMedium)),
                          ],
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Text for sharing or copying: the hadith with its full reference and the
/// source of each text, so it is never passed on without attribution.
String hadithShareText(AppLocalizations l10n, HadithRepository repo, Hadith h, String lang, HadithDisplay display) {
  final c = repo.collection(h.collection);
  final parts = <String>[
    if (h.textAr.isNotEmpty) h.textAr,
    if (display.showEnglish(lang) && h.textEn.isNotEmpty) h.textEn,
    if (display.showTamil(lang) && h.textTa.isNotEmpty) h.textTa,
  ];
  if (parts.length < 2 && h.textEn.isNotEmpty && !parts.contains(h.textEn)) parts.add(h.textEn);
  final translators = [
    if (parts.contains(h.textEn)) '${l10n.languageEnglish}: ${c?.translatorEn ?? ''}',
    if (parts.contains(h.textTa)) '${l10n.languageTamil}: ${c?.translatorTa ?? l10n.translatorNotNamed}',
  ];
  return [
    ...parts,
    '— ${hadithReference(l10n, c, h, lang)} · ${hadithInBook(l10n, h)}',
    if (translators.isNotEmpty) l10n.hadithShareTranslation(translators.join('; ')),
    l10n.hadithShareSource(repo.sources().source),
  ].join('\n\n');
}

Future<void> showHadithActions(BuildContext context, WidgetRef ref, Hadith h, HadithRepository repo) async {
  final l10n = AppLocalizations.of(context);
  final lang = Localizations.localeOf(context).languageCode;
  final display = ref.read(hadithDisplayProvider);
  final mark = ref.read(hadithMarkProvider(h.key));
  final action = await showModalBottomSheet<String>(
    context: context,
    showDragHandle: true,
    builder: (context) => SafeArea(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ListTile(
            leading: Icon(mark?.bookmarked == true ? Icons.bookmark_remove_outlined : Icons.bookmark_add_outlined),
            title: Text(mark?.bookmarked == true ? l10n.removeBookmark : l10n.addBookmark),
            onTap: () => Navigator.pop(context, 'bookmark'),
          ),
          ListTile(
            leading: const Icon(Icons.edit_note_rounded),
            title: Text(mark?.hasNote == true ? l10n.editNote : l10n.addNote),
            onTap: () => Navigator.pop(context, 'note'),
          ),
          ListTile(
            leading: const Icon(Icons.ios_share_rounded),
            title: Text(l10n.share),
            onTap: () => Navigator.pop(context, 'share'),
          ),
          ListTile(
            leading: const Icon(Icons.copy_rounded),
            title: Text(l10n.copyText),
            onTap: () => Navigator.pop(context, 'copy'),
          ),
          ListTile(
            leading: const Icon(Icons.info_outline_rounded),
            title: Text(l10n.hadithReferenceInfo),
            onTap: () => Navigator.pop(context, 'info'),
          ),
        ],
      ),
    ),
  );
  if (!context.mounted) return;
  switch (action) {
    case 'bookmark':
      ref.toggleHadithBookmark(h);
    case 'note':
      await showHadithNoteEditor(context, ref, h);
    case 'share':
      await ref.read(shareServiceProvider).shareText(
            hadithShareText(l10n, repo, h, lang, display),
            subject: hadithReference(l10n, repo.collection(h.collection), h, lang),
          );
    case 'copy':
      await Clipboard.setData(ClipboardData(text: hadithShareText(l10n, repo, h, lang, display)));
      if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(l10n.copied)));
    case 'info':
      await showHadithReferenceInfo(context, h, repo);
  }
}

Future<void> showHadithNoteEditor(BuildContext context, WidgetRef ref, Hadith h) async {
  final text = await showModalBottomSheet<String>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (context) => _NoteSheet(initial: ref.read(hadithMarkProvider(h.key))?.note ?? ''),
  );
  if (text != null) ref.setHadithNote(h, text);
}

/// Owns its text controller, so it lives exactly as long as the sheet
/// (including the closing animation).
class _NoteSheet extends StatefulWidget {
  const _NoteSheet({required this.initial});

  final String initial;

  @override
  State<_NoteSheet> createState() => _NoteSheetState();
}

class _NoteSheetState extends State<_NoteSheet> {
  late final _controller = TextEditingController(text: widget.initial);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Padding(
      padding: EdgeInsets.fromLTRB(20, 0, 20, MediaQuery.viewInsetsOf(context).bottom + 20),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(l10n.hadithNoteTitle, style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 12),
          TextField(
            controller: _controller,
            autofocus: true,
            minLines: 3,
            maxLines: 8,
            textCapitalization: TextCapitalization.sentences,
            decoration: InputDecoration(
              hintText: l10n.hadithNoteHint,
              border: const OutlineInputBorder(borderRadius: BorderRadius.all(Radius.circular(14))),
            ),
          ),
          const SizedBox(height: 12),
          FilledButton(onPressed: () => Navigator.pop(context, _controller.text), child: Text(l10n.save)),
        ],
      ),
    );
  }
}

Future<void> showHadithReferenceInfo(BuildContext context, Hadith h, HadithRepository repo) {
  final l10n = AppLocalizations.of(context);
  final lang = Localizations.localeOf(context).languageCode;
  final c = repo.collection(h.collection);
  final book = repo.book(h.collection, h.book);
  final src = repo.sources();
  final theme = Theme.of(context);
  Widget row(String label, String value) => Padding(
        padding: const EdgeInsets.only(bottom: 10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label.toUpperCase(), style: theme.textTheme.labelSmall),
            SelectableText(value, style: theme.textTheme.bodyMedium),
          ],
        ),
      );
  return showModalBottomSheet<void>(
    context: context,
    showDragHandle: true,
    isScrollControlled: true,
    builder: (context) => SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(l10n.hadithReferenceInfo, style: theme.textTheme.titleMedium),
            const SizedBox(height: 16),
            row(l10n.hadithCollection, '${c?.nameEn ?? h.collection} · ${c?.nameAr ?? ''}'),
            row(l10n.hadithReference, hadithReference(l10n, c, h, lang)),
            if (c?.numbering == 'fuad_abd_al_baqi') row(l10n.hadithNumbering, l10n.hadithNumberingAbdulBaqi),
            row(l10n.hadithBook, book == null ? '${h.book}' : '${h.book} – ${bookTitle(l10n, book)}'),
            row(l10n.hadithInBookLabel, hadithInBook(l10n, h)),
            row(l10n.hadithEditionNumberLabel, h.editionNumber),
            row(l10n.hadithTranslators, [
              '${l10n.languageEnglish}: ${c?.translatorEn ?? ''}',
              '${l10n.languageTamil}: ${c?.translatorTa ?? l10n.translatorNotNamed}',
            ].join('\n')),
            row(l10n.hadithSource, '${src.source} (${src.url})\n${l10n.hadithSourceCommit(src.commit.substring(0, 12))}\n${src.license}'),
            Text(l10n.hadithSourceNote, style: theme.textTheme.bodySmall?.copyWith(fontStyle: FontStyle.italic)),
          ],
        ),
      ),
    ),
  );
}
