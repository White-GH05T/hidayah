import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/repositories/asset_intro_content_repository.dart';
import '../../domain/entities/intro_content.dart';
import '../../domain/repositories/intro_content_repository.dart';
import '../../../recitation/domain/recitation_player.dart';
import '../../../recitation/presentation/controllers/recitation_providers.dart';

final introContentRepositoryProvider = Provider<IntroContentRepository>(
  (ref) => AssetIntroContentRepository(rootBundle),
);

final introContentProvider = FutureProvider<IntroContent>(
  (ref) => ref.watch(introContentRepositoryProvider).load(),
);

/// Recitation of the introduction verses. Auto-disposed so audio stops and
/// the player is released as soon as the introduction is closed.
class IntroRecitationController extends Notifier<RecitationPlaybackState> {
  RecitationPlayer? _player;
  Future<void>? _loading;
  StreamSubscription<RecitationPlaybackState>? _sub;

  @override
  RecitationPlaybackState build() {
    ref.onDispose(() {
      _sub?.cancel();
      _player?.dispose();
    });
    return const RecitationPlaybackState();
  }

  Future<RecitationPlayer> _ensurePlayer() async {
    final existing = _player;
    if (existing != null) {
      await _loading;
      return existing;
    }
    final player = ref.read(recitationPlayerFactoryProvider)();
    _player = player;
    _sub = player.states.listen((s) => state = s);
    final content = await ref.read(introContentProvider.future);
    _loading = player.load([for (final t in content.recitationTracks) AssetTrack(t)]);
    await _loading;
    return player;
  }

  Future<void> toggle() async {
    final player = await _ensurePlayer();
    if (state.isPlaying) {
      await player.pause();
    } else {
      await player.play();
    }
  }

  /// [track] 0 is the Bismillah; verse n is track n.
  Future<void> playTrack(int track) async {
    final player = await _ensurePlayer();
    await player.playFrom(track);
  }

  Future<void> stop() async => _player?.stop();
}

final introRecitationProvider =
    NotifierProvider.autoDispose<IntroRecitationController, RecitationPlaybackState>(
  IntroRecitationController.new,
);
