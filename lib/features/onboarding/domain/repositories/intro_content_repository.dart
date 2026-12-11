import '../entities/intro_content.dart';

abstract interface class IntroContentRepository {
  /// Loads the verified introduction content (offline, bundled).
  Future<IntroContent> load();
}
