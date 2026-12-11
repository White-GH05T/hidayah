import 'dart:async';

import 'package:just_audio/just_audio.dart';

import '../domain/recitation_player.dart';

/// [RecitationPlayer] backed by just_audio. The playlist is gapless, so the
/// verse highlight follows `currentIndex` exactly as each verse starts.
class JustAudioRecitationPlayer implements RecitationPlayer {
  JustAudioRecitationPlayer() : _player = AudioPlayer() {
    _subscriptions.addAll([
      _player.playerStateStream.listen(_onPlayerState, onError: _onError),
      _player.currentIndexStream.listen((index) => _emit(_state.copyWith(currentTrack: index))),
    ]);
  }

  final AudioPlayer _player;
  final _controller = StreamController<RecitationPlaybackState>.broadcast();
  final _subscriptions = <StreamSubscription<Object?>>[];
  var _state = const RecitationPlaybackState();

  @override
  Stream<RecitationPlaybackState> get states => _controller.stream;

  void _emit(RecitationPlaybackState next) {
    if (next == _state || _controller.isClosed) return;
    _state = next;
    _controller.add(next);
  }

  void _onPlayerState(PlayerState s) {
    final completed = s.processingState == ProcessingState.completed;
    _emit(_state.copyWith(
      isReady: s.processingState != ProcessingState.idle && s.processingState != ProcessingState.loading,
      isPlaying: s.playing && !completed,
      isBuffering: s.playing &&
          (s.processingState == ProcessingState.buffering || s.processingState == ProcessingState.loading),
      hasCompleted: completed,
      clearTrack: completed,
    ));
  }

  void _onError(Object error, [StackTrace? _]) => _emit(_state.copyWith(hasError: true, isPlaying: false));

  static AudioSource _source(AudioTrack t) => switch (t) {
        AssetTrack(:final path) => AudioSource.asset(path),
        FileTrack(:final path) => AudioSource.uri(Uri.file(path)),
        UrlTrack(:final uri) => AudioSource.uri(uri),
      };

  @override
  Future<void> load(List<AudioTrack> tracks, {int initialIndex = 0}) async {
    try {
      _emit(_state.copyWith(hasError: false, hasCompleted: false));
      await _player.setAudioSources(
        [for (final t in tracks) _source(t)],
        initialIndex: initialIndex,
        preload: true,
      );
      _emit(_state.copyWith(isReady: true, currentTrack: initialIndex));
    } catch (e) {
      _onError(e);
    }
  }

  @override
  Future<void> play() async {
    if (_state.hasCompleted) await _player.seek(Duration.zero, index: 0);
    _emit(_state.copyWith(hasCompleted: false, hasError: false));
    // just_audio's play() completes when playback stops, so don't await it.
    unawaited(_player.play().catchError(_onError));
  }

  @override
  Future<void> pause() => _player.pause();

  @override
  Future<void> playFrom(int index) async {
    try {
      await _player.seek(Duration.zero, index: index);
      _emit(_state.copyWith(hasCompleted: false, hasError: false, currentTrack: index));
      unawaited(_player.play().catchError(_onError));
    } catch (e) {
      _onError(e);
    }
  }

  @override
  Future<void> stop() async {
    await _player.stop();
    _emit(_state.copyWith(isPlaying: false, isBuffering: false, clearTrack: true));
  }

  @override
  Future<void> setSpeed(double speed) => _player.setSpeed(speed);

  @override
  Future<void> setLoop(RecitationLoop loop) => _player.setLoopMode(switch (loop) {
        RecitationLoop.off => LoopMode.off,
        RecitationLoop.verse => LoopMode.one,
        RecitationLoop.all => LoopMode.all,
      });

  @override
  Future<void> dispose() async {
    for (final s in _subscriptions) {
      await s.cancel();
    }
    await _player.dispose();
    await _controller.close();
  }
}
