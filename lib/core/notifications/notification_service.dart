import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

import '../storage/preferences_storage.dart';

@pragma('vm:entry-point')
Future<void> firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  try {
    await Firebase.initializeApp();
  } catch (_) {
    // Native notification display remains managed by the operating system.
  }
}

class NotificationService {
  NotificationService(this._preferences);

  static const _channel = AndroidNotificationChannel(
    'general',
    'General Notifications',
    description: 'General application notifications',
    importance: Importance.high,
  );

  final PreferencesStorage _preferences;
  final FlutterLocalNotificationsPlugin _localNotifications =
      FlutterLocalNotificationsPlugin();
  final StreamController<Map<String, dynamic>> _tapController =
      StreamController.broadcast();
  final StreamController<String> _tokenController =
      StreamController.broadcast();
  final StreamController<void> _foregroundController =
      StreamController.broadcast();
  final List<StreamSubscription<Object?>> _subscriptions = [];
  Map<String, dynamic>? _initialTap;
  bool _available = false;

  Stream<Map<String, dynamic>> get notificationTaps => _tapController.stream;
  Stream<String> get tokenRefreshes => _tokenController.stream;
  Stream<void> get foregroundMessages => _foregroundController.stream;
  bool get isAvailable => _available;

  Future<void> initialize() async {
    if (kIsWeb) {
      return;
    }
    try {
      await Firebase.initializeApp();
      FirebaseMessaging.onBackgroundMessage(firebaseMessagingBackgroundHandler);
      await _initializeLocalNotifications();
      await _requestPermissionOnce();
      await FirebaseMessaging.instance
          .setForegroundNotificationPresentationOptions(
            alert: false,
            badge: true,
            sound: false,
          );
      final initial = await FirebaseMessaging.instance.getInitialMessage();
      if (initial != null) {
        _initialTap = Map<String, dynamic>.from(initial.data);
      }
      _subscriptions.add(
        FirebaseMessaging.onMessage.listen(_onForegroundMessage),
      );
      _subscriptions.add(
        FirebaseMessaging.onMessageOpenedApp.listen((message) {
          _tapController.add(Map<String, dynamic>.from(message.data));
        }),
      );
      _subscriptions.add(
        FirebaseMessaging.instance.onTokenRefresh.listen(_tokenController.add),
      );
      _available = true;
    } catch (error) {
      debugPrint('Push notifications unavailable: $error');
    }
  }

  Future<String?> getToken() async {
    if (!_available) {
      return null;
    }
    try {
      return await FirebaseMessaging.instance.getToken();
    } catch (_) {
      return null;
    }
  }

  String get platform => Platform.isIOS ? 'ios' : 'android';

  Map<String, dynamic>? takeInitialTap() {
    final value = _initialTap;
    _initialTap = null;
    return value;
  }

  Future<void> _requestPermissionOnce() async {
    if (_preferences.notificationPermissionRequested) {
      return;
    }
    await FirebaseMessaging.instance.requestPermission(
      alert: true,
      badge: true,
      sound: true,
      provisional: false,
    );
    await _preferences.setNotificationPermissionRequested();
  }

  Future<void> _initializeLocalNotifications() async {
    const settings = InitializationSettings(
      android: AndroidInitializationSettings('@mipmap/ic_launcher'),
      iOS: DarwinInitializationSettings(),
    );
    await _localNotifications.initialize(
      settings: settings,
      onDidReceiveNotificationResponse: (response) {
        final payload = response.payload;
        if (payload == null) {
          return;
        }
        final decoded = jsonDecode(payload);
        if (decoded is Map) {
          _tapController.add(Map<String, dynamic>.from(decoded));
        }
      },
    );
    await _localNotifications
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >()
        ?.createNotificationChannel(_channel);
  }

  Future<void> _onForegroundMessage(RemoteMessage message) async {
    _foregroundController.add(null);
    final notification = message.notification;
    if (notification == null) {
      return;
    }
    await _localNotifications.show(
      id: message.hashCode,
      title: notification.title,
      body: notification.body,
      notificationDetails: const NotificationDetails(
        android: AndroidNotificationDetails(
          'general',
          'General Notifications',
          importance: Importance.high,
          priority: Priority.high,
        ),
        iOS: DarwinNotificationDetails(),
      ),
      payload: jsonEncode(message.data),
    );
  }

  Future<void> dispose() async {
    for (final subscription in _subscriptions) {
      await subscription.cancel();
    }
    await _tapController.close();
    await _tokenController.close();
    await _foregroundController.close();
  }
}
