import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/routing/app_router.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../shared/widgets/verse_number_badge.dart';
import '../../domain/entities/quran_entities.dart';
import '../controllers/quran_providers.dart';
import '../widgets/continue_reading_card.dart';

/// Quran index: Surah, Juz (with hizb quarters), Page and Manzil.
class QuranIndexScreen extends ConsumerWidget {
  const QuranIndexScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    return DefaultTabController(
      length: 4,
      child: Scaffold(
        appBar: AppBar(
          title: Text(l10n.moduleQuran),
          actions: [
            IconButton(
              tooltip: l10n.search,
              onPressed: () => context.push(Routes.search),
              icon: const Icon(Icons.search_rounded),
            ),
            IconButton(
              tooltip: l10n.bookmarksTitle,
              onPressed: () => context.push(Routes.bookmarks),
              icon: const Icon(Icons.bookmarks_outlined),
            ),
          ],
          bottom: TabBar(
            isScrollable: true,
            tabAlignment: TabAlignment.start,
            tabs: [
              Tab(text: l10n.tabSurah),
              Tab(text: l10n.tabJuz),
              Tab(text: l10n.tabPage),
              Tab(text: l10n.tabManzil),
            ],
          ),
        ),
        body: const TabBarView(
          children: [_SurahList(), _JuzList(), _PageList(), _ManzilList()],
        ),
      ),
    );
  }
}

void _open(BuildContext context, VerseRef ref) =>
    context.push(Routes.reader(ref.surah, ayah: ref.ayah > 1 ? ref.ayah : null));

class _SurahList extends ConsumerWidget {
  const _SurahList();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final surahs = ref.watch(surahsProvider);
    final lastRead = ref.watch(lastReadProvider);

    return ListView.builder(
      key: const PageStorageKey('surahs'),
      itemCount: surahs.length + 1,
      itemBuilder: (context, i) {
        if (i == 0) {
          return lastRead == null
              ? const SizedBox(height: 8)
              : Padding(
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                  child: ContinueReadingCard(position: lastRead, compact: true),
                );
        }
        final s = surahs[i - 1];
        return ListTile(
          leading: VerseNumberBadge(number: s.number),
          title: Text(s.nameTransliterated, style: theme.textTheme.titleSmall),
          subtitle: Text(
            '${s.nameEnglish} · ${s.revelationType == RevelationType.meccan ? l10n.meccan : l10n.medinan} · ${l10n.versesCount(s.verseCount)}',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          trailing: Text(
            s.nameArabic,
            textDirection: TextDirection.rtl,
            style: TextStyle(fontFamily: AppFonts.uiArabic, fontSize: 20, color: context.reading.accent),
          ),
          onTap: () => context.push(Routes.reader(s.number)),
        );
      },
    );
  }
}

class _JuzList extends ConsumerWidget {
  const _JuzList();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final juzs = ref.watch(divisionsProvider(DivisionKind.juz));
    final quarters = ref.watch(divisionsProvider(DivisionKind.quarter));
    final repo = ref.watch(quranRepositoryProvider);
    String where(VerseRef r) => '${repo.surah(r.surah).nameTransliterated} ${r.surah}:${r.ayah}';

    return ListView.builder(
      key: const PageStorageKey('juz'),
      itemCount: juzs.length,
      itemBuilder: (context, i) {
        final juz = juzs[i];
        return ExpansionTile(
          leading: VerseNumberBadge(number: juz.number),
          title: Text(l10n.juzNumber(juz.number)),
          subtitle: Text(where(juz.start)),
          childrenPadding: const EdgeInsets.only(left: 16),
          children: [
            for (var q = 0; q < 8; q++)
              ListTile(
                dense: true,
                title: Text(l10n.hizbQuarter(i * 2 + q ~/ 4 + 1, q % 4 + 1)),
                subtitle: Text(where(quarters[i * 8 + q].start)),
                trailing: const Icon(Icons.chevron_right_rounded),
                onTap: () => _open(context, quarters[i * 8 + q].start),
              ),
          ],
        );
      },
    );
  }
}

class _PageList extends ConsumerStatefulWidget {
  const _PageList();

  @override
  ConsumerState<_PageList> createState() => _PageListState();
}

class _PageListState extends ConsumerState<_PageList> {
  final _field = TextEditingController();

  @override
  void dispose() {
    _field.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final pages = ref.watch(divisionsProvider(DivisionKind.page));
    final repo = ref.watch(quranRepositoryProvider);

    void go() {
      final n = int.tryParse(_field.text.trim());
      if (n != null && n >= 1 && n <= pages.length) _open(context, pages[n - 1].start);
    }

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
          child: TextField(
            controller: _field,
            keyboardType: TextInputType.number,
            textInputAction: TextInputAction.go,
            onSubmitted: (_) => go(),
            decoration: InputDecoration(
              labelText: l10n.goToPage(pages.length),
              prefixIcon: const Icon(Icons.menu_book_outlined),
              suffixIcon: IconButton(onPressed: go, icon: const Icon(Icons.arrow_forward_rounded)),
              border: const OutlineInputBorder(borderRadius: BorderRadius.all(Radius.circular(14))),
            ),
          ),
        ),
        Expanded(
          child: ListView.builder(
            key: const PageStorageKey('pages'),
            itemCount: pages.length,
            itemExtent: 64,
            itemBuilder: (context, i) {
              final p = pages[i];
              return ListTile(
                leading: SizedBox(
                  width: 44,
                  child: Text('${p.number}', textAlign: TextAlign.center, style: Theme.of(context).textTheme.titleSmall),
                ),
                title: Text(repo.surah(p.start.surah).nameTransliterated),
                subtitle: Text('${p.start.surah}:${p.start.ayah}'),
                onTap: () => _open(context, p.start),
              );
            },
          ),
        ),
      ],
    );
  }
}

class _ManzilList extends ConsumerWidget {
  const _ManzilList();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final manzils = ref.watch(divisionsProvider(DivisionKind.manzil));
    final repo = ref.watch(quranRepositoryProvider);
    return ListView(
      children: [
        for (final m in manzils)
          ListTile(
            leading: VerseNumberBadge(number: m.number),
            title: Text(l10n.manzilNumber(m.number)),
            subtitle: Text('${repo.surah(m.start.surah).nameTransliterated} ${m.start.surah}:${m.start.ayah}'),
            trailing: const Icon(Icons.chevron_right_rounded),
            onTap: () => _open(context, m.start),
          ),
      ],
    );
  }
}
