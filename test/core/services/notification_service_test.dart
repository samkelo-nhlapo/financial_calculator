import 'package:financial_calculator/core/services/notification_service.dart';
import 'package:financial_calculator/features/finance/models/transaction_item.dart';
import 'package:flutter/services.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:timezone/data/latest.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;

const _notificationChannel =
    MethodChannel('dexterous.com/flutter/local_notifications');

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late NotificationService notificationService;
  late tz.Location utc;
  late List<MethodCall> methodCalls;

  setUpAll(() {
    tzdata.initializeTimeZones();
    utc = tz.getLocation('UTC');
  });

  setUp(() {
    AndroidFlutterLocalNotificationsPlugin.registerWith();
    notificationService = NotificationService();
    methodCalls = [];

    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(_notificationChannel, (call) async {
      methodCalls.add(call);
      switch (call.method) {
        case 'initialize':
          return true;
        case 'requestNotificationsPermission':
          return true;
        case 'cancel':
        case 'zonedSchedule':
          return null;
      }
      return null;
    });
  });

  tearDown(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(_notificationChannel, null);
  });

  List<MethodCall> callsNamed(String method) =>
      methodCalls.where((call) => call.method == method).toList();

  Map<String, Object?> argumentsFor(MethodCall call) =>
      Map<String, Object?>.from(call.arguments as Map<Object?, Object?>);

  group('NotificationService monthly scheduling', () {
    test('preserves month-end due date anchors across short months', () {
      final scheduleDates = NotificationService.calculateMonthlyScheduleDates(
        incomeDueDate: tz.TZDateTime(utc, 2026, 1, 31, 9),
        now: tz.TZDateTime(utc, 2026, 1, 1, 8),
        reminderDays: 3,
      );

      expect(
          scheduleDates, hasLength(NotificationService.monthlyReminderHorizon));
      expect(scheduleDates[0], tz.TZDateTime(utc, 2026, 1, 28, 9));
      expect(scheduleDates[1], tz.TZDateTime(utc, 2026, 2, 25, 9));
      expect(scheduleDates[2], tz.TZDateTime(utc, 2026, 3, 28, 9));
      expect(scheduleDates[3], tz.TZDateTime(utc, 2026, 4, 27, 9));
    });

    test('skips past reminder dates and schedules the next valid monthly cycle',
        () {
      final scheduleDates = NotificationService.calculateMonthlyScheduleDates(
        incomeDueDate: tz.TZDateTime(utc, 2026, 1, 31, 9),
        now: tz.TZDateTime(utc, 2026, 1, 29, 10),
        reminderDays: 3,
      );

      expect(scheduleDates.first, tz.TZDateTime(utc, 2026, 2, 25, 9));
    });

    test('uses exact scheduling for non-recurring and monthly reminders', () {
      expect(
        NotificationService.matchDateTimeComponentsFor(IncomeFrequency.none),
        isNull,
      );
      expect(
        NotificationService.matchDateTimeComponentsFor(IncomeFrequency.monthly),
        isNull,
      );
      expect(
        NotificationService.matchDateTimeComponentsFor(IncomeFrequency.daily),
        DateTimeComponents.time,
      );
      expect(
        NotificationService.matchDateTimeComponentsFor(IncomeFrequency.weekly),
        DateTimeComponents.dayOfWeekAndTime,
      );
    });

    test('uses a stable base id for the first monthly occurrence', () {
      const baseId = 12345;

      expect(NotificationService.notificationSeriesId(baseId, 0), baseId);
      expect(
        NotificationService.notificationSeriesId(baseId, 1),
        isNot(baseId),
      );
      expect(
        NotificationService.notificationSeriesId(baseId, 1),
        NotificationService.notificationSeriesId(baseId, 1),
      );
    });

    test('schedules the concrete monthly series ids and trigger dates',
        () async {
      const baseId = 12345;
      final now = tz.TZDateTime.now(utc);
      final dueDate = tz.TZDateTime(utc, now.year + 1, 1, 31, 9);
      final expectedDates = NotificationService.calculateMonthlyScheduleDates(
        incomeDueDate: dueDate,
        now: now,
        reminderDays: 3,
      );

      final scheduled = await notificationService.scheduleIncomeReminder(
        baseId,
        dueDate,
        frequency: IncomeFrequency.monthly,
        reminderDays: 3,
        notificationTitle: 'Upcoming Income',
        notificationBody: 'Income due soon',
      );

      expect(scheduled, isTrue);
      expect(callsNamed('requestNotificationsPermission'), hasLength(1));

      final cancelCalls = callsNamed('cancel');
      expect(
          cancelCalls, hasLength(NotificationService.monthlyReminderHorizon));
      expect(
        cancelCalls.map((call) => argumentsFor(call)['id']),
        [
          baseId,
          for (var i = 1; i < NotificationService.monthlyReminderHorizon; i++)
            NotificationService.notificationSeriesId(baseId, i),
        ],
      );

      final zonedScheduleCalls = callsNamed('zonedSchedule');
      expect(
        zonedScheduleCalls,
        hasLength(NotificationService.monthlyReminderHorizon),
      );

      for (var i = 0; i < zonedScheduleCalls.length; i++) {
        final args = argumentsFor(zonedScheduleCalls[i]);

        expect(args['id'], NotificationService.notificationSeriesId(baseId, i));
        expect(args['title'], 'Upcoming Income');
        expect(args['body'], 'Income due soon');
        expect(
          args['scheduledDateTimeISO8601'],
          expectedDates[i].toIso8601String(),
        );
        expect(args.containsKey('matchDateTimeComponents'), isFalse);
      }
    });

    test('cancelNotification removes the full derived monthly series',
        () async {
      const baseId = 67890;

      await notificationService.cancelNotification(baseId);

      final cancelCalls = callsNamed('cancel');
      expect(
          cancelCalls, hasLength(NotificationService.monthlyReminderHorizon));
      expect(
        cancelCalls.map((call) => argumentsFor(call)['id']),
        [
          baseId,
          for (var i = 1; i < NotificationService.monthlyReminderHorizon; i++)
            NotificationService.notificationSeriesId(baseId, i),
        ],
      );
    });
  });
}
