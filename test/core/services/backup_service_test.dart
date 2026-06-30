import 'dart:convert';

import 'package:financial_calculator/core/config/app_metadata.dart';
import 'package:financial_calculator/core/models/app_backup.dart';
import 'package:financial_calculator/core/models/backup_preview.dart';
import 'package:financial_calculator/core/models/encrypted_backup_envelope.dart';
import 'package:financial_calculator/core/services/backup_service.dart';
import 'package:financial_calculator/core/services/local_storage_service.dart';
import 'package:financial_calculator/core/services/notification_service.dart';
import 'package:financial_calculator/core/services/theme_service.dart';
import 'package:financial_calculator/features/finance/models/category.dart';
import 'package:financial_calculator/features/finance/models/deleted_item.dart';
import 'package:financial_calculator/features/finance/models/expense_item.dart';
import 'package:financial_calculator/features/finance/models/financial_model.dart';
import 'package:financial_calculator/features/finance/models/monthly_history.dart';
import 'package:financial_calculator/features/finance/models/saving_item.dart';
import 'package:financial_calculator/features/finance/models/transaction_item.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:timezone/data/latest.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;

import '../../test_helpers/mock_services.dart';

class MockNotificationService extends Mock implements NotificationService {}

const _legacySchemaV1BackupJson = '''
{
  "schemaVersion": 1,
  "exportedAt": "2026-03-10T08:00:00.000",
  "appVersion": "1.0.0",
  "settings": {
    "authEnabled": true,
    "recurringIncomeReminderDays": 4,
    "currencyCode": "gbp",
    "themeMode": "light"
  },
  "data": {
    "incomes": [
      {
        "id": "income-1",
        "createdAt": "2026-01-01T09:00:00.000",
        "name": "Salary",
        "amount": 5000.0,
        "icon": 57898,
        "frequency": "monthly",
        "incomeDate": "2026-05-15T09:00:00.000"
      }
    ],
    "expenses": [
      {
        "id": "expense-1",
        "createdAt": "2026-01-02T09:00:00.000",
        "name": "Utilities",
        "icon": 58081,
        "monthlyPayment": 250.0,
        "totalAmount": 0.0,
        "isPayoff": false,
        "paymentFrequency": "monthly"
      }
    ],
    "savings": [
      {
        "id": "saving-1",
        "createdAt": "2026-01-03T09:00:00.000",
        "name": "Holiday",
        "icon": 58728,
        "monthlyContribution": 300.0,
        "type": "general",
        "totalAmount": 0.0,
        "targetDate": null
      }
    ],
    "recentlyDeleted": [
      {
        "item": {
          "id": "deleted-income-1",
          "createdAt": "2025-12-01T09:00:00.000",
          "name": "Old Job",
          "amount": 2000.0,
          "icon": 58631,
          "frequency": "none",
          "incomeDate": null
        },
        "category": "income",
        "createdAt": "2025-12-01T09:00:00.000",
        "deletedAt": "2026-02-01T09:00:00.000"
      }
    ]
  }
}
''';

const _legacySchemaV2BackupJsonMissingMetadataFields = '''
{
  "schemaVersion": 2,
  "metadata": {
    "appName": "",
    "appVersion": "1.0.0",
    "exportedAt": ""
  },
  "settings": {
    "authEnabled": false,
    "recurringIncomeReminderDays": 3,
    "currencyCode": "usd",
    "themeMode": "system"
  },
  "data": {
    "incomes": [],
    "expenses": [],
    "savings": [],
    "deletedItems": []
  }
}
''';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late SharedPreferences sharedPreferences;
  late LocalStorageService localStorageService;
  late ThemeService themeService;
  late FinanceModel financeModel;
  late MockNotificationService notificationService;
  late BackupService backupService;

  setUpAll(() {
    tzdata.initializeTimeZones();
    registerFallbackValue(IncomeFrequency.none);
    registerFallbackValue(tz.TZDateTime.now(tz.local));
  });

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    sharedPreferences = await SharedPreferences.getInstance();
    localStorageService = LocalStorageService(sharedPreferences);
    themeService = ThemeService(sharedPreferences);
    await themeService.loadTheme();
    financeModel = FinanceModel(
      storageService: localStorageService,
      reviewService: getMockAppReviewService(),
    );
    notificationService = MockNotificationService();

    when(() => notificationService.cancelAllNotifications()).thenAnswer(
      (_) async {},
    );
    when(
      () => notificationService.scheduleIncomeReminder(
        any(),
        any(),
        frequency: any(named: 'frequency'),
        reminderDays: any(named: 'reminderDays'),
        notificationTitle: any(named: 'notificationTitle'),
        notificationBody: any(named: 'notificationBody'),
      ),
    ).thenAnswer((_) async => true);

    backupService = BackupService(
      financeModel: financeModel,
      localStorageService: localStorageService,
      themeService: themeService,
      notificationService: notificationService,
    );
  });

  group('BackupService', () {
    test('createBackup captures current finances and settings', () async {
      final recurringIncomeDate = DateTime(2026, 4, 1, 9);
      final now = DateTime.now();
      final activeFinanceMonth = DateTime(now.year, now.month + 1);
      final sealedHistory = MonthlyHistorySnapshot(
        month: DateTime(2026, 2, 1),
        entries: [
          MonthlyHistoryEntry(
            itemId: 'income-1',
            category: MonthlyHistoryCategory.income,
            name: 'Salary',
            icon: Icons.work,
            amount: 5000,
            occursOn: DateTime(2026, 2, 1, 9),
            isRecurring: true,
          ),
        ],
      );
      await localStorageService.setAuthEnabled(true);
      await localStorageService.setRecurringIncomeReminderDays(5);
      await localStorageService.setCurrencyCode('eur');
      await themeService.setTheme(ThemeMode.dark);
      await financeModel.replaceAllData(
        incomes: [
          TransactionItem(
            name: 'Salary',
            amount: 5000,
            icon: Icons.work,
            frequency: IncomeFrequency.monthly,
            incomeDate: recurringIncomeDate,
          ),
        ],
        expenses: [
          ExpenseItem(
            name: 'Rent',
            monthlyPayment: 1500,
            icon: Icons.house,
          ),
        ],
        savings: [
          SavingItem(
            name: 'Emergency Fund',
            monthlyContribution: 750,
            icon: Icons.savings,
          ),
        ],
        deletedItems: [
          DeletedItem(
            item: TransactionItem(
              name: 'Old Job',
              amount: 2000,
              icon: Icons.work_off,
            ),
            category: Category.income,
            deletedAt: DateTime(2025, 12, 1),
          ),
        ],
        monthlyHistorySnapshots: [sealedHistory],
        activeFinanceMonth: activeFinanceMonth,
      );

      final backup = backupService.createBackup();

      expect(backup.schemaVersion, AppBackup.currentSchemaVersion);
      expect(backup.appVersion, isNotEmpty);
      expect(backup.settings.authEnabled, isTrue);
      expect(backup.settings.recurringIncomeReminderDays, 5);
      expect(backup.settings.currencyCode, 'EUR');
      expect(backup.settings.themeMode, ThemeMode.dark);
      expect(backup.incomes.single.name, 'Salary');
      expect(backup.expenses.single.name, 'Rent');
      expect(backup.savings.single.name, 'Emergency Fund');
      expect(backup.deletedItems.single.item.name, 'Old Job');
      expect(
        backup.monthlyHistorySnapshots.map((snapshot) => snapshot.month),
        contains(DateTime(2026, 2, 1)),
      );
      expect(backup.activeFinanceMonth, activeFinanceMonth);
    });

    test('encodeBackup and decodeBackup round-trip plain backup data',
        () async {
      await localStorageService.setCurrencyCode('zar');
      await financeModel.replaceAllData(
        incomes: [
          TransactionItem(
            name: 'Consulting',
            amount: 3200,
            icon: Icons.work,
          ),
        ],
        expenses: const [],
        savings: const [],
        deletedItems: const [],
      );

      final encoded = await backupService.encodeBackup(
        backupService.createBackup(),
      );
      final decoded = await backupService.decodeBackup(encoded);

      expect(decoded.schemaVersion, AppBackup.currentSchemaVersion);
      expect(decoded.settings.currencyCode, 'ZAR');
      expect(decoded.incomes.single.name, 'Consulting');
    });

    test('decodeBackup migrates legacy schema v1 backups to schema v2',
        () async {
      final decoded =
          await backupService.decodeBackup(_legacySchemaV1BackupJson);

      expect(decoded.schemaVersion, AppBackup.currentSchemaVersion);
      expect(decoded.metadata.appName, isNotEmpty);
      expect(decoded.appVersion, '1.0.0');
      expect(decoded.settings.currencyCode, 'GBP');
      expect(decoded.incomes.single.name, 'Salary');
      expect(decoded.deletedItems.single.item.name, 'Old Job');
    });

    test('decodeBackup migrates legacy schema v2 backups to schema v3',
        () async {
      final decoded = await backupService.decodeBackup(
        _legacySchemaV2BackupJsonMissingMetadataFields,
      );

      expect(decoded.schemaVersion, AppBackup.currentSchemaVersion);
      expect(decoded.metadata.appName, AppMetadata.appName);
      expect(decoded.metadata.appVersion, '1.0.0');
      expect(decoded.metadata.exportedAt, isNotNull);
    });

    test('loadBackupPreview reports plain legacy backup details', () async {
      final preview = await backupService.loadBackupPreview(
        _legacySchemaV1BackupJson,
      );

      expect(preview, isA<BackupPreview>());
      expect(preview.isEncrypted, isFalse);
      expect(preview.backup.schemaVersion, AppBackup.currentSchemaVersion);
      expect(preview.activeItemCount, 3);
    });

    test('encodeBackup can encrypt and decode a backup with a passphrase',
        () async {
      await financeModel.replaceAllData(
        incomes: [
          TransactionItem(
            name: 'Salary',
            amount: 5000,
            icon: Icons.work,
          ),
        ],
        expenses: const [],
        savings: const [],
        deletedItems: const [],
      );

      final encoded = await backupService.encodeBackup(
        backupService.createBackup(),
        passphrase: 'correct horse battery staple',
      );
      final decodedJson = Map<String, dynamic>.from(
        json.decode(encoded) as Map,
      );
      final decoded = await backupService.decodeBackup(
        encoded,
        passphrase: 'correct horse battery staple',
      );

      expect(
        EncryptedBackupEnvelope.isEncryptedEnvelopeMap(decodedJson),
        isTrue,
      );
      expect(backupService.isEncryptedBackup(encoded), isTrue);
      expect(decoded.incomes.single.name, 'Salary');
    });

    test('decodeBackup migrates encrypted legacy schema v1 backups', () async {
      final legacyBackup = AppBackup.fromJson(
        Map<String, dynamic>.from(
          json.decode(_legacySchemaV1BackupJson) as Map,
        ),
      );
      final encoded = await backupService.encodeBackup(
        legacyBackup,
        passphrase: 'correct horse battery staple',
      );

      final decoded = await backupService.decodeBackup(
        encoded,
        passphrase: 'correct horse battery staple',
      );

      expect(decoded.schemaVersion, AppBackup.currentSchemaVersion);
      expect(decoded.incomes.single.name, 'Salary');
      expect(decoded.deletedItems.single.item.name, 'Old Job');
    });

    test('loadBackupPreview reports encrypted backups correctly', () async {
      final encoded = await backupService.encodeBackup(
        backupService.createBackup(),
        passphrase: 'correct horse battery staple',
      );

      final preview = await backupService.loadBackupPreview(
        encoded,
        passphrase: 'correct horse battery staple',
      );

      expect(preview.isEncrypted, isTrue);
      expect(preview.backup.schemaVersion, AppBackup.currentSchemaVersion);
    });

    test('decodeBackup requires a passphrase for encrypted backups', () async {
      final encoded = await backupService.encodeBackup(
        backupService.createBackup(),
        passphrase: 'correct horse battery staple',
      );

      await expectLater(
        () => backupService.decodeBackup(encoded),
        throwsA(isA<BackupPassphraseRequiredException>()),
      );
    });

    test('decodeBackup rejects an invalid encrypted backup passphrase',
        () async {
      final encoded = await backupService.encodeBackup(
        backupService.createBackup(),
        passphrase: 'correct horse battery staple',
      );

      await expectLater(
        () => backupService.decodeBackup(
          encoded,
          passphrase: 'wrong passphrase',
        ),
        throwsA(isA<BackupInvalidPassphraseException>()),
      );
    });

    test('decodeBackup rejects unsupported schema versions', () async {
      await expectLater(
        backupService.decodeBackup(
          '''
          {
            "schemaVersion": 99,
            "settings": {},
            "data": {}
          }
          ''',
        ),
        throwsFormatException,
      );
    });

    test('restoreBackupData replaces data, settings, and reminders', () async {
      final restoredIncomeDate = DateTime(2026, 5, 15, 9);
      final backup = AppBackup(
        schemaVersion: AppBackup.currentSchemaVersion,
        metadata: AppBackupMetadata(
          appName: 'Financial Calculator',
          appVersion: '1.0.0',
          exportedAt: DateTime(2026, 3, 10, 8),
        ),
        settings: const AppBackupSettings(
          authEnabled: true,
          recurringIncomeReminderDays: 4,
          currencyCode: 'GBP',
          themeMode: ThemeMode.light,
        ),
        incomes: [
          TransactionItem(
            name: 'Salary',
            amount: 5000,
            icon: Icons.work,
            frequency: IncomeFrequency.monthly,
            incomeDate: restoredIncomeDate,
          ),
        ],
        expenses: [
          ExpenseItem(
            name: 'Utilities',
            monthlyPayment: 250,
            icon: Icons.bolt,
          ),
        ],
        savings: [
          SavingItem(
            name: 'Holiday',
            monthlyContribution: 300,
            icon: Icons.flight_takeoff,
          ),
        ],
        deletedItems: [
          DeletedItem(
            item: ExpenseItem(
              name: 'Old Debt',
              monthlyPayment: 125,
              icon: Icons.credit_card,
            ),
            category: Category.expense,
            deletedAt: DateTime(2026, 2, 1),
          ),
        ],
        monthlyHistorySnapshots: [
          MonthlyHistorySnapshot(
            month: DateTime(2026, 4, 1),
            entries: [
              MonthlyHistoryEntry(
                itemId: 'income-1',
                category: MonthlyHistoryCategory.income,
                name: 'Salary',
                icon: Icons.work,
                amount: 5000,
                occursOn: DateTime(2026, 4, 15, 9),
                isRecurring: true,
              ),
            ],
          ),
        ],
        activeFinanceMonth: DateTime(2026, 6, 1),
      );

      await themeService.setTheme(ThemeMode.dark);
      await localStorageService.setAuthEnabled(false);
      await localStorageService.setRecurringIncomeReminderDays(1);
      await localStorageService.setCurrencyCode('USD');
      await financeModel.replaceAllData(
        incomes: [
          TransactionItem(
            name: 'Old Salary',
            amount: 1000,
            icon: Icons.work_history,
          ),
        ],
        expenses: const [],
        savings: const [],
        deletedItems: const [],
      );

      await backupService.restoreBackupData(backup);

      expect(localStorageService.isAuthEnabled(), isTrue);
      expect(localStorageService.getRecurringIncomeReminderDays(), 4);
      expect(localStorageService.getCurrencyCode(), 'GBP');
      expect(themeService.themeMode, ThemeMode.light);
      expect(financeModel.incomes.single.name, 'Salary');
      expect(financeModel.expenses.single.name, 'Utilities');
      expect(financeModel.savings.single.name, 'Holiday');
      expect(financeModel.deletedItems.single.item.name, 'Old Debt');
      expect(
        financeModel.monthlyHistorySnapshots.map((snapshot) => snapshot.month),
        contains(DateTime(2026, 4, 1)),
      );
      expect(financeModel.activeFinanceMonth, DateTime(2026, 6, 1));
      verify(() => notificationService.cancelAllNotifications()).called(1);
      verify(
        () => notificationService.scheduleIncomeReminder(
          any(),
          any(),
          frequency: IncomeFrequency.monthly,
          reminderDays: 4,
          notificationTitle: any(named: 'notificationTitle'),
          notificationBody: any(named: 'notificationBody'),
        ),
      ).called(1);
    });
  });
}
