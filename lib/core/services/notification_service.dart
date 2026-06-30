import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:financial_calculator/features/finance/models/transaction_item.dart';
import 'package:timezone/data/latest.dart' as tz;
import 'package:timezone/timezone.dart' as tz;
import 'package:flutter/foundation.dart';

class NotificationService {
  static const int monthlyReminderHorizon = 6;

  // Singleton pattern
  static final NotificationService _notificationService =
      NotificationService._internal();

  factory NotificationService() {
    return _notificationService;
  }

  NotificationService._internal();

  final FlutterLocalNotificationsPlugin flutterLocalNotificationsPlugin =
      FlutterLocalNotificationsPlugin();
  Future<void>? _initialization;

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

  bool get _supportsNotifications =>
      defaultTargetPlatform == TargetPlatform.android ||
      defaultTargetPlatform == TargetPlatform.iOS ||
      defaultTargetPlatform == TargetPlatform.macOS;

  Future<void> init() => _ensureInitialized();

  Future<void> warmUp() => _ensureInitialized();

  Future<void> _ensureInitialized() {
    if (!_supportsNotifications) {
      return Future.value();
    }

    return _initialization ??= _initializePlugin();
  }

  Future<void> _initializePlugin() async {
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
      settings: initializationSettings,
      onDidReceiveNotificationResponse: onDidReceiveNotificationResponse,
    );
  }

  Future<void> requestPermissions() async {
    if (!_supportsNotifications) {
      return;
    }

    await _ensureInitialized();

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
    if (!_supportsNotifications) {
      return false;
    }

    final normalizedDueDate = _normalizeDueDate(incomeDueDate);
    final now = tz.TZDateTime.now(normalizedDueDate.location);
    await requestPermissions();
    await cancelNotification(id);

    if (frequency == IncomeFrequency.monthly) {
      final scheduleDates = _calculateMonthlyScheduleDates(
        incomeDueDate: normalizedDueDate,
        now: now,
        reminderDays: reminderDays,
      );
      if (scheduleDates.isEmpty) {
        return false;
      }

      for (var i = 0; i < scheduleDates.length; i++) {
        await _schedule(
          id: _notificationSeriesId(id, i),
          scheduledDate: scheduleDates[i],
          notificationTitle: notificationTitle,
          notificationBody: notificationBody,
          matchDateTimeComponents: null,
        );
      }
      return true;
    }

    if (frequency == IncomeFrequency.none) {
      final scheduledDate =
          normalizedDueDate.subtract(Duration(days: reminderDays));
      if (!scheduledDate.isAfter(now)) {
        return false;
      }
      return _schedule(
        id: id,
        scheduledDate: scheduledDate,
        notificationTitle: notificationTitle,
        notificationBody: notificationBody,
        matchDateTimeComponents: null,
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
      notificationTitle: notificationTitle,
      notificationBody: notificationBody,
      matchDateTimeComponents: _matchDateTimeComponents(frequency),
    );
  }

  Future<bool> _schedule({
    required int id,
    required tz.TZDateTime scheduledDate,
    required String notificationTitle,
    required String notificationBody,
    required DateTimeComponents? matchDateTimeComponents,
  }) async {
    await _ensureInitialized();

    await flutterLocalNotificationsPlugin.zonedSchedule(
      id: id,
      title: notificationTitle,
      body: notificationBody,
      scheduledDate: scheduledDate, // Calculated schedule date
      notificationDetails: const NotificationDetails(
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
      matchDateTimeComponents: matchDateTimeComponents,
    );
    return true;
  }

  Future<void> cancelNotification(int id) async {
    if (!_supportsNotifications) {
      return;
    }

    await _ensureInitialized();
    await flutterLocalNotificationsPlugin.cancel(id: id);
    for (var i = 1; i < monthlyReminderHorizon; i++) {
      await flutterLocalNotificationsPlugin.cancel(
        id: _notificationSeriesId(id, i),
      );
    }
  }

  Future<void> cancelAllNotifications() async {
    if (!_supportsNotifications) {
      return;
    }

    await _ensureInitialized();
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
        return _advanceMonthlyDueDate(
          dueDate,
          anchorDay: dueDate.day,
        );
      case IncomeFrequency.none:
        return dueDate;
    }
  }

  static List<tz.TZDateTime> _calculateMonthlyScheduleDates({
    required tz.TZDateTime incomeDueDate,
    required tz.TZDateTime now,
    required int reminderDays,
  }) {
    final scheduleDates = <tz.TZDateTime>[];
    final anchorDay = incomeDueDate.day;
    var nextDueDate = incomeDueDate;

    while (scheduleDates.length < monthlyReminderHorizon) {
      final scheduledDate = nextDueDate.subtract(Duration(days: reminderDays));
      if (scheduledDate.isAfter(now)) {
        scheduleDates.add(scheduledDate);
      }
      nextDueDate = _advanceMonthlyDueDate(
        nextDueDate,
        anchorDay: anchorDay,
      );
    }

    return scheduleDates;
  }

  @visibleForTesting
  static List<tz.TZDateTime> calculateMonthlyScheduleDates({
    required tz.TZDateTime incomeDueDate,
    required tz.TZDateTime now,
    required int reminderDays,
  }) {
    return _calculateMonthlyScheduleDates(
      incomeDueDate: incomeDueDate,
      now: now,
      reminderDays: reminderDays,
    );
  }

  static tz.TZDateTime _advanceMonthlyDueDate(
    tz.TZDateTime dueDate, {
    required int anchorDay,
  }) {
    final nextMonth = tz.TZDateTime(
      dueDate.location,
      dueDate.year,
      dueDate.month + 2,
      0,
      dueDate.hour,
      dueDate.minute,
      dueDate.second,
      dueDate.millisecond,
      dueDate.microsecond,
    );
    final clampedDay = anchorDay.clamp(1, nextMonth.day);

    return tz.TZDateTime(
      dueDate.location,
      dueDate.year,
      dueDate.month + 1,
      clampedDay,
      dueDate.hour,
      dueDate.minute,
      dueDate.second,
      dueDate.millisecond,
      dueDate.microsecond,
    );
  }

  @visibleForTesting
  static int notificationSeriesId(int baseId, int occurrenceIndex) {
    return _notificationSeriesId(baseId, occurrenceIndex);
  }

  static int _notificationSeriesId(int baseId, int occurrenceIndex) {
    if (occurrenceIndex == 0) {
      return baseId;
    }
    return notificationIdFor('$baseId-monthly-$occurrenceIndex');
  }

  @visibleForTesting
  static DateTimeComponents? matchDateTimeComponentsFor(
    IncomeFrequency frequency,
  ) {
    return _matchDateTimeComponents(frequency);
  }

  static DateTimeComponents? _matchDateTimeComponents(
    IncomeFrequency frequency,
  ) {
    switch (frequency) {
      case IncomeFrequency.daily:
        return DateTimeComponents.time;
      case IncomeFrequency.weekly:
        return DateTimeComponents.dayOfWeekAndTime;
      case IncomeFrequency.monthly:
        return null;
      case IncomeFrequency.none:
        return null;
    }
  }
}

// --- Callback Functions ---

/// Callback for when a user taps on a notification.
void onDidReceiveNotificationResponse(
    NotificationResponse notificationResponse) async {
  // Handle the tap event here. For example, you could navigate to a specific page.
}
