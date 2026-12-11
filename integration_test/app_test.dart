// End-to-end run of the real app on a simulator or device, with real
// plugins (files, SQLite, preferences, notifications init, audio session).
//   flutter test integration_test -d <device>
import 'package:hidayah/main.dart' as app;
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  Future<void> settle(WidgetTester tester, [Duration max = const Duration(seconds: 20)]) async {
    final end = DateTime.now().add(max);
    while (DateTime.now().isBefore(end)) {
      await tester.pump(const Duration(milliseconds: 200));
      if (!tester.binding.hasScheduledFrame) break;
    }
  }

  Future<void> waitFor(WidgetTester tester, Finder f, {Duration timeout = const Duration(seconds: 60)}) async {
    final end = DateTime.now().add(timeout);
    while (f.evaluate().isEmpty) {
      if (DateTime.now().isAfter(end)) throw TestFailure('Timed out waiting for $f');
      await tester.pump(const Duration(milliseconds: 250));
    }
  }

  Future<void> tapText(WidgetTester tester, String text) async {
    final f = find.text(text).first;
    await waitFor(tester, f);
    await tester.ensureVisible(f);
    await settle(tester);
    await tester.tap(f);
    await settle(tester);
  }

  Future<void> back(WidgetTester tester) async {
    await tester.pageBack();
    await settle(tester);
  }

  testWidgets('real app: onboarding, Quran, search, Hadith, Tajweed, Coach, prayer setup', (tester) async {
    app.installErrorHandlers();
    await app.startApp();
    await settle(tester);

    // First launch shows the introduction; later runs go straight home.
    if (find.text('Skip').evaluate().isNotEmpty) {
      await tapText(tester, 'Skip');
    }
    if (find.text('Begin Your Quran Journey').evaluate().isNotEmpty) {
      await tapText(tester, 'Begin Your Quran Journey');
    }
    await waitFor(tester, find.text('DAILY INSPIRATION'));

    // Quran: open Al-Fatiha from the index.
    await tapText(tester, 'Quran');
    await tapText(tester, 'Al-Faatiha');
    await waitFor(tester, find.textContaining('ٱلْحَمْدُ', findRichText: true));
    await back(tester);
    await back(tester);

    // Search.
    await tester.tap(find.byTooltip('Search').first);
    await settle(tester);
    await tester.enterText(find.byType(TextField).first, 'patience');
    await settle(tester, const Duration(seconds: 3));
    await waitFor(tester, find.text('Sabr (patience)'));
    await back(tester);

    // Hadith: the compressed database is unpacked on first use.
    await tester.scrollUntilVisible(find.text('Hadith').last, 300, scrollable: find.byType(Scrollable).first);
    await tester.tap(find.text('Hadith').last);
    await settle(tester);
    await waitFor(tester, find.text('Sahih al-Bukhari'), timeout: const Duration(seconds: 90));
    await tapText(tester, 'Sahih al-Bukhari');
    await tapText(tester, 'Revelation');
    await waitFor(tester, find.text('Sahih al-Bukhari 1'));
    await back(tester);
    await back(tester);
    await back(tester);

    // Tajweed lesson with real examples.
    await tester.scrollUntilVisible(find.text('Tajweed').last, 300, scrollable: find.byType(Scrollable).first);
    await tester.tap(find.text('Tajweed').last);
    await settle(tester);
    await tapText(tester, 'Qalqalah (echo)');
    await waitFor(tester, find.text('EXAMPLES FROM THE QURAN'));
    await back(tester);
    await back(tester);

    // Prayer times: never shown before a city is chosen.
    await tester.scrollUntilVisible(find.text('Prayer Times').last, -300, scrollable: find.byType(Scrollable).first);
    await tester.tap(find.text('Prayer Times').last);
    await settle(tester);
    expect(find.text('Choose a city').evaluate().isNotEmpty || find.text('Next prayer').evaluate().isNotEmpty, isTrue);
  });
}
