import 'dart:io';

import 'package:hidayah/core/services/preferences_service.dart';
import 'package:hidayah/features/recitation/data/recitation_repository.dart';
import 'package:hidayah/features/recitation/domain/recitation_player.dart';
import 'package:hidayah/features/recitation/domain/reciter.dart';
import 'package:hidayah/features/recitation/presentation/controllers/recitation_providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../helpers/test_app.dart';

void main() {
  late Directory dir;
  late ProviderContainer container;
  late List<FakeRecitationPlayer> players;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    dir = Directory.systemTemp.createTempSync('recitation_test');
    players = [];
    container = ProviderContainer(overrides: [
      sharedPreferencesProvider.overrideWithValue(await SharedPreferences.getInstance()),
      appSupportDirectoryProvider.overrideWithValue(dir),
      recitationPlayerFactoryProvider.overrideWithValue(() {
        final p = FakeRecitationPlayer();
        players.add(p);
        return p;
      }),
    ]);
    container.listen(quranAudioProvider, (_, _) {});
  });

  tearDown(() {
    container.dispose();
    dir.deleteSync(recursive: true);
  });

  QuranAudioController audio() => container.read(quranAudioProvider.notifier);
  QuranAudioState state() => container.read(quranAudioProvider);
  Future<void> settle() => Future<void>.delayed(Duration.zero);

  test('continuous session loads the whole surah and follows the playlist', () async {
    await audio().playFrom(1, 3, verseCount: 7);
    final p = players.single;
    expect(p.loaded, hasLength(7));
    expect(p.loaded.first, 'https://everyayah.com/data/Alafasy_128kbps/001001.mp3');
    expect(p.loaded.last, endsWith('/001007.mp3'));
    expect(state().ayah, 3);
    expect(state().isPlaying, isTrue);

    p.advanceTo(4); // playlist index 4 = verse 5
    await settle();
    expect(state().ayah, 5);

    await audio().next();
    expect(p.calls.last, 'playFrom:5');
    await settle();
    expect(state().ayah, 6);
  });

  test('single-verse session (Finger Reading "recite")', () async {
    await audio().playVerse(2, 255, verseCount: 286);
    final p = players.single;
    expect(p.loaded, ['https://everyayah.com/data/Alafasy_128kbps/002255.mp3']);
    expect(state().ayah, 255);
    expect(state().singleVerse, isTrue);

    await audio().next();
    expect(p.loaded, ['https://everyayah.com/data/Alafasy_128kbps/002256.mp3']);
    expect(state().ayah, 256);
  });

  test('repeat, speed and reciter changes', () async {
    await audio().playFrom(112, 1, verseCount: 4);
    final p = players.single;
    await audio().setLoop(RecitationLoop.verse);
    expect(p.calls, contains('loop:verse'));
    await audio().setSpeed(1.25);
    expect(p.calls, contains('speed:1.25'));
    expect(container.read(recitationPreferencesProvider).speed, 1.25);

    await audio().setReciter('husary');
    expect(p.loaded.first, 'https://everyayah.com/data/Husary_128kbps/112001.mp3');
    expect(p.calls.where((c) => c == 'loop:verse'), hasLength(2), reason: 'repeat survives reload');
  });

  test('downloaded verses play from the device', () {
    final repo = RecitationRepository(dir);
    final r = reciterById('alafasy');
    final f = repo.localFile(r, 1, 2)..createSync(recursive: true);
    f.writeAsBytesSync(List.filled(16, 0));

    expect(repo.track(r, 1, 2), isA<FileTrack>());
    expect(repo.track(r, 1, 3), isA<UrlTrack>());
    expect(repo.downloadedCount(r, 1, 7), 1);
    expect(repo.isSurahDownloaded(r, 1, 7), isFalse);
    expect(repo.downloadedBytes(), 16);
    repo.deleteSurah(r, 1, 7);
    expect(repo.downloadedCount(r, 1, 7), 0);
  });

  test('stop ends the session; stopIfSurah ignores other surahs', () async {
    await audio().playFrom(1, 1, verseCount: 7);
    await audio().stopIfSurah(2);
    expect(state().isActive, isTrue);
    await audio().stopIfSurah(1);
    expect(state().isActive, isFalse);
  });
}
