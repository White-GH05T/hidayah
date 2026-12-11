import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/routing/app_router.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/utilities/arabic_normalizer.dart';
import '../../../learning/domain/learning_content.dart';
import '../../../learning/presentation/learning_providers.dart';
import '../../domain/entities/quran_entities.dart';
import '../../domain/entities/search_results.dart';
import '../controllers/quran_providers.dart';

/// Search surah names, references (2:255), juz / page numbers, and verse
/// text in Arabic (diacritics optional), English or Tamil.
class SearchScreen extends ConsumerStatefulWidget {
  const SearchScreen({super.key, this.initialQuery});

  final String? initialQuery;

  @override
  ConsumerState<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends ConsumerState<SearchScreen> {
  late final _field = TextEditingController(text: widget.initialQuery);
  Timer? _debounce;

  @override
  void initState() {
    super.initState();
    if (widget.initialQuery case final q? when q.isNotEmpty) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _run(q));
    }
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _field.dispose();
    super.dispose();
  }

  void _run(String q) => ref.read(searchControllerProvider.notifier).search(q);

  void _onChanged(String q) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 220), () => _run(q));
    setState(() {});
  }

  void _setQuery(String q) {
    _field.text = q;
    _field.selection = TextSelection.collapsed(offset: q.length);
    _run(q);
    setState(() {});
  }

  void _openVerse(VerseRef r) {
    ref.read(searchControllerProvider.notifier).commit(_field.text);
    context.push(Routes.reader(r.surah, ayah: r.ayah, highlight: true));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final results = ref.watch(searchControllerProvider);
    final hasQuery = _field.text.trim().isNotEmpty;

    return Scaffold(
      appBar: AppBar(
        titleSpacing: 0,
        title: TextField(
          controller: _field,
          autofocus: widget.initialQuery == null,
          textInputAction: TextInputAction.search,
          onChanged: _onChanged,
          onSubmitted: (q) {
            _run(q);
            ref.read(searchControllerProvider.notifier).commit(q);
          },
          decoration: InputDecoration(
            hintText: l10n.searchHint,
            border: InputBorder.none,
            suffixIcon: hasQuery
                ? IconButton(
                    tooltip: l10n.clear,
                    onPressed: () => _setQuery(''),
                    icon: const Icon(Icons.close_rounded),
                  )
                : null,
          ),
        ),
      ),
      body: !hasQuery
          ? _History(onSelect: _setQuery)
          : results.isEmpty && matchingTopics(ref.watch(learningContentProvider).bayanTopics, results.query).isEmpty
              ? _Empty(query: results.query)
              : _Results(results: results, onOpen: _openVerse),
    );
  }
}

class _History extends ConsumerWidget {
  const _History({required this.onSelect});

  final ValueChanged<String> onSelect;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final history = ref.watch(searchHistoryProvider);
    final repo = ref.read(searchHistoryRepositoryProvider);

    return ListView(
      padding: const EdgeInsets.symmetric(vertical: 8),
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 8),
          child: Text(l10n.searchTips, style: theme.textTheme.bodySmall),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final example in ['2:255', 'Kahf', 'الرحمن', 'mercy', 'பொறுமை', 'juz 30'])
                ActionChip(label: Text(example), onPressed: () => onSelect(example)),
            ],
          ),
        ),
        if (history.isNotEmpty) ...[
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 24, 8, 0),
            child: Row(
              children: [
                Expanded(child: Text(l10n.recentSearches.toUpperCase(), style: theme.textTheme.labelSmall)),
                TextButton(
                  onPressed: () {
                    repo.clear();
                    ref.invalidate(searchHistoryProvider);
                  },
                  child: Text(l10n.clearAll),
                ),
              ],
            ),
          ),
          for (final q in history)
            ListTile(
              leading: const Icon(Icons.history_rounded),
              title: Text(q),
              onTap: () => onSelect(q),
              trailing: IconButton(
                tooltip: l10n.remove,
                icon: const Icon(Icons.close_rounded, size: 20),
                onPressed: () {
                  repo.remove(q);
                  ref.invalidate(searchHistoryProvider);
                },
              ),
            ),
        ],
      ],
    );
  }
}

class _Empty extends StatelessWidget {
  const _Empty({required this.query});

  final String query;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.search_off_rounded, size: 48, color: context.reading.accent),
            const SizedBox(height: 12),
            Text(l10n.noResults(query), textAlign: TextAlign.center),
          ],
        ),
      ),
    );
  }
}

class _Results extends ConsumerWidget {
  const _Results({required this.results, required this.onOpen});

  final SearchResults results;
  final ValueChanged<VerseRef> onOpen;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);

    final lang = Localizations.localeOf(context).languageCode;
    final topics = matchingTopics(ref.watch(learningContentProvider).bayanTopics, results.query);
    return ListView(
      padding: const EdgeInsets.only(bottom: 24),
      children: [
        if (topics.isNotEmpty) ...[
          _SectionLabel(l10n.bayanTopics),
          for (final t in topics)
            ListTile(
              leading: const Icon(Icons.topic_outlined),
              title: Text(t.title.of(lang)),
              subtitle: Text(t.verses.join(' · ')),
              trailing: Text(t.nameAr,
                  textDirection: TextDirection.rtl,
                  style: TextStyle(fontFamily: AppFonts.uiArabic, fontSize: 16, color: context.reading.accent)),
              onTap: () => context.push(Routes.bayanTopic(t.id)),
            ),
        ],
        if (results.shortcuts.isNotEmpty) ...[
          _SectionLabel(l10n.goTo),
          for (final s in results.shortcuts)
            switch (s) {
              SurahShortcut(:final surah) => ListTile(
                  leading: const Icon(Icons.menu_book_rounded),
                  title: Text('${surah.number}. ${surah.nameTransliterated}'),
                  subtitle: Text('${surah.nameEnglish} · ${l10n.versesCount(surah.verseCount)}'),
                  trailing: Text(surah.nameArabic,
                      textDirection: TextDirection.rtl,
                      style: TextStyle(fontFamily: AppFonts.uiArabic, fontSize: 18, color: context.reading.accent)),
                  onTap: () => onOpen(VerseRef(surah.number, 1)),
                ),
              VerseShortcut(:final ref, :final surahName) => ListTile(
                  leading: const Icon(Icons.format_quote_rounded),
                  title: Text('$surahName $ref'),
                  onTap: () => onOpen(ref),
                ),
              DivisionShortcut(:final division, :final surahName) => ListTile(
                  leading: const Icon(Icons.bookmark_border_rounded),
                  title: Text(division.kind == DivisionKind.juz
                      ? l10n.juzNumber(division.number)
                      : l10n.pageNumber(division.number)),
                  subtitle: Text('$surahName ${division.start}'),
                  onTap: () => onOpen(division.start),
                ),
            },
        ],
        if (results.verses.isNotEmpty) ...[
          _SectionLabel(results.hasMoreVerses
              ? l10n.topMatchingVerses(results.verses.length)
              : l10n.matchingVerses(results.verses.length)),
          for (final hit in results.verses)
            InkWell(
              onTap: () => onOpen(hit.ref),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text('${hit.surahName} ${hit.ref}',
                        style: theme.textTheme.labelMedium?.copyWith(color: context.reading.accent)),
                    const SizedBox(height: 4),
                    // Arabic is always shown in full Uthmani text, never the
                    // diacritic-stripped search form.
                    ExcludeSemantics(
                      excluding: hit.field != SearchField.arabic,
                      child: Text(
                        hit.arabic,
                        textDirection: TextDirection.rtl,
                        textAlign: TextAlign.right,
                        maxLines: hit.field == SearchField.arabic ? 4 : 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTypography.quran(color: context.reading.arabicInk, fontSize: 21, height: 1.9),
                      ),
                    ),
                    // Room for marks below the last Arabic line.
                    const SizedBox(height: 6),
                    if (hit.field != SearchField.arabic)
                      _Snippet(snippet: hit.snippet, language: hit.field == SearchField.tamil ? 'ta' : 'en'),
                  ],
                ),
              ),
            ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
            child: Text(l10n.translationNotice,
                style: theme.textTheme.bodySmall?.copyWith(fontStyle: FontStyle.italic)),
          ),
        ],
      ],
    );
  }
}

class _SectionLabel extends StatelessWidget {
  const _SectionLabel(this.text);
  final String text;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 4),
        child: Text(text.toUpperCase(), style: Theme.of(context).textTheme.labelSmall),
      );
}

/// Snippet with matched terms emphasised.
class _Snippet extends StatelessWidget {
  const _Snippet({required this.snippet, required this.language});

  final String snippet;
  final String language;

  @override
  Widget build(BuildContext context) {
    final reading = context.reading;
    final base = AppTypography.translation(color: reading.translationInk, languageCode: language, fontSize: 15);
    final spans = <TextSpan>[];
    final parts = snippet.replaceAll(RegExp(r'\[\d+\]'), '').split(VerseSearchHit.highlightStart);
    spans.add(TextSpan(text: parts.first));
    for (final part in parts.skip(1)) {
      final end = part.indexOf(VerseSearchHit.highlightEnd);
      final hit = end < 0 ? part : part.substring(0, end);
      spans.add(TextSpan(
        text: hit,
        style: TextStyle(
          fontWeight: FontWeight.w700,
          color: reading.arabicInk,
          backgroundColor: reading.verseHighlight,
        ),
      ));
      if (end >= 0) spans.add(TextSpan(text: part.substring(end + 1)));
    }
    return Text.rich(TextSpan(children: spans), style: base, locale: Locale(language));
  }
}

/// Topics whose name or description has a word starting with [query]
/// (Quran search "by topic"). Topics link to their Quran readings.
List<BayanTopic> matchingTopics(List<BayanTopic> topics, String query) {
  final q = query.trim().toLowerCase();
  if (q.length < 3) return const [];
  final arabic = ArabicNormalizer.containsArabic(q) ? ArabicNormalizer.normalize(q) : null;
  bool words(String s) => s.toLowerCase().split(RegExp(r'[\s\p{P}]+', unicode: true)).any((w) => w.startsWith(q));
  return [
    for (final t in topics)
      if (arabic != null
          ? ArabicNormalizer.normalize(t.nameAr).contains(arabic)
          : words(t.title.en) || words(t.title.ta) || words(t.description.en) || words(t.description.ta))
        t,
  ];
}
