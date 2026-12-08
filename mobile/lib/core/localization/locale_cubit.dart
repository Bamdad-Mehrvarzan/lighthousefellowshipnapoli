import 'dart:ui' as ui;

import 'package:flutter_bloc/flutter_bloc.dart';

import '../notifications/notification_service.dart';
import '../storage/preferences_service.dart';
import 'supported_languages.dart';

final class LocaleCubit extends Cubit<AppLanguage> {
  LocaleCubit({
    required PreferencesService preferences,
    required this._notifications,
  })  : _preferences = preferences,
        super(_resolveInitialLanguage(preferences));

  final PreferencesService _preferences;
  final NotificationService _notifications;

  static AppLanguage _resolveInitialLanguage(PreferencesService prefs) {
    final saved = prefs.savedLanguageCode;
    if (saved != null && saved.isNotEmpty) {
      return AppLanguage.fromCode(saved);
    }
    final deviceLocale = ui.PlatformDispatcher.instance.locale;
    return AppLanguage.fromCode(deviceLocale.languageCode);
  }

  Future<void> selectLanguage(AppLanguage language) async {
    if (state.code == language.code) return;
    emit(language);
    await _preferences.setLanguageCode(language.code);
    await _notifications.syncLanguageTopic(language.code);
  }
}