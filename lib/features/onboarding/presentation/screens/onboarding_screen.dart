import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/l10n/app_localizations.dart';
import '../../../../core/routing/app_router.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../shared/widgets/geometric_pattern.dart';
import '../../../../shared/widgets/loading_view.dart';
import '../../../../shared/widgets/quran_text.dart';
import '../../../../shared/widgets/verse_number_badge.dart';
import '../../domain/entities/intro_content.dart';
import '../controllers/intro_providers.dart';
import '../controllers/onboarding_status_controller.dart';
import '../widgets/recitation_bar.dart';
import '../widgets/verse_card.dart';

/// Language labels for translations. Each is written in its own language.
const _translationLabels = {'en': 'English', 'ta': 'தமிழ்'};

/// First-launch introduction (shown once; afterwards the app opens on the
/// dashboard):
///   1. Surah Al-ʿAlaq 1–5 with recitation and verse highlighting
///   2. The dua "Rabbi zidni ilma", then "Begin Your Quran Journey".
/// Also reachable from Settings ([isReplay]) without resetting first launch.
class OnboardingScreen extends ConsumerStatefulWidget {
  const OnboardingScreen({super.key, this.isReplay = false});

  final bool isReplay;

  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen> {
  static const _pageCount = 2;
  static const _revelationPage = 0;

  final _pages = PageController();
  int _page = 0;

  @override
  void dispose() {
    _pages.dispose();
    super.dispose();
  }

  Duration get _transition => MediaQuery.disableAnimationsOf(context)
      ? const Duration(milliseconds: 1)
      : const Duration(milliseconds: 420);

  void _goTo(int page) => _pages.animateToPage(page, duration: _transition, curve: Curves.easeInOutCubic);

  void _onPageChanged(int page) {
    if (_page == _revelationPage && page != _revelationPage) {
      ref.read(introRecitationProvider.notifier).stop();
    }
    setState(() => _page = page);
  }

  Future<void> _finish() async {
    await ref.read(introRecitationProvider.notifier).stop();
    if (!widget.isReplay) {
      await ref.read(onboardingCompletedProvider.notifier).complete();
    }
    if (mounted) context.go(Routes.home);
  }

  @override
  Widget build(BuildContext context) {
    final content = ref.watch(introContentProvider);
    final l10n = AppLocalizations.of(context);

    return PopScope(
      canPop: _page == 0 && widget.isReplay,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop && _page > 0) _goTo(_page - 1);
      },
      child: Scaffold(
        body: content.when(
          loading: () => const LoadingView(),
          error: (_, _) => ErrorView(onRetry: () => ref.invalidate(introContentProvider)),
          data: (data) => SafeArea(
            child: Column(
              children: [
                _TopBar(
                  page: _page,
                  pageCount: _pageCount,
                  onBack: _page > 0 ? () => _goTo(_page - 1) : null,
                  onClose: widget.isReplay ? () => context.go(Routes.home) : null,
                  backLabel: l10n.back,
                ),
                Expanded(
                  child: PageView(
                    controller: _pages,
                    onPageChanged: _onPageChanged,
                    children: [
                      _RevelationPage(content: data, onContinue: () => _goTo(1)),
                      _DuaPage(content: data, onFinish: _finish),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _TopBar extends StatelessWidget {
  const _TopBar({
    required this.page,
    required this.pageCount,
    required this.onBack,
    required this.onClose,
    required this.backLabel,
  });

  final int page;
  final int pageCount;
  final VoidCallback? onBack;
  final VoidCallback? onClose;
  final String backLabel;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return SizedBox(
      height: 56,
      child: Row(
        children: [
          SizedBox(
            width: 56,
            child: onBack == null
                ? null
                : IconButton(
                    tooltip: backLabel,
                    onPressed: onBack,
                    icon: const Icon(Icons.arrow_back_rounded),
                  ),
          ),
          Expanded(
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                for (var i = 0; i < pageCount; i++)
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 260),
                    margin: const EdgeInsets.symmetric(horizontal: 4),
                    width: i == page ? 22 : 8,
                    height: 8,
                    decoration: BoxDecoration(
                      color: i == page ? context.reading.accent : scheme.outline,
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
              ],
            ),
          ),
          SizedBox(
            width: 56,
            child: onClose == null
                ? null
                : IconButton(
                    tooltip: MaterialLocalizations.of(context).closeButtonTooltip,
                    onPressed: onClose,
                    icon: const Icon(Icons.close_rounded),
                  ),
          ),
        ],
      ),
    );
  }
}

class _RevelationPage extends ConsumerStatefulWidget {
  const _RevelationPage({required this.content, required this.onContinue});

  final IntroContent content;
  final VoidCallback onContinue;

  @override
  ConsumerState<_RevelationPage> createState() => _RevelationPageState();
}

class _RevelationPageState extends ConsumerState<_RevelationPage>
    with AutomaticKeepAliveClientMixin {
  // Track 0 is the Bismillah; track n is verse n.
  late final _trackKeys = List.generate(widget.content.verses.length + 1, (_) => GlobalKey());

  @override
  bool get wantKeepAlive => true;

  void _scrollToTrack(int track) {
    final ctx = _trackKeys[track].currentContext;
    if (ctx == null) return;
    Scrollable.ensureVisible(
      ctx,
      alignment: 0.25,
      duration: MediaQuery.disableAnimationsOf(context) ? Duration.zero : const Duration(milliseconds: 450),
      curve: Curves.easeInOutCubic,
    );
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final content = widget.content;
    final recitation = ref.watch(introRecitationProvider);
    final controller = ref.read(introRecitationProvider.notifier);

    ref.listen(introRecitationProvider.select((s) => s.currentTrack), (prev, next) {
      if (next != null && next != prev && next < _trackKeys.length) _scrollToTrack(next);
    });

    return Column(
      children: [
        Expanded(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
            children: [
              _SurahHeader(content: content, subtitle: l10n.alAlaqIntro),
              const SizedBox(height: 20),
              _BismillahTile(
                key: _trackKeys[0],
                text: content.bismillah.arabic,
                active: recitation.currentTrack == 0,
                onTap: () => controller.playTrack(0),
              ),
              const SizedBox(height: 12),
              for (final (i, verse) in content.verses.indexed) ...[
                VerseCard(
                  key: _trackKeys[i + 1],
                  verse: verse,
                  isActive: recitation.currentTrack == i + 1,
                  onTap: () => controller.playTrack(i + 1),
                  translationLabels: _translationLabels,
                ),
                const SizedBox(height: 12),
              ],
              const SizedBox(height: 8),
              _AttributionFootnote(content: content),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
          child: Row(
            children: [
              Expanded(
                child: RecitationBar(
                  state: recitation,
                  reciter: content.attribution.reciter,
                  onToggle: controller.toggle,
                ),
              ),
              const SizedBox(width: 12),
              SizedBox(
                height: 68,
                child: FilledButton(
                  onPressed: widget.onContinue,
                  style: FilledButton.styleFrom(padding: const EdgeInsets.symmetric(horizontal: 22)),
                  child: Text(l10n.continueLabel, style: theme.textTheme.labelLarge?.copyWith(color: theme.colorScheme.onPrimary)),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _SurahHeader extends StatelessWidget {
  const _SurahHeader({required this.content, required this.subtitle});

  final IntroContent content;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final reading = context.reading;
    return Column(
      children: [
        Text(
          'سُورَةُ ${content.surahNameArabic}',
          textDirection: TextDirection.rtl,
          style: TextStyle(fontFamily: 'NotoNaskhArabic', fontSize: 28, height: 1.5, color: reading.accent),
        ),
        Text(
          '${content.surahNameTransliterated} · ${content.surahNameEnglish}',
          style: theme.textTheme.titleMedium,
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 4),
        Text(
          '$subtitle · ${content.surahNumber}:1–${content.verses.length}',
          style: theme.textTheme.bodySmall,
          textAlign: TextAlign.center,
        ),
      ],
    );
  }
}

class _BismillahTile extends StatelessWidget {
  const _BismillahTile({super.key, required this.text, required this.active, required this.onTap});

  final String text;
  final bool active;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final reading = context.reading;
    return AnimatedContainer(
      duration: const Duration(milliseconds: 320),
      decoration: BoxDecoration(
        color: active ? reading.verseHighlight : Colors.transparent,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: active ? reading.verseHighlightBorder : Colors.transparent, width: 1.5),
      ),
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          borderRadius: BorderRadius.circular(22),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
            child: QuranText(text, fontSize: 28),
          ),
        ),
      ),
    );
  }
}

class _AttributionFootnote extends StatelessWidget {
  const _AttributionFootnote({required this.content});

  final IntroContent content;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final a = content.attribution;
    final style = Theme.of(context).textTheme.bodySmall;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(l10n.translationNotice, style: style?.copyWith(fontStyle: FontStyle.italic)),
        const SizedBox(height: 6),
        Text(
          [
            '${a.arabicSource} (${a.arabicEdition})',
            for (final t in a.translations.values) t.title,
            '${a.reciter} · ${a.recitationSource}',
          ].join('\n'),
          style: style,
        ),
      ],
    );
  }
}

class _DuaPage extends StatefulWidget {
  const _DuaPage({required this.content, required this.onFinish});

  final IntroContent content;
  final Future<void> Function() onFinish;

  @override
  State<_DuaPage> createState() => _DuaPageState();
}

class _DuaPageState extends State<_DuaPage> {
  bool _showVerse = false;
  bool _finishing = false;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final reading = context.reading;
    final verse = widget.content.duaSourceVerse;

    return Column(
      children: [
        Expanded(
          child: GeometricPatternBackground(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
              child: Column(
                children: [
                  Text(l10n.duaHeading.toUpperCase(), style: theme.textTheme.labelSmall?.copyWith(color: reading.accent)),
                  const SizedBox(height: 16),
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(24, 28, 24, 24),
                      child: Column(
                        children: [
                          const QuranText(IntroDua.arabic, fontSize: 44),
                          const SizedBox(height: 8),
                          Text(
                            IntroDua.transliteration,
                            style: theme.textTheme.titleMedium?.copyWith(
                              fontStyle: FontStyle.italic,
                              color: reading.accent,
                            ),
                            semanticsLabel: '${l10n.duaTransliterationLabel}: ${IntroDua.transliteration}',
                          ),
                          const SizedBox(height: 20),
                          const Divider(),
                          const SizedBox(height: 16),
                          TranslationText(
                            text: '“${IntroDua.english}”',
                            languageCode: 'en',
                            label: _translationLabels['en'],
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: 16),
                          TranslationText(
                            text: IntroDua.tamil,
                            languageCode: 'ta',
                            label: _translationLabels['ta'],
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: 20),
                          Text(l10n.duaFromVerse(verse.reference), style: theme.textTheme.bodySmall),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  TextButton.icon(
                    onPressed: () => setState(() => _showVerse = !_showVerse),
                    icon: Icon(_showVerse ? Icons.expand_less_rounded : Icons.expand_more_rounded),
                    label: Text(_showVerse ? l10n.hideFullVerse : l10n.showFullVerse),
                  ),
                  AnimatedSize(
                    duration: const Duration(milliseconds: 280),
                    curve: Curves.easeInOutCubic,
                    alignment: Alignment.topCenter,
                    child: !_showVerse
                        ? const SizedBox(width: double.infinity)
                        : Padding(
                            padding: const EdgeInsets.only(top: 4),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                Row(
                                  children: [
                                    VerseNumberBadge(number: verse.ayah),
                                    const SizedBox(width: 10),
                                    Text(verse.reference, style: theme.textTheme.labelMedium),
                                  ],
                                ),
                                QuranText(verse.arabic, fontSize: 26),
                                for (final e in _translationLabels.entries)
                                  if (verse.translations[e.key] case final text?)
                                    Padding(
                                      padding: const EdgeInsets.only(top: 10),
                                      child: TranslationText(text: text, languageCode: e.key, label: e.value),
                                    ),
                                const SizedBox(height: 12),
                                Text(l10n.translationNotice,
                                    style: theme.textTheme.bodySmall?.copyWith(fontStyle: FontStyle.italic)),
                              ],
                            ),
                          ),
                  ),
                ],
              ),
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
          child: SizedBox(
            width: double.infinity,
            child: FilledButton.icon(
              onPressed: _finishing
                  ? null
                  : () async {
                      setState(() => _finishing = true);
                      await widget.onFinish();
                      if (mounted) setState(() => _finishing = false);
                    },
              icon: const Icon(Icons.menu_book_rounded),
              label: Text(l10n.beginJourney),
            ),
          ),
        ),
      ],
    );
  }
}
