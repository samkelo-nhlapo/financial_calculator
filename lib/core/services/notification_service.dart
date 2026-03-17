import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:financial_calculator/features/finance/models/transaction_item.dart';
import 'package:timezone/data/latest.dart' as tz;
import 'package:timezone/timezone.dart' as tz;
import 'package:flutter/foundation.dart';

class NotificationService {
  // Singleton pattern
  static final NotificationService _notificationService =
      NotificationService._internal();

  factory NotificationService() {
    return _notificationService;
  }

  NotificationService._internal();

  final FlutterLocalNotificationsPlugin flutterLocalNotificationsPlugin =
      FlutterLocalNotificationsPlugin();

  // Stable, collision-resistant notification ID derived from a string key.
  static int notificationIdFor(String input) {
    const int fnvOffset = 0x811c9dc5;
    const int fnvPrime = 0x01000193;
    var hash = fnvOffset;
    for (final codeUnit in input.codeUnits) {
      hash ^= codeUnit;
      hash = (hash * fnvPrime) & 0x7fffffff;
    }
    return hash;
  }

  Future<void> init() async {
    tz.initializeTimeZones();

    const AndroidInitializationSettings initializationSettingsAndroid =
        AndroidInitializationSettings('@mipmap/ic_launcher');

    const DarwinInitializationSettings initializationSettingsDarwin =
        DarwinInitializationSettings();

    const InitializationSettings initializationSettings =
        InitializationSettings(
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
  /// [incomeDueDate] The upcoming date the income is expected.
  Future<bool> scheduleIncomeReminder(
    int id,
    tz.TZDateTime incomeDueDate, {
    required IncomeFrequency frequency,
    required int reminderDays,
    required String notificationTitle,
    required String notificationBody,
  }) async {
    final normalizedDueDate = _normalizeDueDate(incomeDueDate);
    final now = tz.TZDateTime.now(normalizedDueDate.location);

    if (frequency == IncomeFrequency.none) {
      final scheduledDate =
          normalizedDueDate.subtract(Duration(days: reminderDays));
      if (!scheduledDate.isAfter(now)) {
        return false;
      }
      return _schedule(
        id: id,
        scheduledDate: scheduledDate,
        frequency: frequency,
        notificationTitle: notificationTitle,
        notificationBody: notificationBody,
      );
    }

    var nextDueDate = normalizedDueDate;
    while (!nextDueDate.isAfter(now)) {
      nextDueDate = _advanceDueDate(nextDueDate, frequency);
    }

    var scheduledDate = nextDueDate.subtract(Duration(days: reminderDays));
    while (!scheduledDate.isAfter(now)) {
      nextDueDate = _advanceDueDate(nextDueDate, frequency);
      scheduledDate = nextDueDate.subtract(Duration(days: reminderDays));
    }

    return _schedule(
      id: id,
      scheduledDate: scheduledDate,
      frequency: frequency,
      notificationTitle: notificationTitle,
      notificationBody: notificationBody,
    );
  }

  Future<bool> _schedule({
    required int id,
    required tz.TZDateTime scheduledDate,
    required IncomeFrequency frequency,
    required String notificationTitle,
    required String notificationBody,
  }) async {
    await requestPermissions();

    await flutterLocalNotificationsPlugin.zonedSchedule(
      id,
      notificationTitle,
      notificationBody,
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
      matchDateTimeComponents: _matchDateTimeComponents(frequency),
    );
    return true;
  }

  Future<void> cancelNotification(int id) async {
    await flutterLocalNotificationsPlugin.cancel(id);
  }

  Future<void> cancelAllNotifications() async {
    await flutterLocalNotificationsPlugin.cancelAll();
  }

  tz.TZDateTime _normalizeDueDate(tz.TZDateTime dueDate) {
    if (dueDate.hour == 0 &&
        dueDate.minute == 0 &&
        dueDate.second == 0 &&
        dueDate.millisecond == 0 &&
        dueDate.microsecond == 0) {
      return tz.TZDateTime(
        dueDate.location,
        dueDate.year,
        dueDate.month,
        dueDate.day,
        9,
      );
    }
    return dueDate;
  }

  tz.TZDateTime _advanceDueDate(
    tz.TZDateTime dueDate,
    IncomeFrequency frequency,
  ) {
    switch (frequency) {
      case IncomeFrequency.daily:
        return dueDate.add(const Duration(days: 1));
      case IncomeFrequency.weekly:
        return dueDate.add(const Duration(days: 7));
      case IncomeFrequency.monthly:
        return tz.TZDateTime(
          dueDate.location,
          dueDate.year,
          dueDate.month + 1,
          dueDate.day,
          dueDate.hour,
          dueDate.minute,
        );
      case IncomeFrequency.none:
        return dueDate;
    }
  }

  DateTimeComponents _matchDateTimeComponents(IncomeFrequency frequency) {
    switch (frequency) {
      case IncomeFrequency.daily:
        return DateTimeComponents.time;
      case IncomeFrequency.weekly:
        return DateTimeComponents.dayOfWeekAndTime;
      case IncomeFrequency.monthly:
        return DateTimeComponents.dayOfMonthAndTime;
      case IncomeFrequency.none:
        return DateTimeComponents.dateAndTime;
    }
  }
}

// --- Callback Functions ---

/// Callback for when a user taps on a notification.
void onDidReceiveNotificationResponse(
    NotificationResponse notificationResponse) async {
  // Handle the tap event here. For example, you could navigate to a specific page.
}
