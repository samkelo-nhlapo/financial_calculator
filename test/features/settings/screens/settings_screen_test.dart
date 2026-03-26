import 'package:financial_calculator/core/models/app_backup.dart';
import 'package:financial_calculator/core/models/backup_preview.dart';
import 'package:financial_calculator/core/services/auth_service.dart';
import 'package:financial_calculator/core/services/backup_service.dart';
import 'package:financial_calculator/core/services/local_storage_service.dart';
import 'package:financial_calculator/core/services/theme_service.dart';
import 'package:financial_calculator/features/finance/models/category.dart';
import 'package:financial_calculator/features/finance/models/deleted_item.dart';
import 'package:financial_calculator/features/finance/models/expense_item.dart';
import 'package:financial_calculator/features/finance/models/saving_item.dart';
import 'package:financial_calculator/features/finance/models/transaction_item.dart';
import 'package:financial_calculator/features/settings/screens/settings_screen.dart';
import 'package:financial_calculator/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

class MockAuthService extends Mock implements AuthService {}

class MockBackupService extends Mock implements BackupService {}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late SharedPreferences sharedPreferences;
  late LocalStorageService localStorageService;
  late ThemeService themeService;
  late MockAuthService authService;
  late MockBackupService backupService;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    sharedPreferences = await SharedPreferences.getInstance();
    localStorageService = LocalStorageService(sharedPreferences);
    themeService = ThemeService(sharedPreferences);
    await themeService.loadTheme();
    authService = MockAuthService();
    backupService = MockBackupService();

    when(() => authService.canAuthenticate()).thenAnswer((_) async => false);
    when(() => backupService.passphraseMinLength).thenReturn(8);
  });

  Future<void> pumpSettingsScreen(WidgetTester tester) async {
    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider<ThemeService>.value(value: themeService),
          ChangeNotifierProvider<LocalStorageService>.value(
            value: localStorageService,
          ),
          Provider<AuthService>.value(value: authService),
          Provider<BackupService>.value(value: backupService),
        ],
        child: MaterialApp(
          theme: ThemeData.light(),
          darkTheme: ThemeData.dark(),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: const SettingsScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  Future<void> scrollToRestoreBackup(WidgetTester tester) async {
    final restoreFinder = find.text('Restore Backup');
    await tester.ensureVisible(restoreFinder);
    await tester.pumpAndSettle();
  }

  Future<void> scrollToExportBackup(WidgetTester tester) async {
    final exportFinder = find.text('Export Backup');
    await tester.ensureVisible(exportFinder);
    await tester.pumpAndSettle();
  }

  BackupPreview buildPreview({required bool encrypted}) {
    return BackupPreview(
      isEncrypted: encrypted,
      backup: AppBackup(
        schemaVersion: AppBackup.currentSchemaVersion,
        metadata: AppBackupMetadata(
          appName: 'Financial Calculator',
          appVersion: '1.0.0',
          exportedAt: DateTime(2026, 3, 10, 8, 30),
        ),
        settings: const AppBackupSettings(
          authEnabled: true,
          recurringIncomeReminderDays: 4,
          currencyCode: 'EUR',
          themeMode: ThemeMode.light,
        ),
        incomes: [
          TransactionItem(
            name: 'Salary',
            amount: 5000,
            icon: Icons.work,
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
            name: 'Holiday',
            monthlyContribution: 300,
            icon: Icons.savings,
          ),
        ],
        deletedItems: [
          DeletedItem(
            item: TransactionItem(
              name: 'Old Job',
              amount: 1000,
              icon: Icons.work_off,
            ),
            category: Category.income,
            deletedAt: DateTime(2026, 2, 1),
          ),
        ],
        monthlyHistorySnapshots: const [],
      ),
    );
  }

  group('SettingsScreen backup flows', () {
    testWidgets(
      'export backup validates passphrase confirmation and exports encrypted backup',
      (tester) async {
        when(
          () => backupService.exportBackup(passphrase: 'secure-pass'),
        ).thenAnswer((_) async => true);

        await pumpSettingsScreen(tester);

        await scrollToExportBackup(tester);
        await tester.tap(find.text('Export Backup'));
        await tester.pumpAndSettle();

        expect(find.text('Protect Backup'), findsOneWidget);

        await tester.enterText(find.byType(TextField).at(0), 'secure-pass');
        await tester.enterText(find.byType(TextField).at(1), 'mismatch');
        await tester.tap(find.text('Continue'));
        await tester.pumpAndSettle();

        expect(find.text('Passphrases do not match.'), findsOneWidget);
        verifyNever(() => backupService.exportBackup(passphrase: 'secure-pass'));

        await tester.enterText(find.byType(TextField).at(1), 'secure-pass');
        await tester.tap(find.text('Continue'));
        await tester.pumpAndSettle();

        verify(() => backupService.exportBackup(passphrase: 'secure-pass'))
            .called(1);
        expect(find.text('Encrypted backup file created.'), findsOneWidget);
      },
    );

    testWidgets(
      'export backup allows empty passphrase for plain backup',
      (tester) async {
        when(
          () => backupService.exportBackup(passphrase: null),
        ).thenAnswer((_) async => true);

        await pumpSettingsScreen(tester);

        await scrollToExportBackup(tester);
        await tester.tap(find.text('Export Backup'));
        await tester.pumpAndSettle();

        await tester.tap(find.text('Continue'));
        await tester.pumpAndSettle();

        verify(() => backupService.exportBackup(passphrase: null)).called(1);
        expect(find.text('Backup file created.'), findsOneWidget);
      },
    );

    testWidgets(
      'export backup rejects passphrases shorter than minimum length',
      (tester) async {
        await pumpSettingsScreen(tester);

        await scrollToExportBackup(tester);
        await tester.tap(find.text('Export Backup'));
        await tester.pumpAndSettle();

        await tester.enterText(find.byType(TextField).at(0), 'short');
        await tester.enterText(find.byType(TextField).at(1), 'short');
        await tester.tap(find.text('Continue'));
        await tester.pumpAndSettle();

        expect(
          find.text('Passphrase must be at least 8 characters.'),
          findsOneWidget,
        );
        verifyNever(
          () => backupService.exportBackup(
            passphrase: any(named: 'passphrase'),
          ),
        );
      },
    );

    testWidgets(
      'restore backup shows encrypted preview and restores after confirmation',
      (tester) async {
        const rawBackup = 'encrypted-backup';
        final preview = buildPreview(encrypted: true);

        when(() => backupService.pickBackupContents()).thenAnswer(
          (_) async => rawBackup,
        );
        when(() => backupService.isEncryptedBackup(rawBackup)).thenReturn(true);
        when(
          () => backupService.loadBackupPreview(
            rawBackup,
            passphrase: 'secret-pass',
          ),
        ).thenAnswer((_) async => preview);
        when(
          () => backupService.restoreBackupData(preview.backup),
        ).thenAnswer((_) async {});

        await pumpSettingsScreen(tester);

        await scrollToRestoreBackup(tester);
        await tester.tap(find.text('Restore Backup'));
        await tester.pumpAndSettle();

        expect(find.text('Encrypted Backup'), findsOneWidget);

        await tester.enterText(find.byType(TextField).first, 'secret-pass');
        await tester.tap(find.text('Continue'));
        await tester.pumpAndSettle();

        expect(find.text('Preview Backup'), findsOneWidget);
        expect(find.text('Encrypted'), findsOneWidget);
        expect(find.text('Euro (EUR)'), findsOneWidget);
        expect(find.text('Restore Now'), findsOneWidget);

        await tester.tap(find.text('Restore Now'));
        await tester.pumpAndSettle();

        verify(() => backupService.restoreBackupData(preview.backup)).called(1);
        expect(find.text('Preview Backup'), findsNothing);
      },
    );

    testWidgets(
      'restore backup requires a passphrase when encrypted',
      (tester) async {
        const rawBackup = 'encrypted-backup';

        when(() => backupService.pickBackupContents()).thenAnswer(
          (_) async => rawBackup,
        );
        when(() => backupService.isEncryptedBackup(rawBackup)).thenReturn(true);

        await pumpSettingsScreen(tester);

        await scrollToRestoreBackup(tester);
        await tester.tap(find.text('Restore Backup'));
        await tester.pumpAndSettle();

        expect(find.text('Encrypted Backup'), findsOneWidget);

        await tester.tap(find.text('Continue'));
        await tester.pumpAndSettle();

        expect(find.text('Enter a passphrase.'), findsOneWidget);
        verifyNever(
          () => backupService.loadBackupPreview(
            any(),
            passphrase: any(named: 'passphrase'),
          ),
        );
      },
    );

    testWidgets(
      'canceling the restore preview does not restore backup data',
      (tester) async {
        const rawBackup = 'plain-backup';
        final preview = buildPreview(encrypted: false);

        when(() => backupService.pickBackupContents()).thenAnswer(
          (_) async => rawBackup,
        );
        when(() => backupService.isEncryptedBackup(rawBackup)).thenReturn(false);
        when(
          () => backupService.loadBackupPreview(
            rawBackup,
            passphrase: null,
          ),
        ).thenAnswer((_) async => preview);

        await pumpSettingsScreen(tester);

        await scrollToRestoreBackup(tester);
        await tester.tap(find.text('Restore Backup'));
        await tester.pumpAndSettle();

        expect(find.text('Preview Backup'), findsOneWidget);
        expect(find.text('Plain JSON'), findsOneWidget);

        await tester.tap(find.text('Cancel'));
        await tester.pumpAndSettle();

        verifyNever(() => backupService.restoreBackupData(preview.backup));
        expect(find.text('Preview Backup'), findsNothing);
      },
    );
  });
}
