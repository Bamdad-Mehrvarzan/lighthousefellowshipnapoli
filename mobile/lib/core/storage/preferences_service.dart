import 'package:shared_preferences/shared_preferences.dart';

final class PreferencesService {
  PreferencesService(this._prefs);

  static const _languageCodeKey = 'app_language_code';
  static const _notificationsEnabledKey = 'push_notifications_enabled';
  static const _subscribedTopicKey = 'fcm_subscribed_topic';

  final SharedPreferences _prefs;

  String? get savedLanguageCode => _prefs.getString(_languageCodeKey);

  Future<void> setLanguageCode(String code) async {
    await _prefs.setString(_languageCodeKey, code);
  }

  bool get notificationsEnabled => _prefs.getBool(_notificationsEnabledKey) ?? true;

  Future<void> setNotificationsEnabled(bool enabled) async {
    await _prefs.setBool(_notificationsEnabledKey, enabled);
  }

  String? get subscribedTopic => _prefs.getString(_subscribedTopicKey);

  Future<void> setSubscribedTopic(String? topic) async {
    if (topic == null) {
      await _prefs.remove(_subscribedTopicKey);
    } else {
      await _prefs.setString(_subscribedTopicKey, topic);
    }
  }
}