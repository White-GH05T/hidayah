import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/services/preferences_service.dart';
import '../../data/just_audio_recitation_player.dart';
import '../../data/recitation_repository.dart';
import '../../domain/recitation_player.dart';
import '../../domain/reciter.dart';

/// App support directory, resolved in `main()`.
final appSupportDirectoryProvider = Provider<Directory>(
  (ref) => throw UnimplementedError('appSupportDirectoryProvider must be overridden'),
);

final recitationRepositoryProvider = Provider<RecitationRepository>(
  (ref) => RecitationRepository(ref.watch(appSupportDirectoryProvider)),
);

/// Factory so each owner gets its own player and tests can inject a fake.
final recitationPlayerFactoryProvider = Provider<RecitationPlayer Function()>(
  (ref) => JustAudioRecitationPlayer.new,
);

// ------------------------------------------------------------ preferences

@immutable
class RecitationPreferences {
  const RecitationPreferences({this.reciterId = 'alafasy', this.speed = 1.0, this.followAudio = true});

  final String reciterId;
  final double speed;

  /// Scroll the reader to keep the recited verse visible.
  final bool followAudio;

  Reciter get reciter => reciterById(reciterId);

  static const speeds = [0.75, 1.0, 1.25, 1.5];

  RecitationPreferences copyWith({String? reciterId, double? speed, bool? followAudio}) => RecitationPreferences(
        reciterId: reciterId ?? this.reciterId,
        speed: speed ?? this.speed,
        followAudio: followAudio ?? this.followAudio,
      );

  Map<String, Object> toJson() => {'reciterId': reciterId, 'speed': speed, 'followAudio': followAudio};

  factory RecitationPreferences.fromJson(Map<String, dynamic> j) => RecitationPreferences(
        reciterId: reciterById(j['reciterId'] as String?).id,
        speed: speeds.contains(j['speed']) ? (j['speed'] as num).toDouble() : 1.0,
        followAudio: j['followAudio'] as bool? ?? true,
      );
}

class RecitationPreferencesController extends Notifier<RecitationPreferences> {
  @override
  RecitationPreferences build() {
    final raw = ref.read(preferencesServiceProvider).recitationPreferences;
    if (raw == null) return const RecitationPreferences();
    try {
      return RecitationPreferences.fromJson(jsonDecode(raw) as Map<String, dynamic>);
    } on FormatException {
      return const RecitationPreferences();
    }
  }

  Future<void> update(RecitationPreferences Function(RecitationPreferences) change) async {
    state = change(state);
    await ref.read(preferencesServiceProvider).setRecitationPreferences(jsonEncode(state.toJson()));
  }
}

final recitationPreferencesProvider =
    NotifierProvider<RecitationPreferencesController, RecitationPreferences>(RecitationPreferencesController.new);

// ------------------------------------------------------------- playback

@immutable
class QuranAudioState {
  const QuranAudioState({
    this.surah,
    this.ayah,
    this.isPlaying = false,
    this.isBuffering = false,
    this.hasError = false,
    this.loop = RecitationLoop.off,
    this.singleVerse = false,
  });

  /// Surah of the loaded session, null when nothing is loaded.
  final int? surah;

  /// Verse currently being recited (or paused on).
  final int? ayah;
  final bool isPlaying;
  final bool isBuffering;
  final bool hasError;
  final RecitationLoop loop;

  /// True when only one verse was requested (Finger Reading "recite").
  final bool singleVerse;

  bool get isActive => surah != null;

  QuranAudioState copyWith({
    int? surah,
    int? ayah,
    bool? isPlaying,
    bool? isBuffering,
    bool? hasError,
    RecitationLoop? loop,
    bool? singleVerse,
  }) =>
      QuranAudioState(
        surah: surah ?? this.surah,
        ayah: ayah ?? this.ayah,
        isPlaying: isPlaying ?? this.isPlaying,
        isBuffering: isBuffering ?? this.isBuffering,
        hasError: hasError ?? this.hasError,
        loop: loop ?? this.loop,
        singleVerse: singleVerse ?? this.singleVerse,
      );

  @override
  bool operator ==(Object other) =>
      other is QuranAudioState &&
      other.surah == surah &&
      other.ayah == ayah &&
      other.isPlaying == isPlaying &&
      other.isBuffering == isBuffering &&
      other.hasError == hasError &&
      other.loop == loop &&
      other.singleVerse == singleVerse;

  @override
  int get hashCode => Object.hash(surah, ayah, isPlaying, isBuffering, hasError, loop, singleVerse);
}

/// Verse-by-verse recitation for the reader and Finger Reading Mode.
///
/// A continuous session loads the whole surah (so "repeat surah" works and
/// verses play gaplessly); a single-verse session loads just one verse.
class QuranAudioController extends Notifier<QuranAudioState> {
  RecitationPlayer? _player;
  StreamSubscription<RecitationPlaybackState>? _sub;
  int _verseCount = 0;
  int _firstAyah = 1;

  @override
  QuranAudioState build() {
    ref.onDispose(() {
      _sub?.cancel();
      _player?.dispose();
    });
    return const QuranAudioState();
  }

  RecitationPlayer get _ensurePlayer {
    final existing = _player;
    if (existing != null) return existing;
    final player = ref.read(recitationPlayerFactoryProvider)();
    _player = player;
    _sub = player.states.listen(_onPlayerState);
    return player;
  }

  void _onPlayerState(RecitationPlaybackState s) {
    if (!ref.mounted || !state.isActive) return;
    final track = s.currentTrack;
    state = state.copyWith(
      ayah: track == null ? state.ayah : _firstAyah + track,
      isPlaying: s.isPlaying,
      isBuffering: s.isBuffering,
      hasError: s.hasError,
    );
  }

  Future<void> _load(int surah, int fromAyah, int verseCount, {required bool single}) async {
    final prefs = ref.read(recitationPreferencesProvider);
    final repo = ref.read(recitationRepositoryProvider);
    final player = _ensurePlayer;
    _verseCount = verseCount;
    _firstAyah = single ? fromAyah : 1;
    final tracks = single
        ? [repo.track(prefs.reciter, surah, fromAyah)]
        : [for (var a = 1; a <= verseCount; a++) repo.track(prefs.reciter, surah, a)];
    state = state.copyWith(surah: surah, ayah: fromAyah, singleVerse: single, hasError: false, isBuffering: true);
    await player.load(tracks, initialIndex: single ? 0 : fromAyah - 1);
    await player.setSpeed(prefs.speed);
    await player.setLoop(state.loop);
    await player.play();
  }

  /// Recite from [ayah] to the end of the surah.
  Future<void> playFrom(int surah, int ayah, {required int verseCount}) async {
    if (state.isActive && state.surah == surah && !state.singleVerse && _player != null) {
      state = state.copyWith(ayah: ayah);
      await _player!.playFrom(ayah - 1);
      return;
    }
    await _load(surah, ayah, verseCount, single: false);
  }

  /// Recite only [ayah].
  Future<void> playVerse(int surah, int ayah, {required int verseCount}) =>
      _load(surah, ayah, verseCount, single: true);

  Future<void> toggle() async {
    final player = _player;
    if (player == null || !state.isActive) return;
    state.isPlaying ? await player.pause() : await player.play();
  }

  Future<void> pause() async => _player?.pause();

  Future<void> next() => _step(1);
  Future<void> previous() => _step(-1);

  Future<void> _step(int delta) async {
    final surah = state.surah, ayah = state.ayah;
    if (surah == null || ayah == null) return;
    final target = (ayah + delta).clamp(1, _verseCount);
    if (target == ayah) return;
    state.singleVerse
        ? await playVerse(surah, target, verseCount: _verseCount)
        : await playFrom(surah, target, verseCount: _verseCount);
  }

  Future<void> setLoop(RecitationLoop loop) async {
    state = state.copyWith(loop: loop);
    await _player?.setLoop(loop);
  }

  Future<void> setSpeed(double speed) async {
    await ref.read(recitationPreferencesProvider.notifier).update((p) => p.copyWith(speed: speed));
    await _player?.setSpeed(speed);
  }

  /// Switches reciter; an active session resumes at the same verse.
  Future<void> setReciter(String id) async {
    await ref.read(recitationPreferencesProvider.notifier).update((p) => p.copyWith(reciterId: id));
    final surah = state.surah, ayah = state.ayah;
    if (surah != null && ayah != null) {
      await _load(surah, ayah, _verseCount, single: state.singleVerse);
    }
  }

  /// Stops the session if it belongs to [surah] (used when a reader closes).
  Future<void> stopIfSurah(int surah) async {
    if (ref.mounted && state.surah == surah) await stop();
  }

  Future<void> stop() async {
    await _player?.stop();
    if (ref.mounted) state = QuranAudioState(loop: state.loop);
  }
}

final quranAudioProvider = NotifierProvider<QuranAudioController, QuranAudioState>(QuranAudioController.new);
