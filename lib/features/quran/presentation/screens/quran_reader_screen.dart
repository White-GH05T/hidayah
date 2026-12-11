import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:super_sliver_list/super_sliver_list.dart';

import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/routing/app_router.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../bookmarks/domain/entities/bookmark.dart';
import '../../../bookmarks/presentation/controllers/bookmarks_providers.dart';
import '../../../finger_reading/domain/finger_reading_preferences.dart';
import '../../../finger_reading/presentation/widgets/finger_reading_controls.dart';
import '../../../finger_reading/presentation/widgets/finger_reading_surface.dart';
import '../../../finger_reading/presentation/widgets/highlightable_arabic_text.dart';
import '../../../recitation/presentation/controllers/recitation_providers.dart';
import '../../../recitation/presentation/widgets/recitation_player_bar.dart';
import '../../domain/entities/quran_entities.dart';
import '../../domain/entities/tajweed.dart';
import '../../../learning/presentation/pronunciation_guide.dart';
import '../../data/reading_stats_repository.dart';
import '../controllers/quran_providers.dart';
import '../controllers/reading_preferences.dart';
import '../widgets/mushaf_page.dart';
import '../widgets/reading_settings_sheet.dart';
import '../widgets/tajweed_legend_sheet.dart';
import '../widgets/verse_actions_sheet.dart';
import '../widgets/verse_view.dart';

/// Reader for one surah.
///
/// Layouts (see [ReadingLayout]):
///  * verse-by-verse / minimal – items: 0 header, 1..n verses, n+1 footer;
///  * mushaf – items: 0 header, 1..p Madani pages, p+1 footer.
///
/// The reading position (first visible verse) is saved after the reader
/// settles and is kept when display settings change. Recitation highlights
/// and follows the recited verse. Finger Reading Mode turns the list into a
/// touch surface: the verse and word under one finger are highlighted (and
/// optionally recited / translated); two fingers scroll.
class QuranReaderScreen extends ConsumerStatefulWidget {
  const QuranReaderScreen({super.key, required this.surah, this.initialAyah, this.highlight = false});

  final int surah;
  final int? initialAyah;

  /// Briefly highlight [initialAyah] (e.g. after a search or bookmark jump).
  final bool highlight;

  @override
  ConsumerState<QuranReaderScreen> createState() => _QuranReaderScreenState();
}

class _QuranReaderScreenState extends ConsumerState<QuranReaderScreen> {
  final _scroll = ScrollController();
  final _list = ListController();
  final _currentAyah = ValueNotifier<int>(1);
  final _registry = ArabicHitRegistry();
  final _verseKeys = <int, GlobalKey>{};
  Timer? _saveTimer;
  Timer? _flashTimer;
  int? _flashAyah;
  int? _pendingAyah;

  bool _fingerMode = false;
  bool _fingerDown = false;
  FingerPosition? _finger;

  /// Last verse the finger action (recite / start recitation) ran for, so the
  /// verse pre-selected on entering the mode still reacts to the first touch.
  int? _actedAyah;
  bool _showPlayer = false;

  late final LastReadController _lastRead = ref.read(lastReadProvider.notifier);
  late final QuranAudioController _audio = ref.read(quranAudioProvider.notifier);
  late final int _verseCount = ref.read(quranRepositoryProvider).surah(widget.surah).verseCount;
  late final ReadingStatsRepository _stats = ref.read(readingStatsRepositoryProvider);
  late final ReadingStatsRevision _statsRevision = ref.read(readingStatsRevisionProvider.notifier);

  // Reading statistics: active time and verses that stayed on screen.
  static const _tickInterval = Duration(seconds: 5);
  static const _idleAfter = Duration(minutes: 3);
  Timer? _statsTimer;
  DateTime _lastActivity = DateTime.now();
  Set<int> _previouslyVisible = const {};

  /// Mushaf layout: page items in order, each with its verses.
  List<(int, List<Verse>)> _pages = const [];

  @override
  void initState() {
    super.initState();
    _lastRead;
    _audio;
    _stats;
    _statsRevision;
    _statsTimer = Timer.periodic(_tickInterval, (_) => _statsTick());
    _currentAyah.value = widget.initialAyah ?? 1;
    _flashAyah = widget.highlight ? widget.initialAyah : null;
    _list.addListener(_onVisibleRangeChanged);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final ayah = widget.initialAyah;
      if (ayah != null && ayah > 1) _jumpTo(ayah);
      _scheduleSave();
      if (_flashAyah != null) {
        _flashTimer = Timer(const Duration(milliseconds: 2400), () {
          if (mounted) setState(() => _flashAyah = null);
        });
      }
    });
  }

  @override
  void dispose() {
    _saveTimer?.cancel();
    _flashTimer?.cancel();
    _statsTimer?.cancel();
    _saveNow();
    // Recitation belongs to this reader; stop it when the reader closes.
    final audio = _audio;
    final surah = widget.surah;
    Future.microtask(() => audio.stopIfSurah(surah));
    _list.removeListener(_onVisibleRangeChanged);
    _list.dispose();
    _scroll.dispose();
    _currentAyah.dispose();
    super.dispose();
  }

  ReadingLayout get _layout => ref.read(readingPreferencesProvider).layout;

  int _itemForAyah(int ayah) {
    if (_layout != ReadingLayout.mushaf) return ayah.clamp(1, _verseCount);
    for (final (i, (_, verses)) in _pages.indexed) {
      if (verses.any((v) => v.ayah == ayah)) return i + 1;
    }
    return 1;
  }

  int _ayahForItem(int item) {
    if (_layout != ReadingLayout.mushaf) return item.clamp(1, _verseCount);
    if (_pages.isEmpty) return 1;
    return _pages[(item - 1).clamp(0, _pages.length - 1)].$2.first.ayah;
  }

  /// Called by the list during layout, so the update is applied after the
  /// frame (changing listeners mid-layout would schedule a build mid-frame).
  /// Visible verses (whole pages in the mushaf layout).
  Set<int> _visibleAyahs() {
    final range = _list.unobstructedVisibleRange ?? _list.visibleRange;
    if (range == null) return const {};
    if (_layout == ReadingLayout.mushaf) {
      return {
        for (var i = range.$1; i <= range.$2; i++)
          if (i >= 1 && i <= _pages.length) for (final v in _pages[i - 1].$2) v.ayah,
      };
    }
    return {for (var i = range.$1; i <= range.$2; i++) if (i >= 1 && i <= _verseCount) i};
  }

  /// Every few seconds while the reader is in the foreground and in use
  /// (scrolling, finger reading or recitation within the last few minutes):
  /// adds the time, and counts verses visible at this tick and the last one.
  void _statsTick() {
    if (!mounted) return;
    final lifecycle = WidgetsBinding.instance.lifecycleState;
    final foreground = lifecycle == null || lifecycle == AppLifecycleState.resumed;
    final playing = ref.read(quranAudioProvider).isPlaying;
    final active = playing || DateTime.now().difference(_lastActivity) < _idleAfter;
    if (!foreground || !active || !(ModalRoute.of(context)?.isCurrent ?? true)) {
      _previouslyVisible = const {};
      return;
    }
    final visible = _visibleAyahs();
    _stats.addTime(_tickInterval.inSeconds);
    final read = visible.intersection(_previouslyVisible);
    if (read.isNotEmpty) _stats.markRead(widget.surah, read);
    _previouslyVisible = visible;
    _statsRevision.bump();
  }

  void _onVisibleRangeChanged() {
    _lastActivity = DateTime.now();
    final range = _list.unobstructedVisibleRange ?? _list.visibleRange;
    if (range == null) return;
    final ayah = _ayahForItem(range.$1);
    if (ayah == _currentAyah.value && _pendingAyah == null) return;
    final scheduled = _pendingAyah != null;
    _pendingAyah = ayah;
    if (scheduled) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final next = _pendingAyah;
      _pendingAyah = null;
      if (!mounted || next == null || next == _currentAyah.value) return;
      _currentAyah.value = next;
      _scheduleSave();
    });
  }

  void _scheduleSave() {
    _saveTimer?.cancel();
    _saveTimer = Timer(const Duration(seconds: 2), _saveNow);
  }

  void _saveNow() {
    _saveTimer?.cancel();
    _saveTimer = null;
    final position = VerseRef(widget.surah, _currentAyah.value);
    final lastRead = _lastRead;
    // May run from dispose(): defer so providers aren't modified mid-build.
    Future.microtask(() => lastRead.record(position));
  }

  void _jumpTo(int ayah, {bool animate = false}) {
    if (!_list.isAttached) return;
    final index = _itemForAyah(ayah);
    if (animate && !MediaQuery.disableAnimationsOf(context)) {
      _list.animateToItem(
        index: index,
        scrollController: _scroll,
        alignment: 0,
        duration: (d) => Duration(milliseconds: (300 + d / 20).clamp(300, 800).round()),
        curve: (_) => Curves.easeInOutCubic,
      );
    } else {
      _list.jumpToItem(index: index, scrollController: _scroll, alignment: 0);
      // Items above the target were laid out with estimated heights; once the
      // frame has measured them, settle exactly on the verse.
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && _list.isAttached) _list.jumpToItem(index: index, scrollController: _scroll, alignment: 0);
      });
    }
  }

  /// Scrolls only if [ayah] is not already fully on screen.
  void _ensureVisible(int ayah) {
    if (!_list.isAttached) return;
    final index = _itemForAyah(ayah);
    final range = _list.unobstructedVisibleRange;
    if (range != null && index > range.$1 && index < range.$2) return;
    if (range != null && _layout == ReadingLayout.mushaf && index >= range.$1 && index <= range.$2) return;
    _jumpTo(ayah, animate: true);
  }

  void _openSurah(int number) => context.pushReplacement(Routes.reader(number));

  void _flash(int ayah) {
    setState(() => _flashAyah = ayah);
    _flashTimer?.cancel();
    _flashTimer = Timer(const Duration(milliseconds: 2000), () {
      if (mounted) setState(() => _flashAyah = null);
    });
  }

  Future<void> _showGoTo(Surah surah, List<Division> rukus) async {
    final ayah = await showModalBottomSheet<int>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) => _GoToVerseSheet(surah: surah, rukus: rukus),
    );
    if (ayah != null) {
      _jumpTo(ayah, animate: true);
      _flash(ayah);
    }
  }

  // ----------------------------------------------------------- recitation

  void _startRecitation() {
    setState(() => _showPlayer = true);
    _audio.playFrom(widget.surah, _currentAyah.value, verseCount: _verseCount);
  }

  void _onAudioAyah(int? ayah) {
    if (ayah == null) return;
    final audio = ref.read(quranAudioProvider);
    if (audio.surah != widget.surah) return;
    if (_fingerMode) {
      // While reciting onwards, the highlight follows the recitation unless
      // the reader's finger is on the text.
      final action = ref.read(fingerReadingPreferencesProvider).action;
      if (action == FingerReadingAction.reciteAndAdvance && !_fingerDown && _finger?.ayah != ayah) {
        setState(() => _finger = FingerPosition(ayah));
        _actedAyah = ayah;
        _ensureVisible(ayah);
      }
    } else if (ref.read(recitationPreferencesProvider).followAudio) {
      _ensureVisible(ayah);
    }
  }

  // -------------------------------------------------------- finger reading

  void _toggleFingerMode() {
    setState(() {
      _fingerMode = !_fingerMode;
      _finger = _fingerMode ? FingerPosition(_currentAyah.value) : null;
      _actedAyah = null;
    });
    if (!_fingerMode) _audio.stop();
  }

  ArabicHit? _hitTest(Offset global) {
    final hit = _registry.hitTest(global);
    if (hit != null) return hit;
    // Over a verse but not over its Arabic (e.g. its margin): verse only.
    for (final MapEntry(key: ayah, value: key) in _verseKeys.entries) {
      final box = key.currentContext?.findRenderObject() as RenderBox?;
      if (box == null || !box.attached || !box.hasSize) continue;
      final local = box.globalToLocal(global);
      if (local.dy >= 0 && local.dy <= box.size.height) return ArabicHit(ayah, null);
    }
    return null;
  }

  void _onFinger(Offset global) {
    _lastActivity = DateTime.now();
    _fingerDown = true;
    final hit = _hitTest(global);
    if (hit == null) return;
    final prefs = ref.read(fingerReadingPreferencesProvider);
    final next = FingerPosition(hit.ayah, prefs.highlightWord ? hit.word : null);
    if (next == _finger && next.ayah == _actedAyah) return;
    if (next != _finger) setState(() => _finger = next);
    if (next.ayah != _actedAyah) _onFingerVerse(next.ayah, prefs);
  }

  void _onFingerVerse(int ayah, FingerReadingPreferences prefs) {
    _actedAyah = ayah;
    if (prefs.haptics) HapticFeedback.selectionClick();
    _currentAyah.value = ayah;
    _scheduleSave();
    switch (prefs.action) {
      case FingerReadingAction.highlightAndRecite:
        _audio.playVerse(widget.surah, ayah, verseCount: _verseCount);
      case FingerReadingAction.reciteAndAdvance:
        _audio.playFrom(widget.surah, ayah, verseCount: _verseCount);
      case FingerReadingAction.highlightOnly || FingerReadingAction.highlightAndTranslation:
        break;
    }
  }

  void _fingerStep(int delta) {
    final current = _finger?.ayah ?? _currentAyah.value;
    final target = (current + delta).clamp(1, _verseCount);
    final prefs = ref.read(fingerReadingPreferencesProvider);
    setState(() => _finger = FingerPosition(target));
    _onFingerVerse(target, prefs);
    _ensureVisible(target);
  }

  void _onMushafTap(Offset global, Surah surah, List<Verse> verses, List<Bookmark> bookmarks) {
    final hit = _registry.hitTest(global, slop: 4);
    if (hit == null) return;
    if (_fingerMode) {
      _onFinger(global);
      _fingerDown = false;
      return;
    }
    final verse = verses.firstWhere((v) => v.ayah == hit.ayah);
    showVerseActions(context, verse: verse, surah: surah, bookmarks: [
      for (final b in bookmarks)
        if (b.contains(verse.ref)) b,
    ]);
  }

  // ----------------------------------------------------------------- build

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final reading = context.reading;
    final repo = ref.watch(quranRepositoryProvider);
    final surah = repo.surah(widget.surah);
    final verses = ref.watch(surahVersesProvider(widget.surah));
    final prefs = ref.watch(readingPreferencesProvider);
    final fingerPrefs = ref.watch(fingerReadingPreferencesProvider);
    final bookmarks = ref.watch(surahBookmarksProvider(widget.surah));
    final audio = ref.watch(quranAudioProvider);
    final tajweed = prefs.tajweedActive ? ref.watch(surahTajweedProvider(widget.surah)) : const <int, List<TajweedSpan>>{};
    final transliteration = ref.watch(transliterationProvider).value;
    final recitingHere = audio.isActive && audio.surah == widget.surah;
    final mushaf = prefs.layout == ReadingLayout.mushaf;

    if (mushaf) {
      final pages = <(int, List<Verse>)>[];
      for (final v in verses) {
        if (pages.isEmpty || pages.last.$1 != v.page) {
          pages.add((v.page, [v]));
        } else {
          pages.last.$2.add(v);
        }
      }
      _pages = pages;
    }

    // Keep the reading position when display settings change.
    ref.listen(readingPreferencesProvider, (prev, next) {
      if (prev == next) return;
      final ayah = _currentAyah.value;
      WidgetsBinding.instance.addPostFrameCallback((_) => _jumpTo(ayah));
    });
    ref.listen(quranAudioProvider.select((a) => a.ayah), (_, ayah) => _onAudioAyah(ayah));

    Set<VerseRef> starts(DivisionKind kind) => {for (final d in ref.watch(divisionsProvider(kind))) d.start};
    final juzStarts = starts(DivisionKind.juz);
    final quarterStarts = starts(DivisionKind.quarter);
    final pageStarts = starts(DivisionKind.page);
    final surahRukus = [
      for (final d in ref.watch(divisionsProvider(DivisionKind.ruku)))
        if (d.start.surah == widget.surah) d,
    ];
    final rukuStarts = {for (final (i, d) in surahRukus.indexed) d.start: i + 1};

    List<String> markersFor(Verse v) => [
          if (juzStarts.contains(v.ref)) l10n.juzNumber(v.juz),
          if (quarterStarts.contains(v.ref) && !juzStarts.contains(v.ref)) l10n.hizbQuarter(v.hizb, v.quarterInHizb),
          if (rukuStarts[v.ref] case final n?) l10n.rukuNumber(n),
          if (pageStarts.contains(v.ref) && v.ayah > 1) l10n.pageNumber(v.page),
        ];

    final collectionColors =
        bookmarks.isEmpty ? const <int, int>{} : {for (final c in ref.watch(collectionsProvider)) c.id: c.color};
    Color? bookmarkColorFor(Verse v) {
      for (final b in bookmarks) {
        if (b.contains(v.ref)) return Color(bookmarkColorValue(b, collectionColors));
      }
      return null;
    }

    final fingerVerseColor = fingerPrefs.color.withValues(alpha: theme.brightness == Brightness.dark ? 0.22 : 0.28);
    final fingerWordColor = fingerPrefs.color.withValues(alpha: theme.brightness == Brightness.dark ? 0.45 : 0.55);

    Color? verseHighlight(int ayah) {
      if (_fingerMode) return _finger?.ayah == ayah ? fingerVerseColor : null;
      if (recitingHere && audio.ayah == ayah) return reading.verseHighlight;
      if (_flashAyah == ayah) return reading.verseHighlight;
      return null;
    }

    final itemCount = (mushaf ? _pages.length : verses.length) + 2;

    Widget list = SuperListView.builder(
      controller: _scroll,
      listController: _list,
      physics: _fingerMode ? const NeverScrollableScrollPhysics() : null,
      itemCount: itemCount,
      itemBuilder: (context, index) {
        if (index == 0) return _SurahHeader(surah: surah, prefs: prefs, showBismillah: !mushaf);
        if (index == itemCount - 1) return _SurahFooter(surah: surah, onOpen: _openSurah);
        if (mushaf) {
          final (page, pageVerses) = _pages[index - 1];
          final bismillah = surah.hasBismillahHeader && pageVerses.first.ayah == 1
              ? repo.verse(const VerseRef(1, 1)).arabic(prefs.arabicStyle.script)
              : null;
          return MushafPage(
            page: page,
            verses: pageVerses,
            preferences: prefs,
            bismillah: bismillah,
            tajweed: tajweed,
            verseHighlights: {
              for (final v in pageVerses)
                v.ayah: ?verseHighlight(v.ayah),
            },
            word: _fingerMode && _finger?.word != null ? (_finger!.ayah, _finger!.word!) : null,
            wordColor: fingerWordColor,
            bookmarked: {for (final v in pageVerses) if (bookmarkColorFor(v) != null) v.ayah},
            onTapAt: (g) => _onMushafTap(g, surah, verses, bookmarks),
          );
        }
        final verse = verses[index - 1];
        final key = _verseKeys.putIfAbsent(verse.ayah, GlobalKey.new);
        return Column(
          key: key,
          children: [
            VerseView(
              verse: verse,
              preferences: prefs,
              markers: markersFor(verse),
              bookmarkColor: bookmarkColorFor(verse),
              highlightColor: verseHighlight(verse.ayah),
              wordHighlight: _fingerMode && _finger?.ayah == verse.ayah ? _finger?.word : null,
              wordHighlightColor: fingerWordColor,
              tajweed: tajweed[verse.ayah],
              showTranslations: !_fingerMode,
              transliteration: _fingerMode ? null : transliteration?.verse(widget.surah, verse.ayah),
              onTap: _fingerMode
                  ? null
                  : () => showVerseActions(context, verse: verse, surah: surah, bookmarks: [
                        for (final b in bookmarks)
                          if (b.contains(verse.ref)) b,
                      ]),
            ),
            if (prefs.layout == ReadingLayout.verseByVerse) const Divider(indent: 20, endIndent: 20),
          ],
        );
      },
    );

    list = ArabicHitRegistryScope(registry: _registry, child: list);
    if (_fingerMode) {
      list = FingerReadingSurface(
        scrollController: _scroll,
        onFinger: _onFinger,
        onFingerUp: () => _fingerDown = false,
        child: list,
      );
    }

    final fingerVerse = _finger == null ? null : verses[(_finger!.ayah - 1).clamp(0, verses.length - 1)];

    return Scaffold(
      appBar: AppBar(
        titleSpacing: 0,
        title: ValueListenableBuilder<int>(
          valueListenable: _currentAyah,
          builder: (context, ayah, _) {
            final v = verses.isEmpty ? null : verses[(ayah - 1).clamp(0, verses.length - 1)];
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('${surah.number}. ${surah.nameTransliterated}',
                    style: theme.textTheme.titleMedium, maxLines: 1, overflow: TextOverflow.ellipsis),
                if (v != null)
                  Text(
                    '${l10n.verseShort(ayah)} · ${l10n.juzNumber(v.juz)} · ${l10n.pageNumber(v.page)}',
                    style: theme.textTheme.bodySmall,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
              ],
            );
          },
        ),
        actions: [
          IconButton(
            tooltip: l10n.fingerReadingMode,
            isSelected: _fingerMode,
            onPressed: _toggleFingerMode,
            icon: const Icon(Icons.touch_app_outlined),
            selectedIcon: Icon(Icons.touch_app_rounded, color: reading.accent),
          ),
          if (!_fingerMode)
            IconButton(
              tooltip: l10n.listen,
              onPressed: recitingHere ? () => setState(() => _showPlayer = true) : _startRecitation,
              icon: const Icon(Icons.headphones_rounded),
            ),
          IconButton(
            tooltip: l10n.readingSettingsTitle,
            onPressed: () => showReadingSettingsSheet(context),
            icon: const Icon(Icons.text_fields_rounded),
          ),
          PopupMenuButton<String>(
            tooltip: l10n.more,
            onSelected: (v) => switch (v) {
              'goto' => _showGoTo(surah, surahRukus),
              'search' => context.push(Routes.search),
              'tajweed' => showTajweedLegend(context),
              'bookmarks' => context.push(Routes.bookmarks),
              'index' => context.go(Routes.quran),
              _ => null,
            },
            itemBuilder: (_) => [
              PopupMenuItem(value: 'goto', child: Text(l10n.goToVerse)),
              PopupMenuItem(value: 'search', child: Text(l10n.search)),
              PopupMenuItem(value: 'tajweed', child: Text(l10n.tajweedLegend)),
              PopupMenuItem(value: 'bookmarks', child: Text(l10n.bookmarksTitle)),
              PopupMenuItem(value: 'index', child: Text(l10n.surahIndex)),
            ],
          ),
        ],
      ),
      body: list,
      bottomNavigationBar: _fingerMode
          ? Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (fingerPrefs.action == FingerReadingAction.highlightAndTranslation && fingerVerse != null)
                  _FingerTranslationPanel(verse: fingerVerse, preferences: prefs),
                FingerReadingControls(
                  onPrevious: (_finger?.ayah ?? 1) > 1 ? () => _fingerStep(-1) : null,
                  onNext: (_finger?.ayah ?? _verseCount) < _verseCount ? () => _fingerStep(1) : null,
                  onExit: _toggleFingerMode,
                ),
              ],
            )
          : (_showPlayer || recitingHere)
              ? RecitationPlayerBar(
                  surah: surah.number,
                  surahName: surah.nameTransliterated,
                  verseCount: surah.verseCount,
                )
              : null,
    );
  }
}

/// Translation of the verse under the finger ("highlight and translate").
class _FingerTranslationPanel extends ConsumerWidget {
  const _FingerTranslationPanel({required this.verse, required this.preferences});

  final Verse verse;
  final ReadingPreferences preferences;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Arabic-only readers still get both translations here: that is the
    // point of this action.
    final languages = preferences.translationMode == TranslationMode.arabicOnly
        ? const {'en', 'ta'}
        : preferences.translationMode.languages;
    final withTranslations = ref.watch(quranRepositoryProvider).verse(verse.ref, languages: languages);
    return Container(
      constraints: BoxConstraints(maxHeight: MediaQuery.sizeOf(context).height * 0.28),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        border: Border(top: BorderSide(color: Theme.of(context).colorScheme.outline)),
      ),
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('${verse.surah}:${verse.ayah}',
                style: Theme.of(context).textTheme.labelMedium?.copyWith(color: context.reading.accent)),
            for (final lang in languages.toList()..sort())
              if (withTranslations.translations[lang] case final t?)
                Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: VerseTranslationText(text: t.text, language: lang, fontSize: preferences.translationFontSize),
                ),
          ],
        ),
      ),
    );
  }
}

class _SurahHeader extends ConsumerWidget {
  const _SurahHeader({required this.surah, required this.prefs, this.showBismillah = true});

  final Surah surah;
  final ReadingPreferences prefs;
  final bool showBismillah;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final reading = context.reading;
    final bismillah = showBismillah && surah.hasBismillahHeader
        ? ref.read(quranRepositoryProvider).verse(const VerseRef(1, 1)).arabic(prefs.arabicStyle.script)
        : null;

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
      child: Column(
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(vertical: 18, horizontal: 16),
            decoration: BoxDecoration(
              color: reading.surfaceAlt,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: reading.verseHighlightBorder.withValues(alpha: 0.5)),
            ),
            child: Column(
              children: [
                Text(
                  'سُورَةُ ${surah.nameArabic}',
                  textDirection: TextDirection.rtl,
                  style: TextStyle(fontFamily: AppFonts.uiArabic, fontSize: 26, height: 1.5, color: reading.accent),
                ),
                Text(surah.nameTransliterated, style: theme.textTheme.titleMedium),
                const SizedBox(height: 2),
                Text(
                  [
                    surah.nameEnglish,
                    surah.revelationType == RevelationType.meccan ? l10n.meccan : l10n.medinan,
                    l10n.versesCount(surah.verseCount),
                    l10n.rukusCount(surah.rukuCount),
                  ].join(' · '),
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodySmall,
                ),
              ],
            ),
          ),
          if (bismillah != null)
            Padding(
              padding: const EdgeInsets.only(top: 12),
              child: Text(
                bismillah,
                textDirection: TextDirection.rtl,
                textAlign: TextAlign.center,
                style: AppTypography.quran(
                  color: reading.arabicInk,
                  fontSize: prefs.arabicFontSize * 0.92,
                  fontFamily: prefs.arabicStyle.fontFamily,
                  height: prefs.lineHeight,
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _SurahFooter extends StatelessWidget {
  const _SurahFooter({required this.surah, required this.onOpen});

  final Surah surah;
  final ValueChanged<int> onOpen;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 24, 16, 32),
        child: Row(
          children: [
            if (surah.number > 1)
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () => onOpen(surah.number - 1),
                  icon: const Icon(Icons.chevron_left_rounded),
                  label: Text(l10n.previousSurah, overflow: TextOverflow.ellipsis),
                ),
              ),
            if (surah.number > 1 && surah.number < 114) const SizedBox(width: 12),
            if (surah.number < 114)
              Expanded(
                child: FilledButton.icon(
                  onPressed: () => onOpen(surah.number + 1),
                  icon: const Icon(Icons.chevron_right_rounded),
                  iconAlignment: IconAlignment.end,
                  label: Text(l10n.nextSurah, overflow: TextOverflow.ellipsis),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _GoToVerseSheet extends StatefulWidget {
  const _GoToVerseSheet({required this.surah, required this.rukus});

  final Surah surah;
  final List<Division> rukus;

  @override
  State<_GoToVerseSheet> createState() => _GoToVerseSheetState();
}

class _GoToVerseSheetState extends State<_GoToVerseSheet> {
  final _field = TextEditingController();
  String? _error;

  @override
  void dispose() {
    _field.dispose();
    super.dispose();
  }

  void _submit() {
    final n = int.tryParse(_field.text.trim());
    if (n == null || n < 1 || n > widget.surah.verseCount) {
      setState(() => _error = AppLocalizations.of(context).verseRange(widget.surah.verseCount));
      return;
    }
    Navigator.pop(context, n);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: ListView(
        shrinkWrap: true,
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
        children: [
          Text(l10n.goToVerse, style: theme.textTheme.titleLarge),
          const SizedBox(height: 12),
          TextField(
            controller: _field,
            autofocus: true,
            keyboardType: TextInputType.number,
            textInputAction: TextInputAction.go,
            onSubmitted: (_) => _submit(),
            decoration: InputDecoration(
              labelText: l10n.verseRange(widget.surah.verseCount),
              errorText: _error,
              border: const OutlineInputBorder(borderRadius: BorderRadius.all(Radius.circular(14))),
              suffixIcon: IconButton(onPressed: _submit, icon: const Icon(Icons.arrow_forward_rounded)),
            ),
          ),
          if (widget.rukus.length > 1) ...[
            const SizedBox(height: 20),
            Text(l10n.rukusTitle.toUpperCase(), style: theme.textTheme.labelSmall),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final (i, d) in widget.rukus.indexed)
                  ActionChip(
                    label: Text('${l10n.rukuNumber(i + 1)} · ${d.start.ayah}'),
                    onPressed: () => Navigator.pop(context, d.start.ayah),
                  ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}
