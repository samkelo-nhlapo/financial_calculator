import 'dart:convert';
import 'dart:io';
import 'dart:math';
import 'dart:ui' as ui;

import 'package:cryptography/cryptography.dart';
import 'package:file_selector/file_selector.dart';
import 'package:financial_calculator/core/config/app_metadata.dart';
import 'package:financial_calculator/core/models/app_backup.dart';
import 'package:financial_calculator/core/models/backup_preview.dart';
import 'package:financial_calculator/core/models/encrypted_backup_envelope.dart';
import 'package:financial_calculator/core/services/local_storage_service.dart';
import 'package:financial_calculator/core/services/notification_service.dart';
import 'package:financial_calculator/core/services/theme_service.dart';
import 'package:financial_calculator/core/utils/currency_helper.dart';
import 'package:financial_calculator/features/finance/models/financial_model.dart';
import 'package:financial_calculator/features/finance/models/transaction_item.dart';
import 'package:flutter/foundation.dart';
import 'package:intl/intl.dart';
import 'package:financial_calculator/l10n/app_localizations.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:timezone/timezone.dart' as tz;

typedef BackupSaveLocationPicker = Future<FileSaveLocation?> Function({
  String? suggestedName,
  List<XTypeGroup>? acceptedTypeGroups,
  String? initialDirectory,
  String? confirmButtonText,
});

typedef BackupFilePicker = Future<XFile?> Function({
  List<XTypeGroup>? acceptedTypeGroups,
  String? initialDirectory,
  String? confirmButtonText,
});

typedef BackupFileReader = Future<String> Function(XFile file);
typedef BackupFileWriter = Future<void> Function(String path, String contents);
typedef BackupFileSharer = Future<void> Function(String filePath);

class BackupPassphraseRequiredException implements Exception {
  const BackupPassphraseRequiredException();
}

class BackupInvalidPassphraseException implements Exception {
  const BackupInvalidPassphraseException();
}

class BackupService {
  BackupService({
    required this.financeModel,
    required this.localStorageService,
    required this.themeService,
    required this.notificationService,
    BackupSaveLocationPicker? saveLocationPicker,
    BackupFilePicker? filePicker,
    BackupFileReader? fileReader,
    BackupFileWriter? fileWriter,
    BackupFileSharer? fileSharer,
  })  : _saveLocationPicker = saveLocationPicker ?? _defaultSaveLocationPicker,
        _filePicker = filePicker ?? _defaultFilePicker,
        _fileReader = fileReader ?? _defaultFileReader,
        _fileWriter = fileWriter ?? _defaultFileWriter,
        _fileSharer = fileSharer ?? _defaultFileSharer;

  static const XTypeGroup _backupFileTypeGroup = XTypeGroup(
    label: 'JSON backups',
    extensions: <String>['json'],
    mimeTypes: <String>['application/json', 'text/plain'],
    uniformTypeIdentifiers: <String>['public.json', 'public.plain-text'],
  );
  static const int _passphraseMinLength = 8;
  static const int _keyDerivationIterations = 120000;
  static const int _saltLength = 16;
  static const int _nonceLength = 12;
  static final Random _secureRandom = Random.secure();
  static final AesGcm _cipher = AesGcm.with256bits();

  final FinanceModel financeModel;
  final LocalStorageService localStorageService;
  final ThemeService themeService;
  final NotificationService notificationService;
  final BackupSaveLocationPicker _saveLocationPicker;
  final BackupFilePicker _filePicker;
  final BackupFileReader _fileReader;
  final BackupFileWriter _fileWriter;
  final BackupFileSharer _fileSharer;

  int get passphraseMinLength => _passphraseMinLength;

  static Future<FileSaveLocation?> _defaultSaveLocationPicker({
    String? suggestedName,
    List<XTypeGroup>? acceptedTypeGroups,
    String? initialDirectory,
    String? confirmButtonText,
  }) {
    return getSaveLocation(
      suggestedName: suggestedName,
      acceptedTypeGroups: acceptedTypeGroups ?? const <XTypeGroup>[],
      initialDirectory: initialDirectory,
      confirmButtonText: confirmButtonText,
    );
  }

  static Future<XFile?> _defaultFilePicker({
    List<XTypeGroup>? acceptedTypeGroups,
    String? initialDirectory,
    String? confirmButtonText,
  }) {
    return openFile(
      acceptedTypeGroups: acceptedTypeGroups ?? const <XTypeGroup>[],
      initialDirectory: initialDirectory,
      confirmButtonText: confirmButtonText,
    );
  }

  static Future<String> _defaultFileReader(XFile file) {
    return file.readAsString();
  }

  static Future<void> _defaultFileWriter(String path, String contents) async {
    await File(path).writeAsString(contents);
  }

  static Future<void> _defaultFileSharer(String filePath) async {
    await SharePlus.instance.share(
      ShareParams(files: [XFile(filePath)]),
    );
  }

  AppBackup createBackup() {
    return AppBackup(
      schemaVersion: AppBackup.currentSchemaVersion,
      metadata: AppBackupMetadata(
        appName: AppMetadata.appName,
        appVersion: AppMetadata.appVersion,
        exportedAt: DateTime.now(),
      ),
      settings: AppBackupSettings(
        authEnabled: localStorageService.isAuthEnabled(),
        recurringIncomeReminderDays:
            localStorageService.getRecurringIncomeReminderDays(),
        currencyCode: localStorageService.getCurrencyCode(),
        themeMode: themeService.themeMode,
      ),
      incomes: financeModel.incomes.toList(),
      expenses: financeModel.expenses.toList(),
      savings: financeModel.savings.toList(),
      deletedItems: financeModel.deletedItems.toList(),
      monthlyHistorySnapshots: financeModel.monthlyHistorySnapshots.toList(),
      activeFinanceMonth: financeModel.activeFinanceMonth,
    );
  }

  Future<String> encodeBackup(
    AppBackup backup, {
    String? passphrase,
  }) async {
    final backupJson =
        const JsonEncoder.withIndent('  ').convert(backup.toJson());
    if (passphrase == null || passphrase.isEmpty) {
      return backupJson;
    }

    final salt = _generateRandomBytes(_saltLength);
    final nonce = _generateRandomBytes(_nonceLength);
    final secretKey = await _deriveEncryptionKey(
      passphrase: passphrase,
      salt: salt,
      iterations: _keyDerivationIterations,
    );
    final secretBox = await _cipher.encrypt(
      utf8.encode(backupJson),
      secretKey: secretKey,
      nonce: nonce,
    );
    final envelope = EncryptedBackupEnvelope(
      version: EncryptedBackupEnvelope.currentVersion,
      backupSchemaVersion: backup.schemaVersion,
      appVersion: backup.appVersion,
      cipher: EncryptedBackupEnvelope.cipherName,
      keyDerivation: EncryptedBackupEnvelope.keyDerivationName,
      keyDerivationIterations: _keyDerivationIterations,
      saltBase64: base64Encode(salt),
      nonceBase64: base64Encode(secretBox.nonce),
      cipherTextBase64: base64Encode(secretBox.cipherText),
      macBase64: base64Encode(secretBox.mac.bytes),
    );
    return const JsonEncoder.withIndent('  ').convert(envelope.toJson());
  }

  Future<AppBackup> decodeBackup(
    String rawBackup, {
    String? passphrase,
  }) async {
    final decoded = _decodeJsonObject(rawBackup);
    if (EncryptedBackupEnvelope.isEncryptedEnvelopeMap(decoded)) {
      if (passphrase == null || passphrase.isEmpty) {
        throw const BackupPassphraseRequiredException();
      }

      final decryptedBackup = await _decryptBackupPayload(
        EncryptedBackupEnvelope.fromJson(decoded),
        passphrase,
      );
      return AppBackup.fromJson(_decodeJsonObject(decryptedBackup));
    }

    return AppBackup.fromJson(decoded);
  }

  bool isEncryptedBackup(String rawBackup) {
    try {
      return EncryptedBackupEnvelope.isEncryptedEnvelopeMap(
        _decodeJsonObject(rawBackup),
      );
    } on FormatException {
      return false;
    }
  }

  Future<BackupPreview> loadBackupPreview(
    String rawBackup, {
    String? passphrase,
  }) async {
    final encrypted = isEncryptedBackup(rawBackup);
    final backup = await decodeBackup(rawBackup, passphrase: passphrase);
    return BackupPreview(
      backup: backup,
      isEncrypted: encrypted,
    );
  }

  Future<String?> pickBackupContents() async {
    final selectedFile = await _filePicker(
      acceptedTypeGroups: const <XTypeGroup>[_backupFileTypeGroup],
    );
    if (selectedFile == null) {
      return null;
    }

    return _fileReader(selectedFile);
  }

  Future<void> restoreBackupContents(
    String rawBackup, {
    String? passphrase,
  }) async {
    final backup = await decodeBackup(rawBackup, passphrase: passphrase);
    await restoreBackupData(backup);
  }

  Future<bool> exportBackup({
    String? passphrase,
  }) async {
    final hasPassphrase = passphrase != null && passphrase.isNotEmpty;
    final backupJson = await encodeBackup(
      createBackup(),
      passphrase: passphrase,
    );
    final fileName = _buildBackupFileName(encrypted: hasPassphrase);

    if (Platform.isAndroid || Platform.isIOS) {
      final tempDirectory = await getTemporaryDirectory();
      final filePath = '${tempDirectory.path}/$fileName';
      await _fileWriter(filePath, backupJson);
      await _fileSharer(filePath);
      return true;
    }

    final saveLocation = await _saveLocationPicker(
      suggestedName: fileName,
      acceptedTypeGroups: const <XTypeGroup>[_backupFileTypeGroup],
    );

    if (saveLocation == null) {
      return false;
    }

    await _fileWriter(saveLocation.path, backupJson);
    return true;
  }

  Future<bool> restoreBackup({
    String? passphrase,
  }) async {
    final rawBackup = await pickBackupContents();
    if (rawBackup == null) {
      return false;
    }

    await restoreBackupContents(rawBackup, passphrase: passphrase);
    return true;
  }

  Future<void> restoreBackupData(AppBackup backup) async {
    await localStorageService.setAuthEnabled(backup.settings.authEnabled);
    await localStorageService.setRecurringIncomeReminderDays(
      backup.settings.recurringIncomeReminderDays,
    );
    await localStorageService.setCurrencyCode(backup.settings.currencyCode);
    await themeService.setTheme(backup.settings.themeMode);
    await financeModel.replaceAllData(
      incomes: backup.incomes,
      expenses: backup.expenses,
      savings: backup.savings,
      deletedItems: backup.deletedItems,
      monthlyHistorySnapshots: backup.monthlyHistorySnapshots,
      activeFinanceMonth: backup.activeFinanceMonth,
    );
    await _refreshRecurringIncomeNotifications(
      backup.incomes,
      backup.settings.recurringIncomeReminderDays,
    );
  }

  Map<String, dynamic> _decodeJsonObject(String rawJson) {
    final decoded = json.decode(rawJson);
    if (decoded is! Map) {
      throw const FormatException('Backup file is not a JSON object.');
    }
    return Map<String, dynamic>.from(decoded);
  }

  Future<SecretKey> _deriveEncryptionKey({
    required String passphrase,
    required List<int> salt,
    required int iterations,
  }) {
    final pbkdf2 = Pbkdf2(
      macAlgorithm: Hmac.sha256(),
      iterations: iterations,
      bits: 256,
    );
    return pbkdf2.deriveKeyFromPassword(
      password: passphrase,
      nonce: salt,
    );
  }

  Future<String> _decryptBackupPayload(
    EncryptedBackupEnvelope envelope,
    String passphrase,
  ) async {
    try {
      final secretKey = await _deriveEncryptionKey(
        passphrase: passphrase,
        salt: base64Decode(envelope.saltBase64),
        iterations: envelope.keyDerivationIterations,
      );
      final decryptedBytes = await _cipher.decrypt(
        SecretBox(
          base64Decode(envelope.cipherTextBase64),
          nonce: base64Decode(envelope.nonceBase64),
          mac: Mac(base64Decode(envelope.macBase64)),
        ),
        secretKey: secretKey,
      );
      return utf8.decode(decryptedBytes);
    } on SecretBoxAuthenticationError {
      throw const BackupInvalidPassphraseException();
    }
  }

  List<int> _generateRandomBytes(int length) {
    return List<int>.generate(
      length,
      (_) => _secureRandom.nextInt(256),
      growable: false,
    );
  }

  Future<void> _refreshRecurringIncomeNotifications(
    List<TransactionItem> incomes,
    int reminderDays,
  ) async {
    final l10n = await _loadLocalizations();
    final notificationTitle = l10n.notificationUpcomingIncomeTitle;

    try {
      await notificationService.cancelAllNotifications();
    } catch (error) {
      debugPrint('Unable to clear notifications during backup restore: $error');
    }

    for (final income in incomes) {
      if (income.incomeDate == null ||
          income.frequency == IncomeFrequency.none) {
        continue;
      }

      try {
        final notificationBody = reminderDays == 1
            ? l10n.notificationIncomeDueTomorrow(income.name)
            : l10n.notificationIncomeDueInDays(income.name, reminderDays);
        await notificationService.scheduleIncomeReminder(
          NotificationService.notificationIdFor(income.id),
          tz.TZDateTime.from(income.incomeDate!, tz.local),
          frequency: income.frequency,
          reminderDays: reminderDays,
          notificationTitle: notificationTitle,
          notificationBody: notificationBody,
        );
      } catch (error) {
        debugPrint(
          'Unable to reschedule reminder for restored income "${income.name}": $error',
        );
      }
    }
  }

  String _buildBackupFileName({
    DateTime? timestamp,
    bool encrypted = false,
  }) {
    final formattedTimestamp = DateFormat(
      'yyyyMMdd_HHmmss',
    ).format(timestamp ?? DateTime.now());
    final safeAppName = AppMetadata.appName
        .toLowerCase()
        .replaceAll(RegExp(r'[^a-z0-9]+'), '_')
        .replaceAll(RegExp(r'^_+|_+$'), '');
    final encryptionLabel = encrypted ? '_encrypted' : '';

    return '${safeAppName}_backup${encryptionLabel}_$formattedTimestamp.json';
  }

  Future<AppLocalizations> _loadLocalizations() async {
    final localeTag = CurrencyHelper.deviceLocale;
    return AppLocalizations.delegate.load(_parseLocale(localeTag));
  }

  ui.Locale _parseLocale(String localeTag) {
    final normalized = localeTag.replaceAll('-', '_').trim();
    if (normalized.isEmpty) {
      return const ui.Locale('en');
    }
    final parts = normalized.split('_');
    if (parts.length >= 2) {
      return ui.Locale(parts[0], parts[1]);
    }
    return ui.Locale(parts[0]);
  }
}
