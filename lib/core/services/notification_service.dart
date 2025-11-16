import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:timezone/data/latest.dart' as tz;
import 'package:timezone/timezone.dart' as tz;
import 'package:flutter/foundation.dart';

class NotificationService {
  // Singleton pattern
  static final NotificationService _notificationService = NotificationService._internal();

  factory NotificationService() {
    return _notificationService;
  }

  NotificationService._internal();

  final FlutterLocalNotificationsPlugin flutterLocalNotificationsPlugin =
  FlutterLocalNotificationsPlugin();

  Future<void> init() async {
    tz.initializeTimeZones();

    const AndroidInitializationSettings initializationSettingsAndroid =
    AndroidInitializationSettings('@mipmap/ic_launcher');

    const DarwinInitializationSettings initializationSettingsDarwin =
    DarwinInitializationSettings();

    const InitializationSettings initializationSettings = InitializationSettings(
      android: initializationSettingsAndroid,
      iOS: initializationSettingsDarwin,
      macOS: initializationSettingsDarwin,
    );

    await flutterLocalNotificationsPlugin.initialize(
      initializationSettings,
      onDidReceiveNotificationResponse: onDidReceiveNotificationResponse,
    );
  }

  Future<void> requestPermissions() async {
    if (defaultTargetPlatform == TargetPlatform.android) {
      final AndroidFlutterLocalNotificationsPlugin? androidImplementation =
      flutterLocalNotificationsPlugin.resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin>();

      await androidImplementation?.requestNotificationsPermission();
    } else if (defaultTargetPlatform == TargetPlatform.iOS ||
        defaultTargetPlatform == TargetPlatform.macOS) {
      await flutterLocalNotificationsPlugin
          .resolvePlatformSpecificImplementation<
          IOSFlutterLocalNotificationsPlugin>()
          ?.requestPermissions(
        alert: true,
        badge: true,
        sound: true,
      );
    }
  }

  /// Schedules a reminder for a recurring income based on the user's saved settings.
  ///
  /// [id] A unique integer for the notification.
  /// [incomeName] The name of the income source.
  /// [incomeDueDate] The upcoming date the income is expected.
  Future<void> scheduleIncomeReminder(
      int id, String incomeName, tz.TZDateTime incomeDueDate) async {
    // --- 1. Read the saved setting from SharedPreferences ---
    final prefs = await SharedPreferences.getInstance();
    // Default to 1 day if no setting is saved yet.
    final reminderDays = prefs.getInt('recurring_income_reminder_days') ?? 1;

    // --- 2. Calculate the actual notification date ---
    final scheduledDate = incomeDueDate.subtract(Duration(days: reminderDays));

    // Ensure we don't schedule a notification for a past date
    if (scheduledDate.isBefore(tz.TZDateTime.now(scheduledDate.location))) {
      return; // Exit if the scheduled time is in the past
    }

    // --- 3. Create a dynamic message ---
    String dueMessage;
    if (reminderDays == 1) {
      dueMessage = 'is due tomorrow.';
    } else {
      dueMessage = 'is due in $reminderDays days.';
    }

    await requestPermissions();

    await flutterLocalNotificationsPlugin.zonedSchedule(
      id,
      'Upcoming Income',
      "Your recurring income '$incomeName' $dueMessage", // Dynamic message
      scheduledDate, // Calculated schedule date
      const NotificationDetails(
        android: AndroidNotificationDetails(
          'income_channel_id',
          'Income Reminders',
          channelDescription: 'Channel for upcoming income payment reminders.',
          importance: Importance.max,
          priority: Priority.high,
          icon: '@mipmap/ic_launcher',
        ),
        iOS: DarwinNotificationDetails(
          presentAlert: true,
          presentBadge: true,
          presentSound: true,
        ),
      ),
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
      matchDateTimeComponents: DateTimeComponents.dateAndTime,
    );
  }

  Future<void> cancelNotification(int id) async {
    await flutterLocalNotificationsPlugin.cancel(id);
  }

  Future<void> cancelAllNotifications() async {
    await flutterLocalNotificationsPlugin.cancelAll();
  }
}

// --- Callback Functions ---

/// Callback for when a user taps on a notification.
void onDidReceiveNotificationResponse(
    NotificationResponse notificationResponse) async {
  // Handle the tap event here. For example, you could navigate to a specific page.
}
