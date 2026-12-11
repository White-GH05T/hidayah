import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/services/preferences_service.dart';
import '../../../../core/theme/app_theme.dart';

/// Light / dark / sepia / follow-system appearance, persisted.
class AppearanceController extends Notifier<AppAppearance> {
  @override
  AppAppearance build() {
    final saved = ref.read(preferencesServiceProvider).appearance;
    return AppAppearance.values.firstWhere(
      (a) => a.name == saved,
      orElse: () => AppAppearance.system,
    );
  }

  Future<void> set(AppAppearance value) async {
    state = value;
    await ref.read(preferencesServiceProvider).setAppearance(value.name);
  }
}

final appearanceProvider =
    NotifierProvider<AppearanceController, AppAppearance>(AppearanceController.new);

/// Supported interface languages. `null` follows the device language.
const supportedLanguageCodes = ['en', 'ta', 'ar'];

class LocaleController extends Notifier<Locale?> {
  @override
  Locale? build() {
    final code = ref.read(preferencesServiceProvider).localeCode;
    return code != null && supportedLanguageCodes.contains(code) ? Locale(code) : null;
  }

  Future<void> set(Locale? locale) async {
    state = locale;
    await ref.read(preferencesServiceProvider).setLocaleCode(locale?.languageCode);
  }
}

final localeProvider = NotifierProvider<LocaleController, Locale?>(LocaleController.new);
