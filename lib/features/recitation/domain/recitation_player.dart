import 'package:flutter/foundation.dart';

/// One verse's audio: a bundled asset, a downloaded file, or a stream URL.
@immutable
sealed class AudioTrack {
  const AudioTrack();
}

class AssetTrack extends AudioTrack {
  const AssetTrack(this.path);
  final String path;
}

class FileTrack extends AudioTrack {
  const FileTrack(this.path);
  final String path;
}

class UrlTrack extends AudioTrack {
  const UrlTrack(this.uri);
  final Uri uri;
}

enum RecitationLoop {
  /// Play through once.
  off,

  /// Repeat the current verse (memorisation).
  verse,

  /// Repeat the whole playlist.
  all,
}

@immutable
class RecitationPlaybackState {
  const RecitationPlaybackState({
    this.isReady = false,
    this.isPlaying = false,
    this.isBuffering = false,
    this.currentTrack,
    this.hasCompleted = false,
    this.hasError = false,
  });

  final bool isReady;
  final bool isPlaying;

  /// Waiting for network data while streaming.
  final bool isBuffering;

  /// Index into the playlist passed to [RecitationPlayer.load].
  final int? currentTrack;
  final bool hasCompleted;
  final bool hasError;

  RecitationPlaybackState copyWith({
    bool? isReady,
    bool? isPlaying,
    bool? isBuffering,
    int? currentTrack,
    bool clearTrack = false,
    bool? hasCompleted,
    bool? hasError,
  }) =>
      RecitationPlaybackState(
        isReady: isReady ?? this.isReady,
        isPlaying: isPlaying ?? this.isPlaying,
        isBuffering: isBuffering ?? this.isBuffering,
        currentTrack: clearTrack ? null : currentTrack ?? this.currentTrack,
        hasCompleted: hasCompleted ?? this.hasCompleted,
        hasError: hasError ?? this.hasError,
      );

  @override
  bool operator ==(Object other) =>
      other is RecitationPlaybackState &&
      other.isReady == isReady &&
      other.isPlaying == isPlaying &&
      other.isBuffering == isBuffering &&
      other.currentTrack == currentTrack &&
      other.hasCompleted == hasCompleted &&
      other.hasError == hasError;

  @override
  int get hashCode => Object.hash(isReady, isPlaying, isBuffering, currentTrack, hasCompleted, hasError);
}

/// Plays a verse-by-verse playlist and reports which verse is being recited.
/// Abstracted from the audio plugin so it can be faked in tests.
abstract interface class RecitationPlayer {
  Stream<RecitationPlaybackState> get states;

  Future<void> load(List<AudioTrack> tracks, {int initialIndex = 0});
  Future<void> play();
  Future<void> pause();

  /// Starts playback at [index] in the playlist.
  Future<void> playFrom(int index);
  Future<void> stop();
  Future<void> setSpeed(double speed);
  Future<void> setLoop(RecitationLoop loop);
  Future<void> dispose();
}
