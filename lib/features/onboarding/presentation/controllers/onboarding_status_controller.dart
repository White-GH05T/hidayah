import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/services/preferences_service.dart';

/// Whether the first-launch introduction has been completed. The router
/// listens to this to decide between the introduction and the dashboard.
class OnboardingStatusController extends Notifier<bool> {
  @override
  bool build() => ref.read(preferencesServiceProvider).onboardingCompleted;

  Future<void> complete() async {
    await ref.read(preferencesServiceProvider).setOnboardingCompleted(true);
    state = true;
  }
}

final onboardingCompletedProvider =
    NotifierProvider<OnboardingStatusController, bool>(OnboardingStatusController.new);
