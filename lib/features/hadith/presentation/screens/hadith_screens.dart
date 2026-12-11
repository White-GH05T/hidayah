import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:super_sliver_list/super_sliver_list.dart';

import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/routing/app_router.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../shared/widgets/loading_view.dart';
import '../../data/hadith_repository.dart';
import '../../domain/hadith.dart';
import '../hadith_providers.dart';
import '../widgets/hadith_card.dart';

class _HadithBody extends ConsumerWidget {
  const _HadithBody({required this.builder});

  final Widget Function(HadithRepository repo) builder;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    return HadithReady(
      builder: builder,
      loading: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(height: 120, child: LoadingView()),
            Text(l10n.hadithPreparing, textAlign: TextAlign.center),
          ],
        ),
      ),
      error: (_) => ErrorView(onRetry: () => ref.invalidate(hadithDatabaseProvider)),
    );
  }
}

/// Collections, daily hadith, search and saved hadith.
class HadithHomeScreen extends ConsumerWidget {
  const HadithHomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final lang = Localizations.localeOf(context).languageCode;
    final saved = ref.watch(hadithMarksProvider).length;

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.moduleHadith),
        actions: [
          IconButton(
            tooltip: l10n.search,
            onPressed: () => context.push(Routes.hadithSearch()),
            icon: const Icon(Icons.search_rounded),
          ),
        ],
      ),
      body: _HadithBody(
        builder: (repo) => ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
          children: [
            Card(
              child: ListTile(
                leading: const Icon(Icons.search_rounded),
                title: Text(l10n.hadithSearchHint),
                onTap: () => context.push(Routes.hadithSearch()),
              ),
            ),
            const SizedBox(height: 8),
            for (final c in repo.collections())
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Card(
                  child: InkWell(
                    borderRadius: BorderRadius.circular(16),
                    onTap: () => context.push(Routes.hadithCollection(c.id)),
                    child: Padding(
                      padding: const EdgeInsets.all(18),
                      child: Row(
                        children: [
                          Expanded(
                            flex: 3,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(c.name(lang), style: theme.textTheme.titleLarge),
                                const SizedBox(height: 4),
                                Text(l10n.hadithCollectionStats(c.hadithCount, c.bookCount), style: theme.textTheme.bodySmall),
                                Text(l10n.hadithTranslatorLine(c.translatorEn), style: theme.textTheme.bodySmall),
                              ],
                            ),
                          ),
                          const SizedBox(width: 12),
                          Flexible(
                            flex: 2,
                            child: Text(
                              c.nameAr,
                              textDirection: TextDirection.rtl,
                              textAlign: TextAlign.end,
                              style: TextStyle(fontFamily: AppFonts.uiArabic, fontSize: 24, color: context.reading.accent),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            Card(
              child: ListTile(
                leading: const Icon(Icons.bookmarks_outlined),
                title: Text(l10n.hadithSaved),
                subtitle: Text(l10n.hadithSavedCount(saved)),
                trailing: const Icon(Icons.chevron_right_rounded),
                onTap: () => context.push(Routes.hadithSaved),
              ),
            ),
            const SizedBox(height: 16),
            Text(l10n.hadithSourceSummary(repo.sources().source), style: theme.textTheme.bodySmall),
          ],
        ),
      ),
    );
  }
}

class HadithBooksScreen extends ConsumerWidget {
  const HadithBooksScreen({super.key, required this.collection});

  final String collection;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final lang = Localizations.localeOf(context).languageCode;
    return _HadithBody(builder: (repo) {
      final c = repo.collection(collection);
      if (c == null) return Scaffold(appBar: AppBar(), body: Center(child: Text(l10n.itemMissing)));
      final books = repo.books(collection);
      return Scaffold(
        appBar: AppBar(
          title: Text(c.name(lang)),
          actions: [
            IconButton(
              tooltip: l10n.search,
              onPressed: () => context.push(Routes.hadithSearch(collection: collection)),
              icon: const Icon(Icons.search_rounded),
            ),
          ],
        ),
        body: ListView.separated(
          padding: const EdgeInsets.symmetric(vertical: 8),
          itemCount: books.length,
          separatorBuilder: (_, _) => const Divider(height: 1, indent: 72),
          itemBuilder: (context, i) {
            final b = books[i];
            return ListTile(
              leading: CircleAvatar(
                backgroundColor: context.reading.surfaceAlt,
                child: Text('${b.number}', style: TextStyle(color: context.reading.accent, fontWeight: FontWeight.w600)),
              ),
              title: Text(bookTitle(l10n, b)),
              subtitle: Text(l10n.hadithCount(b.hadithCount)),
              onTap: () => context.push(Routes.hadithBook(collection, b.number)),
            );
          },
        ),
      );
    });
  }
}

/// All hadith of one book, optionally opened at one of them.
class HadithBookScreen extends ConsumerStatefulWidget {
  const HadithBookScreen({super.key, required this.collection, required this.book, this.focusKey});

  final String collection;
  final int book;

  /// [Hadith.key] to scroll to and highlight.
  final String? focusKey;

  @override
  ConsumerState<HadithBookScreen> createState() => _HadithBookScreenState();
}

class _HadithBookScreenState extends ConsumerState<HadithBookScreen> {
  final _scroll = ScrollController();
  final _list = ListController();
  bool _jumped = false;

  @override
  void dispose() {
    _scroll.dispose();
    _list.dispose();
    super.dispose();
  }

  void _jumpOnce(int index) {
    if (_jumped) return;
    _jumped = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !_list.isAttached) return;
      _list.jumpToItem(index: index, scrollController: _scroll, alignment: 0);
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && _list.isAttached) _list.jumpToItem(index: index, scrollController: _scroll, alignment: 0);
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return _HadithBody(builder: (repo) {
      final book = repo.book(widget.collection, widget.book);
      if (book == null) return Scaffold(appBar: AppBar(), body: Center(child: Text(l10n.itemMissing)));
      final hadiths = repo.hadithsInBook(widget.collection, widget.book);
      final focus = widget.focusKey == null ? -1 : hadiths.indexWhere((h) => h.key == widget.focusKey);
      if (focus > 0) _jumpOnce(focus);
      return Scaffold(
        appBar: AppBar(
          title: Text(bookTitle(l10n, book), maxLines: 2),
          actions: [
            IconButton(
              tooltip: l10n.hadithDisplayOptions,
              onPressed: () => showHadithDisplaySheet(context),
              icon: const Icon(Icons.text_fields_rounded),
            ),
          ],
        ),
        body: SuperListView.builder(
          controller: _scroll,
          listController: _list,
          padding: const EdgeInsets.fromLTRB(12, 8, 12, 32),
          itemCount: hadiths.length,
          itemBuilder: (context, i) => Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: HadithCard(hadith: hadiths[i], repository: repo, highlighted: i == focus),
          ),
        ),
      );
    });
  }
}

Future<void> showHadithDisplaySheet(BuildContext context) => showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (context) => Consumer(builder: (context, ref, _) {
        final l10n = AppLocalizations.of(context);
        final lang = Localizations.localeOf(context).languageCode;
        final d = ref.watch(hadithDisplayProvider);
        final ctrl = ref.read(hadithDisplayProvider.notifier);
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(8, 0, 8, 16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                SwitchListTile(
                  title: Text(l10n.languageEnglish),
                  value: d.showEnglish(lang),
                  onChanged: (v) => ctrl.update((x) => x.copyWith(english: v)),
                ),
                SwitchListTile(
                  title: Text(l10n.languageTamil),
                  value: d.showTamil(lang),
                  onChanged: (v) => ctrl.update((x) => x.copyWith(tamil: v)),
                ),
                ListTile(title: Text(l10n.arabicTextSize)),
                Slider(
                  min: 16,
                  max: 34,
                  divisions: 9,
                  value: d.arabicSize.clamp(16, 34),
                  label: d.arabicSize.round().toString(),
                  onChanged: (v) => ctrl.update((x) => x.copyWith(arabicSize: v)),
                ),
              ],
            ),
          ),
        );
      }),
    );

class HadithSearchScreen extends ConsumerStatefulWidget {
  const HadithSearchScreen({super.key, this.initialQuery, this.collection});

  final String? initialQuery;
  final String? collection;

  @override
  ConsumerState<HadithSearchScreen> createState() => _HadithSearchScreenState();
}

class _HadithSearchScreenState extends ConsumerState<HadithSearchScreen> {
  late final _controller = TextEditingController(text: widget.initialQuery ?? '');
  late String _query = widget.initialQuery ?? '';
  late String? _collection = widget.collection;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final lang = Localizations.localeOf(context).languageCode;
    return Scaffold(
      appBar: AppBar(
        title: TextField(
          controller: _controller,
          autofocus: widget.initialQuery == null,
          textInputAction: TextInputAction.search,
          onChanged: (q) => setState(() => _query = q),
          decoration: InputDecoration(hintText: l10n.hadithSearchHint, border: InputBorder.none),
        ),
        actions: [
          if (_query.isNotEmpty)
            IconButton(
              tooltip: l10n.clear,
              onPressed: () => setState(() {
                _controller.clear();
                _query = '';
              }),
              icon: const Icon(Icons.close_rounded),
            ),
        ],
      ),
      body: _HadithBody(builder: (repo) {
        final results = repo.search(_query, collection: _collection);
        final collections = repo.collections();
        return ListView(
          padding: const EdgeInsets.fromLTRB(12, 4, 12, 32),
          children: [
            Wrap(
              spacing: 8,
              children: [
                ChoiceChip(
                  label: Text(l10n.filterAll),
                  selected: _collection == null,
                  onSelected: (_) => setState(() => _collection = null),
                ),
                for (final c in collections)
                  ChoiceChip(
                    label: Text(c.name(lang)),
                    selected: _collection == c.id,
                    onSelected: (_) => setState(() => _collection = c.id),
                  ),
              ],
            ),
            if (_query.trim().isEmpty)
              Padding(padding: const EdgeInsets.all(24), child: Text(l10n.hadithSearchTips, textAlign: TextAlign.center))
            else if (results.isEmpty)
              Padding(padding: const EdgeInsets.all(24), child: Text(l10n.noMatches, textAlign: TextAlign.center)),
            for (final h in results.numberMatches) _HitTile(repo: repo, hadith: h, snippet: _lead(h.text(lang).isEmpty ? h.textEn : h.text(lang))),
            if (results.hits.isNotEmpty)
              Padding(
                padding: const EdgeInsets.fromLTRB(4, 12, 4, 6),
                child: Text(
                  (results.hasMore ? l10n.topMatches(results.hits.length) : l10n.matchCount(results.hits.length)).toUpperCase(),
                  style: theme.textTheme.labelSmall,
                ),
              ),
            for (final hit in results.hits) _HitTile(repo: repo, hadith: hit.hadith, snippet: hit.snippet, field: hit.field),
          ],
        );
      }),
    );
  }

  static String _lead(String s) => s.length <= 200 ? s : '${s.substring(0, 200)}…';
}

class _HitTile extends StatelessWidget {
  const _HitTile({required this.repo, required this.hadith, required this.snippet, this.field = 'en'});

  final HadithRepository repo;
  final Hadith hadith;
  final String snippet;
  final String field;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final lang = Localizations.localeOf(context).languageCode;
    final accent = context.reading.accent;
    final spans = <TextSpan>[];
    final parts = snippet.split(HadithSearchHit.highlightStart);
    spans.add(TextSpan(text: parts.first));
    for (final p in parts.skip(1)) {
      final [hit, ...rest] = p.split(HadithSearchHit.highlightEnd);
      spans.add(TextSpan(text: hit, style: TextStyle(color: accent, fontWeight: FontWeight.w700)));
      spans.add(TextSpan(text: rest.join()));
    }
    final isArabic = field == 'ar';
    return Card(
      child: ListTile(
        contentPadding: const EdgeInsets.fromLTRB(16, 8, 12, 8),
        title: Text(hadithReference(l10n, repo.collection(hadith.collection), hadith, lang), style: theme.textTheme.titleSmall),
        subtitle: Padding(
          padding: const EdgeInsets.only(top: 4),
          child: Text.rich(
            TextSpan(children: spans),
            maxLines: 4,
            overflow: TextOverflow.ellipsis,
            textDirection: isArabic ? TextDirection.rtl : null,
            style: isArabic
                ? TextStyle(fontFamily: AppFonts.uiArabic, fontSize: 17, height: 1.7, color: context.reading.arabicInk)
                : AppTypography.translation(color: context.reading.translationInk, languageCode: field, fontSize: 14),
          ),
        ),
        onTap: () => context.push(Routes.hadithBook(hadith.collection, hadith.book, focus: hadith.key)),
      ),
    );
  }
}

class SavedHadithScreen extends ConsumerWidget {
  const SavedHadithScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final marks = ref.watch(hadithMarksProvider);
    return Scaffold(
      appBar: AppBar(title: Text(l10n.hadithSaved)),
      body: _HadithBody(builder: (repo) {
        final items = [
          for (final m in marks)
            if (repo.byKey(m.key) case final h?) (m, h),
        ];
        if (items.isEmpty) {
          return Center(child: Padding(padding: const EdgeInsets.all(32), child: Text(l10n.hadithSavedEmpty, textAlign: TextAlign.center)));
        }
        return ListView(
          padding: const EdgeInsets.fromLTRB(12, 8, 12, 32),
          children: [
            for (final (_, h) in items)
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: GestureDetector(
                  onTap: () => context.push(Routes.hadithBook(h.collection, h.book, focus: h.key)),
                  child: HadithCard(hadith: h, repository: repo),
                ),
              ),
          ],
        );
      }),
    );
  }
}
