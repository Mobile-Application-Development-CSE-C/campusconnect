import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

class NotificationLogEntry {
  final int id;
  final String title;
  final String message;
  final String payload;
  final String timestamp;
  final bool clicked;

  const NotificationLogEntry({
    required this.id,
    required this.title,
    required this.message,
    required this.payload,
    required this.timestamp,
    this.clicked = false,
  });

  NotificationLogEntry copyWith({bool? clicked}) {
    return NotificationLogEntry(
      id: id,
      title: title,
      message: message,
      payload: payload,
      timestamp: timestamp,
      clicked: clicked ?? this.clicked,
    );
  }
}

class NotificationService {
  NotificationService._internal();

  static final NotificationService instance = NotificationService._internal();

  static const String channelId = 'campus_connect_alerts';
  static const String channelName = 'Campus Connect Alerts';
  static const String channelDescription =
      'High-priority campus notices, exam updates, and reminders';

  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();
  final StreamController<String> _clickController =
      StreamController<String>.broadcast();

  bool _initialized = false;
  int _nextId = 100;

  Stream<String> get onNotificationClick => _clickController.stream;

  Future<void> initialize() async {
    if (_initialized) return;

    const androidInit = AndroidInitializationSettings('@mipmap/ic_launcher');
    const darwinInit = DarwinInitializationSettings(
      requestAlertPermission: false,
      requestBadgePermission: false,
      requestSoundPermission: false,
    );
    const linuxInit = LinuxInitializationSettings(
      defaultActionName: 'Open Notification',
    );
    const windowsInit = WindowsInitializationSettings(
      appName: 'Campus Connect',
      appUserModelId: 'CampusConnect.OnlineCampusManagement',
      guid: 'b9a7c2d1-6f34-4c88-9c52-8e1a442d1001',
    );

    const initSettings = InitializationSettings(
      android: androidInit,
      iOS: darwinInit,
      macOS: darwinInit,
      linux: linuxInit,
      windows: windowsInit,
    );

    try {
      await _plugin.initialize(
        settings: initSettings,
        onDidReceiveNotificationResponse: (NotificationResponse response) {
          final payload = response.payload ?? '';
          _clickController.add(payload);
        },
      );

      if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) {
        final androidPlugin = _plugin.resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>();
        await androidPlugin?.createNotificationChannel(
          const AndroidNotificationChannel(
            channelId,
            channelName,
            description: channelDescription,
            importance: Importance.high,
            playSound: true,
            enableVibration: true,
          ),
        );
      }
    } catch (_) {
      // Allows graceful in-app preview & unit testing in headless environments.
    }

    _initialized = true;
  }

  Future<bool> requestPermission() async {
    await initialize();

    try {
      if (kIsWeb) {
        final webPlugin = _plugin.resolvePlatformSpecificImplementation<
            WebFlutterLocalNotificationsPlugin>();
        final granted = await webPlugin?.requestNotificationsPermission();
        return granted ?? true;
      }

      if (defaultTargetPlatform == TargetPlatform.android) {
        final androidPlugin = _plugin.resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>();
        final granted = await androidPlugin?.requestNotificationsPermission();
        return granted ?? true;
      }

      if (defaultTargetPlatform == TargetPlatform.iOS) {
        final iosPlugin = _plugin.resolvePlatformSpecificImplementation<
            IOSFlutterLocalNotificationsPlugin>();
        final granted = await iosPlugin?.requestPermissions(
          alert: true,
          badge: true,
          sound: true,
        );
        return granted ?? true;
      }
    } catch (_) {
      return true;
    }

    return true;
  }

  Future<NotificationLogEntry> showNotification({
    required String title,
    required String message,
    String payload = 'campus_connect_alert',
  }) async {
    await initialize();
    final id = _nextId++;

    const androidDetails = AndroidNotificationDetails(
      channelId,
      channelName,
      channelDescription: channelDescription,
      importance: Importance.high,
      priority: Priority.high,
      icon: '@mipmap/ic_launcher',
      ticker: 'Campus Connect Notification',
    );

    const darwinDetails = DarwinNotificationDetails(
      presentAlert: true,
      presentBadge: true,
      presentSound: true,
    );

    const linuxDetails = LinuxNotificationDetails();
    const windowsDetails = WindowsNotificationDetails();

    const details = NotificationDetails(
      android: androidDetails,
      iOS: darwinDetails,
      macOS: darwinDetails,
      linux: linuxDetails,
      windows: windowsDetails,
    );

    try {
      await _plugin.show(
        id: id,
        title: title,
        body: message,
        notificationDetails: details,
        payload: '$id|$title|$message|$payload',
      );
    } catch (_) {
      // Fallback safely when browser/test environment blocks OS notification tray.
    }

    final now = DateTime.now();
    final timeStr =
        '${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')}:${now.second.toString().padLeft(2, '0')}';

    return NotificationLogEntry(
      id: id,
      title: title,
      message: message,
      payload: payload,
      timestamp: timeStr,
    );
  }

  void triggerSimulatedTap(NotificationLogEntry entry) {
    _clickController.add(
      '${entry.id}|${entry.title}|${entry.message}|${entry.payload}',
    );
  }
}
