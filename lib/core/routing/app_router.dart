import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../features/arabic_coach/presentation/coach_screens.dart';
import '../../features/bayan/presentation/bayan_screens.dart';
import '../../features/bookmarks/presentation/screens/bookmarks_screen.dart';
import '../../features/bookmarks/presentation/screens/collection_screen.dart';
import '../../features/dua_diary/presentation/screens/dua_diary_screen.dart';
import '../../features/hadith/presentation/screens/hadith_screens.dart';
import '../../features/home/presentation/screens/home_screen.dart';
import '../../features/learning/domain/learning_content.dart';
import '../../features/notes/presentation/screens/notes_screen.dart';
import '../../features/prayer_times/presentation/screens/location_setup.dart';
import '../../features/prayer_times/presentation/screens/monthly_timetable_screen.dart';
import '../../features/prayer_times/presentation/screens/prayer_settings_screen.dart';
import '../../features/prayer_times/presentation/screens/prayer_times_screen.dart';
import '../../features/qibla/presentation/screens/qibla_screen.dart';
import '../../features/reminders/presentation/screens/reminders_screen.dart';
import '../../features/onboarding/presentation/controllers/onboarding_status_controller.dart';
import '../../features/onboarding/presentation/screens/onboarding_screen.dart';
import '../../features/quran/presentation/screens/quran_index_screen.dart';
import '../../features/quran/presentation/screens/quran_reader_screen.dart';
import '../../features/quran/presentation/screens/search_screen.dart';
import '../../features/tajweed/presentation/tajweed_screens.dart';
import '../../features/settings/presentation/screens/about_screen.dart';
import '../../features/settings/presentation/screens/settings_screen.dart';

abstract final class Routes {
  static const home = '/';
  static const onboarding = '/welcome';
  static const settings = '/settings';
  static const about = '/settings/about';

  /// Opens the introduction again from Settings without resetting it.
  static const onboardingReplay = '/welcome?replay=1';

  static const quran = '/quran';
  static const search = '/search';
  static const bookmarks = '/bookmarks';

  static String reader(int surah, {int? ayah, bool highlight = false}) {
    final query = [if (ayah != null) 'ayah=$ayah', if (highlight) 'highlight=1'].join('&');
    return '/quran/$surah${query.isEmpty ? '' : '?$query'}';
  }

  static String collection(int id) => '/bookmarks/$id';

  static const prayer = '/prayer';
  static const prayerSettings = '/prayer/settings';
  static const prayerLocation = '/prayer/location';
  static const prayerMonth = '/prayer/month';
  static const qibla = '/qibla';
  static const reminders = '/reminders';
  static const duas = '/duas';
  static const duaNew = '/duas/new';
  static String duaEdit(int id) => '/duas/$id';
  static const notes = '/notes';
  static const noteNew = '/notes/new';
  static String noteEdit(int id) => '/notes/$id';

  static const hadith = '/hadith';
  static const hadithSaved = '/hadith/saved';
  static String hadithSearch({String? query, String? collection}) {
    final q = [
      if (query != null) 'q=${Uri.encodeQueryComponent(query)}',
      if (collection != null) 'c=$collection',
    ].join('&');
    return '/hadith/search${q.isEmpty ? '' : '?$q'}';
  }

  static String hadithCollection(String id) => '/hadith/c/$id';
  static String hadithBook(String collection, int book, {String? focus}) =>
      '/hadith/c/$collection/$book${focus == null ? '' : '?h=${Uri.encodeQueryComponent(focus)}'}';

  static const tajweed = '/tajweed';
  static String tajweedLesson(String id) => '/tajweed/lesson/$id';
  static String tajweedPractice({String? lesson}) => '/tajweed/practice${lesson == null ? '' : '?lesson=$lesson'}';

  static const coach = '/coach';
  static const coachAlphabet = '/coach/alphabet';
  static const coachHarakat = '/coach/harakat';
  static const coachJoining = '/coach/joining';
  static String coachReading(String level) => '/coach/reading/$level';
  static String coachReadingExercise(String id) => '/coach/exercise/$id';
  static String coachVocabulary(String level) => '/coach/vocabulary/$level';
  static String coachQuiz(String kind, {String? level}) => '/coach/quiz/$kind${level == null ? '' : '?level=$level'}';

  static const bayan = '/bayan';
  static String bayanTopic(String id) => '/bayan/topic/$id';
  static String bayanNew({String? topic}) => '/bayan/new${topic == null ? '' : '?topic=$topic'}';
  static String bayanEdit(int id) => '/bayan/item/$id';
}

LearningLevel _level(String? s) =>
    LearningLevel.values.where((l) => l.name == s).firstOrNull ?? LearningLevel.beginner;

final appRouterProvider = Provider<GoRouter>((ref) {
  // Bridge Riverpod -> Listenable so go_router re-runs the redirect when the
  // onboarding flag changes.
  final completed = ValueNotifier<bool>(ref.read(onboardingCompletedProvider));
  ref.listen<bool>(onboardingCompletedProvider, (_, next) => completed.value = next);
  ref.onDispose(completed.dispose);

  final router = GoRouter(
    initialLocation: Routes.home,
    refreshListenable: completed,
    redirect: (context, state) {
      final atOnboarding = state.matchedLocation == Routes.onboarding;
      if (!completed.value && !atOnboarding) return Routes.onboarding;
      return null;
    },
    routes: [
      GoRoute(
        path: Routes.home,
        builder: (context, state) => const HomeScreen(),
        routes: [
          GoRoute(
            path: 'settings',
            builder: (context, state) => const SettingsScreen(),
            routes: [
              GoRoute(path: 'about', builder: (context, state) => const AboutScreen()),
            ],
          ),
        ],
      ),
      GoRoute(
        path: Routes.quran,
        builder: (context, state) => const QuranIndexScreen(),
        routes: [
          GoRoute(
            path: ':surah',
            redirect: (context, state) {
              final n = int.tryParse(state.pathParameters['surah'] ?? '');
              return n == null || n < 1 || n > 114 ? Routes.quran : null;
            },
            builder: (context, state) => QuranReaderScreen(
              // Keyed so moving to another surah builds a fresh reader.
              key: ValueKey('reader-${state.pathParameters['surah']}'),
              surah: int.parse(state.pathParameters['surah']!),
              initialAyah: int.tryParse(state.uri.queryParameters['ayah'] ?? ''),
              highlight: state.uri.queryParameters['highlight'] == '1',
            ),
          ),
        ],
      ),
      GoRoute(
        path: Routes.search,
        builder: (context, state) => SearchScreen(initialQuery: state.uri.queryParameters['q']),
      ),
      GoRoute(
        path: Routes.bookmarks,
        builder: (context, state) => const BookmarksScreen(),
        routes: [
          GoRoute(
            path: ':id',
            builder: (context, state) =>
                CollectionScreen(collectionId: int.tryParse(state.pathParameters['id'] ?? '') ?? -1),
          ),
        ],
      ),
      GoRoute(
        path: Routes.prayer,
        builder: (context, state) => const PrayerTimesScreen(),
        routes: [
          GoRoute(path: 'settings', builder: (context, state) => const PrayerSettingsScreen()),
          GoRoute(path: 'location', builder: (context, state) => const LocationPickerScreen()),
          GoRoute(path: 'month', builder: (context, state) => const MonthlyTimetableScreen()),
        ],
      ),
      GoRoute(path: Routes.qibla, builder: (context, state) => const QiblaScreen()),
      GoRoute(path: Routes.reminders, builder: (context, state) => const RemindersScreen()),
      GoRoute(
        path: Routes.duas,
        builder: (context, state) => const DuaDiaryScreen(),
        routes: [
          GoRoute(path: 'new', builder: (context, state) => const DuaEditorScreen()),
          GoRoute(
            path: ':id',
            builder: (context, state) => DuaEditorScreen(id: int.tryParse(state.pathParameters['id'] ?? '') ?? -1),
          ),
        ],
      ),
      GoRoute(
        path: Routes.notes,
        builder: (context, state) => const NotesScreen(),
        routes: [
          GoRoute(path: 'new', builder: (context, state) => const NoteEditorScreen()),
          GoRoute(
            path: ':id',
            builder: (context, state) => NoteEditorScreen(id: int.tryParse(state.pathParameters['id'] ?? '') ?? -1),
          ),
        ],
      ),
      GoRoute(
        path: Routes.hadith,
        builder: (context, state) => const HadithHomeScreen(),
        routes: [
          GoRoute(path: 'saved', builder: (context, state) => const SavedHadithScreen()),
          GoRoute(
            path: 'search',
            builder: (context, state) => HadithSearchScreen(
              initialQuery: state.uri.queryParameters['q'],
              collection: state.uri.queryParameters['c'],
            ),
          ),
          GoRoute(
            path: 'c/:collection',
            builder: (context, state) => HadithBooksScreen(collection: state.pathParameters['collection']!),
            routes: [
              GoRoute(
                path: ':book',
                builder: (context, state) => HadithBookScreen(
                  key: ValueKey('hadith-${state.pathParameters['collection']}-${state.pathParameters['book']}-${state.uri.queryParameters['h']}'),
                  collection: state.pathParameters['collection']!,
                  book: int.tryParse(state.pathParameters['book'] ?? '') ?? -1,
                  focusKey: state.uri.queryParameters['h'],
                ),
              ),
            ],
          ),
        ],
      ),
      GoRoute(
        path: Routes.tajweed,
        builder: (context, state) => const TajweedHomeScreen(),
        routes: [
          GoRoute(
            path: 'lesson/:id',
            builder: (context, state) => TajweedLessonScreen(lessonId: state.pathParameters['id']!),
          ),
          GoRoute(
            path: 'practice',
            builder: (context, state) => TajweedPracticeScreen(lessonId: state.uri.queryParameters['lesson']),
          ),
        ],
      ),
      GoRoute(
        path: Routes.coach,
        builder: (context, state) => const ArabicCoachScreen(),
        routes: [
          GoRoute(path: 'alphabet', builder: (context, state) => const AlphabetScreen()),
          GoRoute(path: 'harakat', builder: (context, state) => const HarakatScreen()),
          GoRoute(path: 'joining', builder: (context, state) => const JoiningScreen()),
          GoRoute(
            path: 'reading/:level',
            builder: (context, state) => ReadingExercisesScreen(level: _level(state.pathParameters['level'])),
          ),
          GoRoute(
            path: 'exercise/:id',
            builder: (context, state) => ReadingExerciseScreen(exerciseId: state.pathParameters['id']!),
          ),
          GoRoute(
            path: 'vocabulary/:level',
            builder: (context, state) => VocabularyScreen(level: _level(state.pathParameters['level'])),
          ),
          GoRoute(
            path: 'quiz/:kind',
            builder: (context, state) => CoachQuizScreen(
              kind: state.pathParameters['kind']!,
              level: _level(state.uri.queryParameters['level']),
            ),
          ),
        ],
      ),
      GoRoute(
        path: Routes.bayan,
        builder: (context, state) => const BayanHomeScreen(),
        routes: [
          GoRoute(path: 'topic/:id', builder: (context, state) => BayanTopicScreen(topicId: state.pathParameters['id']!)),
          GoRoute(path: 'new', builder: (context, state) => BayanItemEditorScreen(topic: state.uri.queryParameters['topic'])),
          GoRoute(
            path: 'item/:id',
            builder: (context, state) => BayanItemEditorScreen(id: int.tryParse(state.pathParameters['id'] ?? '') ?? -1),
          ),
        ],
      ),
      GoRoute(
        path: Routes.onboarding,
        builder: (context, state) => OnboardingScreen(
          isReplay: state.uri.queryParameters['replay'] == '1',
        ),
      ),
    ],
  );
  ref.onDispose(router.dispose);
  return router;
});
