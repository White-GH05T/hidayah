import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/l10n/app_localizations.dart';
import '../../../core/routing/app_router.dart';
import '../../../core/services/database_providers.dart';
import '../../../core/services/share_service.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/theme/app_typography.dart';
import '../../learning/presentation/learning_providers.dart';
import '../../learning/presentation/verse_example_card.dart';
import '../../quran/domain/entities/quran_entities.dart';
import '../../quran/presentation/controllers/quran_providers.dart';
import '../../recitation/domain/recitation_player.dart';
import '../../recitation/presentation/controllers/recitation_providers.dart';
import '../data/bayan_repository.dart';
import '../domain/bayan.dart';

final bayanLibraryProvider = Provider<BayanLibraryRepository>((ref) => BayanLibraryRepository(ref.watch(userDatabaseProvider)));

class _Revision extends Notifier<int> {
  @override
  int build() => 0;
  void bump() => state++;
}

final bayanRevisionProvider = NotifierProvider<_Revision, int>(_Revision.new);

// -------------------------------------------------------------- audio

@immutable
class LectureAudioState {
  const LectureAudioState({this.itemId, this.isPlaying = false, this.isBuffering = false, this.hasError = false});

  final int? itemId;
  final bool isPlaying;
  final bool isBuffering;
  final bool hasError;
}

/// Streams an audio lecture from its link. Verse recitation is stopped first
/// so two players never talk over each other.
class LectureAudioController extends Notifier<LectureAudioState> {
  RecitationPlayer? _player;
  StreamSubscription<RecitationPlaybackState>? _sub;

  @override
  LectureAudioState build() {
    ref.onDispose(() {
      _sub?.cancel();
      _player?.dispose();
    });
    return const LectureAudioState();
  }

  Future<void> toggle(BayanItem item) async {
    final uri = item.uri;
    if (uri == null) return;
    final player = _player ??= ref.read(recitationPlayerFactoryProvider)();
    _sub ??= player.states.listen((s) {
      if (!ref.mounted || state.itemId == null) return;
      state = LectureAudioState(itemId: state.itemId, isPlaying: s.isPlaying, isBuffering: s.isBuffering, hasError: s.hasError);
    });
    if (state.itemId == item.id) {
      state.isPlaying ? await player.pause() : await player.play();
      return;
    }
    await ref.read(quranAudioProvider.notifier).stop();
    state = LectureAudioState(itemId: item.id, isBuffering: true);
    try {
      await player.load([UrlTrack(uri)]);
      await player.play();
    } catch (_) {
      if (ref.mounted) state = LectureAudioState(itemId: item.id, hasError: true);
    }
  }

  Future<void> stop() async {
    await _player?.stop();
    if (ref.mounted) state = const LectureAudioState();
  }
}

final lectureAudioProvider = NotifierProvider<LectureAudioController, LectureAudioState>(LectureAudioController.new);

IconData _topicIcon(String id) => switch (id) {
      'tawheed' => Icons.brightness_7_outlined,
      'salah' => Icons.mosque_outlined,
      'sabr' => Icons.spa_outlined,
      'akhlaq' => Icons.favorite_outline_rounded,
      'family' => Icons.family_restroom_rounded,
      'parenting' => Icons.child_care_rounded,
      'history' => Icons.history_edu_outlined,
      'quran' => Icons.menu_book_rounded,
      'hadith' => Icons.auto_stories_outlined,
      _ => Icons.wb_twilight_outlined,
    };

IconData _kindIcon(BayanKind k) => switch (k) {
      BayanKind.audio => Icons.headphones_outlined,
      BayanKind.video => Icons.ondemand_video_outlined,
      BayanKind.reading => Icons.article_outlined,
    };

String kindLabel(AppLocalizations l10n, BayanKind k) => switch (k) {
      BayanKind.audio => l10n.bayanAudio,
      BayanKind.video => l10n.bayanVideo,
      BayanKind.reading => l10n.bayanReading,
    };

// ------------------------------------------------------------- screens

class BayanHomeScreen extends ConsumerStatefulWidget {
  const BayanHomeScreen({super.key});

  @override
  ConsumerState<BayanHomeScreen> createState() => _BayanHomeScreenState();
}

class _BayanHomeScreenState extends ConsumerState<BayanHomeScreen> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final lang = Localizations.localeOf(context).languageCode;
    final content = ref.watch(learningContentProvider);
    ref.watch(bayanRevisionProvider);
    final library = ref.read(bayanLibraryProvider);
    final savedTopics = library.savedTopics();
    final q = _query.trim().toLowerCase();
    final topics = content.bayanTopics.where((t) {
      if (q.isEmpty) return true;
      return [t.title.en, t.title.ta, t.nameAr, t.description.en, t.description.ta].any((s) => s.toLowerCase().contains(q));
    }).toList();
    final items = q.isEmpty ? library.items(savedOnly: true) : library.items(query: _query);

    return Scaffold(
      appBar: AppBar(title: Text(l10n.moduleBayan)),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.push(Routes.bayanNew()),
        icon: const Icon(Icons.add_rounded),
        label: Text(l10n.bayanAddLecture),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
        children: [
          TextField(
            onChanged: (v) => setState(() => _query = v),
            decoration: InputDecoration(
              hintText: l10n.bayanSearchHint,
              prefixIcon: const Icon(Icons.search_rounded),
              border: const OutlineInputBorder(borderRadius: BorderRadius.all(Radius.circular(14))),
            ),
          ),
          const SizedBox(height: 12),
          ReviewNotice(review: content.bayanReview),
          if (items.isNotEmpty) ...[
            Padding(
              padding: const EdgeInsets.fromLTRB(4, 16, 4, 8),
              child: Text((q.isEmpty ? l10n.bayanSaved : l10n.bayanLectures).toUpperCase(), style: theme.textTheme.labelSmall),
            ),
            for (final item in items) BayanItemTile(item: item, showTopic: true),
          ],
          Padding(
            padding: const EdgeInsets.fromLTRB(4, 16, 4, 8),
            child: Text(l10n.bayanTopics.toUpperCase(), style: theme.textTheme.labelSmall),
          ),
          if (topics.isEmpty) Padding(padding: const EdgeInsets.all(16), child: Text(l10n.noMatches)),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: SliverGridDelegateWithMaxCrossAxisExtent(
              maxCrossAxisExtent: 200,
              mainAxisSpacing: 10,
              crossAxisSpacing: 10,
              mainAxisExtent: MediaQuery.textScalerOf(context).scale(140),
            ),
            itemCount: topics.length,
            itemBuilder: (context, i) {
              final t = topics[i];
              return Card(
                margin: EdgeInsets.zero,
                child: InkWell(
                  borderRadius: BorderRadius.circular(16),
                  onTap: () => context.push(Routes.bayanTopic(t.id)),
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(_topicIcon(t.id), color: context.reading.accent),
                            const Spacer(),
                            if (savedTopics.contains(t.id)) Icon(Icons.bookmark_rounded, size: 18, color: context.reading.accent),
                          ],
                        ),
                        const Spacer(),
                        Text(t.title.of(lang), style: theme.textTheme.titleSmall, maxLines: 2, overflow: TextOverflow.ellipsis),
                        Text(t.nameAr,
                            textDirection: TextDirection.rtl,
                            style: TextStyle(fontFamily: AppFonts.uiArabic, fontSize: 14, color: context.reading.accent)),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
          const SizedBox(height: 16),
          Text(l10n.bayanProviderNote, style: theme.textTheme.bodySmall),
        ],
      ),
    );
  }
}

class BayanTopicScreen extends ConsumerStatefulWidget {
  const BayanTopicScreen({super.key, required this.topicId});

  final String topicId;

  @override
  ConsumerState<BayanTopicScreen> createState() => _BayanTopicScreenState();
}

class _BayanTopicScreenState extends ConsumerState<BayanTopicScreen> with StopsRecitationOnExit {
  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final lang = Localizations.localeOf(context).languageCode;
    final topic = ref.watch(learningContentProvider).topic(widget.topicId);
    if (topic == null) return Scaffold(appBar: AppBar(), body: Center(child: Text(l10n.itemMissing)));
    ref.watch(bayanRevisionProvider);
    final library = ref.read(bayanLibraryProvider);
    final saved = library.savedTopics().contains(topic.id);
    final items = library.items(topic: topic.id);
    final quran = ref.watch(quranRepositoryProvider);
    final meaningLang = lang == 'ta' ? 'ta' : 'en';

    return Scaffold(
      appBar: AppBar(
        title: Text(topic.title.of(lang)),
        actions: [
          IconButton(
            tooltip: saved ? l10n.bayanUnsaveTopic : l10n.bayanSaveTopic,
            onPressed: () {
              library.setTopicSaved(topic.id, !saved);
              ref.read(bayanRevisionProvider.notifier).bump();
            },
            icon: Icon(saved ? Icons.bookmark_rounded : Icons.bookmark_add_outlined),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.push(Routes.bayanNew(topic: topic.id)),
        icon: const Icon(Icons.add_rounded),
        label: Text(l10n.bayanAddLecture),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
        children: [
          Text(topic.nameAr,
              textDirection: TextDirection.rtl,
              textAlign: TextAlign.center,
              style: TextStyle(fontFamily: AppFonts.uiArabic, fontSize: 28, color: context.reading.accent)),
          const SizedBox(height: 8),
          Text(topic.description.of(lang), style: theme.textTheme.bodyLarge),
          Padding(
            padding: const EdgeInsets.fromLTRB(4, 20, 4, 8),
            child: Text(l10n.bayanLectures.toUpperCase(), style: theme.textTheme.labelSmall),
          ),
          if (items.isEmpty)
            Padding(padding: const EdgeInsets.symmetric(vertical: 8), child: Text(l10n.bayanNoLectures, style: theme.textTheme.bodySmall)),
          for (final item in items) BayanItemTile(item: item),
          Padding(
            padding: const EdgeInsets.fromLTRB(4, 20, 4, 8),
            child: Text(l10n.bayanReadingMaterials.toUpperCase(), style: theme.textTheme.labelSmall),
          ),
          for (final range in topic.verses)
            for (var a = range.from; a <= range.to; a++)
              VerseExampleCard(
                surah: range.surah,
                ayah: a,
                text: quran.verse(VerseRef(range.surah, a)).textUthmani,
                translation: meaningLang,
                fontSize: 24,
              ),
          const SizedBox(height: 8),
          OutlinedButton.icon(
            onPressed: () => context.push(Routes.hadithSearch(query: topic.hadithSearch.of(lang))),
            icon: const Icon(Icons.auto_stories_outlined),
            label: Text(l10n.bayanRelatedHadith),
          ),
        ],
      ),
    );
  }
}

class BayanItemTile extends ConsumerWidget {
  const BayanItemTile({super.key, required this.item, this.showTopic = false});

  final BayanItem item;
  final bool showTopic;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final lang = Localizations.localeOf(context).languageCode;
    final audio = ref.watch(lectureAudioProvider);
    final active = audio.itemId == item.id;
    final topic = ref.watch(learningContentProvider).topic(item.topic);
    final subtitle = [
      kindLabel(l10n, item.kind),
      if (item.speaker != null) item.speaker!,
      if (showTopic && topic != null) topic.title.of(lang),
      if (active && audio.hasError) l10n.bayanPlaybackError,
    ].join(' · ');

    Future<void> open() async {
      final uri = item.uri;
      if (uri == null) return;
      if (item.kind == BayanKind.audio) {
        await ref.read(lectureAudioProvider.notifier).toggle(item);
      } else if (!await ref.read(shareServiceProvider).openExternal(uri) && context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(l10n.bayanCannotOpen)));
      }
    }

    return Card(
      child: ListTile(
        contentPadding: const EdgeInsets.fromLTRB(16, 4, 4, 4),
        leading: Icon(_kindIcon(item.kind), color: context.reading.accent),
        title: Text(item.title, maxLines: 2, overflow: TextOverflow.ellipsis),
        subtitle: Text(subtitle),
        onTap: () => context.push(Routes.bayanEdit(item.id)),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (item.bookmarked || item.savedForLater)
              Icon(item.bookmarked ? Icons.star_rounded : Icons.watch_later_outlined, size: 18, color: context.reading.accent),
            if (item.uri != null)
              IconButton(
                tooltip: item.kind == BayanKind.audio ? (active && audio.isPlaying ? l10n.pause : l10n.bayanPlay) : l10n.bayanOpen,
                onPressed: open,
                icon: Icon(item.kind == BayanKind.audio
                    ? (active && audio.isPlaying ? Icons.pause_circle_outline_rounded : Icons.play_circle_outline_rounded)
                    : Icons.open_in_new_rounded),
              ),
          ],
        ),
      ),
    );
  }
}

class BayanItemEditorScreen extends ConsumerStatefulWidget {
  const BayanItemEditorScreen({super.key, this.id, this.topic});

  final int? id;
  final String? topic;

  @override
  ConsumerState<BayanItemEditorScreen> createState() => _BayanItemEditorScreenState();
}

class _BayanItemEditorScreenState extends ConsumerState<BayanItemEditorScreen> {
  late BayanItem _item;
  late final TextEditingController _title, _speaker, _url, _notes;
  bool _missing = false;

  @override
  void initState() {
    super.initState();
    final existing = widget.id == null ? null : ref.read(bayanLibraryProvider).get(widget.id!);
    _missing = widget.id != null && existing == null;
    final topics = ref.read(learningContentProvider).bayanTopics;
    _item = existing ??
        BayanItem(
          id: 0,
          topic: topics.any((t) => t.id == widget.topic) ? widget.topic! : topics.first.id,
          kind: BayanKind.audio,
          title: '',
        );
    _title = TextEditingController(text: _item.title);
    _speaker = TextEditingController(text: _item.speaker ?? '');
    _url = TextEditingController(text: _item.url ?? '');
    _notes = TextEditingController(text: _item.notes ?? '');
  }

  @override
  void dispose() {
    for (final c in [_title, _speaker, _url, _notes]) {
      c.dispose();
    }
    super.dispose();
  }

  bool get _urlValid => _url.text.trim().isEmpty || _item.copyWith(url: _url.text).uri != null;

  void _save() {
    ref.read(bayanLibraryProvider).save(_item.copyWith(
          title: _title.text,
          speaker: _speaker.text,
          url: _url.text,
          notes: _notes.text,
        ));
    ref.read(bayanRevisionProvider.notifier).bump();
    context.pop();
  }

  Future<void> _delete() async {
    final l10n = AppLocalizations.of(context);
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.deleteEntryTitle),
        content: Text(l10n.cannotUndo),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: Text(l10n.cancel)),
          FilledButton(onPressed: () => Navigator.pop(context, true), child: Text(l10n.delete)),
        ],
      ),
    );
    if (ok != true || !mounted) return;
    if (ref.read(lectureAudioProvider).itemId == _item.id) await ref.read(lectureAudioProvider.notifier).stop();
    ref.read(bayanLibraryProvider).delete(_item.id);
    ref.read(bayanRevisionProvider.notifier).bump();
    if (mounted) context.pop();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final lang = Localizations.localeOf(context).languageCode;
    if (_missing) return Scaffold(appBar: AppBar(), body: Center(child: Text(l10n.itemMissing)));
    final topics = ref.watch(learningContentProvider).bayanTopics;
    InputDecoration deco(String label, {String? hint, String? error}) => InputDecoration(
          labelText: label,
          hintText: hint,
          errorText: error,
          border: const OutlineInputBorder(borderRadius: BorderRadius.all(Radius.circular(14))),
        );
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.id == null ? l10n.bayanAddLecture : l10n.editEntry),
        actions: [
          if (widget.id != null)
            IconButton(tooltip: l10n.delete, onPressed: _delete, icon: const Icon(Icons.delete_outline_rounded)),
          TextButton(
            onPressed: _title.text.trim().isEmpty || !_urlValid ? null : _save,
            child: Text(l10n.save),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          SegmentedButton<BayanKind>(
            segments: [
              for (final k in BayanKind.values) ButtonSegment(value: k, icon: Icon(_kindIcon(k)), label: Text(kindLabel(l10n, k))),
            ],
            selected: {_item.kind},
            onSelectionChanged: (s) => setState(() => _item = _item.copyWith(kind: s.first)),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _title,
            onChanged: (_) => setState(() {}),
            textCapitalization: TextCapitalization.sentences,
            decoration: deco(l10n.titleLabel),
          ),
          const SizedBox(height: 12),
          TextField(controller: _speaker, textCapitalization: TextCapitalization.words, decoration: deco(l10n.bayanSpeaker)),
          const SizedBox(height: 12),
          TextField(
            controller: _url,
            keyboardType: TextInputType.url,
            autocorrect: false,
            onChanged: (_) => setState(() {}),
            decoration: deco(l10n.bayanLink, hint: 'https://…', error: _urlValid ? null : l10n.bayanLinkInvalid),
          ),
          const SizedBox(height: 12),
          DropdownButtonFormField<String>(
            isExpanded: true,
            initialValue: _item.topic,
            decoration: deco(l10n.bayanTopic),
            items: [for (final t in topics) DropdownMenuItem(value: t.id, child: Text(t.title.of(lang)))],
            onChanged: (t) => setState(() => _item = _item.copyWith(topic: t)),
          ),
          const SizedBox(height: 12),
          TextField(controller: _notes, minLines: 3, maxLines: 10, decoration: deco(l10n.bayanNotes)),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(l10n.bayanSaveForLater),
            value: _item.savedForLater,
            onChanged: (v) => setState(() => _item = _item.copyWith(savedForLater: v)),
          ),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(l10n.addBookmark),
            value: _item.bookmarked,
            onChanged: (v) => setState(() => _item = _item.copyWith(bookmarked: v)),
          ),
          const SizedBox(height: 8),
          Text(l10n.bayanVerifyNote, style: Theme.of(context).textTheme.bodySmall),
        ],
      ),
    );
  }
}
