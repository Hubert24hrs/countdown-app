import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import '../models/countdown_event.dart';
import 'package:flutter/foundation.dart';

class NotificationService {
  static final NotificationService _instance = NotificationService._internal();
  factory NotificationService() => _instance;
  NotificationService._internal();

  final FlutterLocalNotificationsPlugin _notifications = FlutterLocalNotificationsPlugin();
  bool _initialized = false;

  Future<void> initialize() async {
    if (_initialized || kIsWeb) return;

    const androidSettings = AndroidInitializationSettings('@mipmap/ic_launcher');
    const iosSettings = DarwinInitializationSettings(
      requestAlertPermission: true,
      requestBadgePermission: true,
      requestSoundPermission: true,
    );

    const settings = InitializationSettings(
      android: androidSettings,
      iOS: iosSettings,
    );

    await _notifications.initialize(settings);
    _initialized = true;
  }

  Future<void> requestPermissions() async {
    if (kIsWeb) return;
    
    await _notifications
        .resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>()
        ?.requestNotificationsPermission();
    
    await _notifications
        .resolvePlatformSpecificImplementation<IOSFlutterLocalNotificationsPlugin>()
        ?.requestPermissions(alert: true, badge: true, sound: true);
  }

  Future<void> scheduleEventReminder({
    required CountdownEvent event,
    required ReminderType reminderType,
  }) async {
    if (kIsWeb) return;

    DateTime reminderTime;
    String body;

    switch (reminderType) {
      case ReminderType.oneDay:
        reminderTime = event.targetDateTime.subtract(const Duration(days: 1));
        body = '${event.name} is tomorrow!';
        break;
      case ReminderType.oneWeek:
        reminderTime = event.targetDateTime.subtract(const Duration(days: 7));
        body = '${event.name} is in 1 week!';
        break;
      case ReminderType.custom:
        reminderTime = event.targetDateTime.subtract(const Duration(days: 3));
        body = '${event.name} is in 3 days!';
        break;
    }

    if (reminderTime.isBefore(DateTime.now())) return;

    final notificationId = '${event.id}_${reminderType.index}'.hashCode;

    // Use show() with a scheduled delay for simplicity
    // For production, use timezone package with zonedSchedule
    final delay = reminderTime.difference(DateTime.now());
    if (delay.isNegative) return;

    // Schedule using Future.delayed as a simple approach
    // In production, use WorkManager or AlarmManager for reliability
    Future.delayed(delay, () async {
      if (kIsWeb) return;
      await _notifications.show(
        notificationId,
        'Countdown Reminder',
        body,
        const NotificationDetails(
          android: AndroidNotificationDetails(
            'countdown_reminders',
            'Countdown Reminders',
            channelDescription: 'Notifications for upcoming countdown events',
            importance: Importance.high,
            priority: Priority.high,
          ),
          iOS: DarwinNotificationDetails(
            presentAlert: true,
            presentBadge: true,
            presentSound: true,
          ),
        ),
      );
    });
  }

  Future<void> cancelEventReminders(String eventId) async {
    if (kIsWeb) return;
    
    for (var i = 0; i < ReminderType.values.length; i++) {
      final notificationId = '${eventId}_$i'.hashCode;
      await _notifications.cancel(notificationId);
    }
  }

  Future<void> cancelAllNotifications() async {
    if (kIsWeb) return;
    await _notifications.cancelAll();
  }
}



