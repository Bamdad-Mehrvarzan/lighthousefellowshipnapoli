import 'dart:async';

import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

import '../config/app_config.dart';
import '../storage/preferences_service.dart';

final class NotificationNavigationEvent {
  const NotificationNavigationEvent({
    required this.targetScreen,
    this.resourceUuid,
  });

  final String targetScreen;
  final String? resourceUuid;
}

final class NotificationService {
  NotificationService({
    required this._config,
    required this._preferences,
  });

  final AppConfig _config;
  final PreferencesService _preferences;
  final FlutterLocalNotificationsPlugin _localNotifications =
      FlutterLocalNotificationsPlugin();
  final StreamController<NotificationNavigationEvent> _navigationController =
      StreamController<NotificationNavigationEvent>.broadcast();

  NotificationNavigationEvent? _pendingNavigationEvent;
  bool _isFirebaseAvailable = false;

  bool get isFirebaseAvailable => _isFirebaseAvailable;
  bool get isEnabled => _preferences.notificationsEnabled;

  Stream<NotificationNavigationEvent> get navigationEvents =>
      _navigationController.stream;

  NotificationNavigationEvent? consumePendingNavigationEvent() {
    final event = _pendingNavigationEvent;
    _pendingNavigationEvent = null;
    return event;
  }

  Future<void> initializeSafe({required String initialLanguageCode}) async {
    await _initLocalNotificationsSafe();

    try {
      if (Firebase.apps.isEmpty) {
        await Firebase.initializeApp();
      }
      _isFirebaseAvailable = true;
    } catch (e) {
      _isFirebaseAvailable = false;
      debugPrint('Firebase Safe Mode: Push notifications disabled ($e)');
      return;
    }

    try {
      final messaging = FirebaseMessaging.instance;

      FirebaseMessaging.onMessage.listen(_handleForegroundMessage);
      FirebaseMessaging.onMessageOpenedApp.listen(_emitNavigationFromMessage);

      final initialMessage = await messaging.getInitialMessage();
      if (initialMessage != null) {
        _emitNavigationFromMessage(initialMessage);
      }

      if (_preferences.notificationsEnabled) {
        await messaging.requestPermission(
          alert: true,
          badge: true,
          sound: true,
        );
        await syncLanguageTopic(initialLanguageCode);
      }
    } catch (e) {
      debugPrint('Firebase Messaging setup skipped: $e');
    }
  }

  Future<void> _initLocalNotificationsSafe() async {
    try {
      const androidSettings = AndroidInitializationSettings('@mipmap/ic_launcher');
      const darwinSettings = DarwinInitializationSettings();
      const settings = InitializationSettings(
        android: androidSettings,
        iOS: darwinSettings,
      );
      await _localNotifications.initialize(settings: settings);
    } catch (e) {
      debugPrint('Local notifications initialization skipped: $e');
    }
  }

  String _topicFor(String languageCode) =>
      '${_config.fcmTopicPrefix}_$languageCode';

  Future<void> syncLanguageTopic(String languageCode) async {
    if (!_isFirebaseAvailable || !_preferences.notificationsEnabled) return;

    final nextTopic = _topicFor(languageCode);
    final previousTopic = _preferences.subscribedTopic;
    if (previousTopic == nextTopic) return;

    try {
      final messaging = FirebaseMessaging.instance;
      if (previousTopic != null && previousTopic.isNotEmpty) {
        await messaging.unsubscribeFromTopic(previousTopic);
      }
      await messaging.subscribeToTopic(nextTopic);
      await _preferences.setSubscribedTopic(nextTopic);
    } catch (e) {
      debugPrint('FCM topic sync failed: $e');
    }
  }

  Future<bool> setNotificationsEnabled({
    required bool enabled,
    required String currentLanguageCode,
  }) async {
    await _preferences.setNotificationsEnabled(enabled);
    if (!_isFirebaseAvailable) return false;

    try {
      final messaging = FirebaseMessaging.instance;
      if (enabled) {
        final settings = await messaging.requestPermission(
          alert: true,
          badge: true,
          sound: true,
        );
        final granted =
            settings.authorizationStatus == AuthorizationStatus.authorized ||
                settings.authorizationStatus == AuthorizationStatus.provisional;
        if (granted) {
          await syncLanguageTopic(currentLanguageCode);
          return true;
        }
        await _preferences.setNotificationsEnabled(false);
        return false;
      } else {
        final previousTopic = _preferences.subscribedTopic;
        if (previousTopic != null && previousTopic.isNotEmpty) {
          await messaging.unsubscribeFromTopic(previousTopic);
        }
        await _preferences.setSubscribedTopic(null);
        return true;
      }
    } catch (e) {
      debugPrint('Toggle notifications failed: $e');
      return false;
    }
  }

  Future<void> _handleForegroundMessage(RemoteMessage message) async {
    final notification = message.notification;
    if (notification == null) return;

    try {
      const details = NotificationDetails(
        android: AndroidNotificationDetails(
          'lighthouse_announcements',
          'Church Announcements',
          importance: Importance.high,
          priority: Priority.high,
        ),
        iOS: DarwinNotificationDetails(),
      );
      await _localNotifications.show(
        id: message.hashCode,
        title: notification.title,
        body: notification.body,
        notificationDetails: details,
      );
    } catch (e) {
      debugPrint('Foreground notification display skipped: $e');
    }
  }

  void _emitNavigationFromMessage(RemoteMessage message) {
    final screen = (message.data['target_screen'] as String?) ?? 'home';
    final uuidRaw = (message.data['target_resource_uuid'] as String?) ?? '';
    final event = NotificationNavigationEvent(
      targetScreen: screen,
      resourceUuid: uuidRaw.isEmpty ? null : uuidRaw,
    );

    if (_navigationController.hasListener) {
      _navigationController.add(event);
    } else {
      _pendingNavigationEvent = event;
    }
  }

  Future<void> dispose() async {
    await _navigationController.close();
  }
}