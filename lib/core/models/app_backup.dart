import 'package:financial_calculator/core/config/app_metadata.dart';
import 'package:financial_calculator/core/services/local_storage_service.dart';
import 'package:financial_calculator/features/finance/models/deleted_item.dart';
import 'package:financial_calculator/features/finance/models/expense_item.dart';
import 'package:financial_calculator/features/finance/models/monthly_history.dart';
import 'package:financial_calculator/features/finance/models/saving_item.dart';
import 'package:financial_calculator/features/finance/models/transaction_item.dart';
import 'package:flutter/material.dart';

class AppBackupMetadata {
  const AppBackupMetadata({
    required this.appName,
    required this.appVersion,
    required this.exportedAt,
  });

  final String appName;
  final String appVersion;
  final DateTime exportedAt;

  Map<String, dynamic> toJson() {
    return {
      'appName': appName,
      'appVersion': appVersion,
      'exportedAt': exportedAt.toIso8601String(),
    };
  }

  factory AppBackupMetadata.fromJson(Map<String, dynamic> json) {
    return AppBackupMetadata(
      appName: json['appName'] as String? ?? AppMetadata.appName,
      appVersion: json['appVersion'] as String? ?? '',
      exportedAt: json['exportedAt'] != null
          ? DateTime.parse(json['exportedAt'] as String)
          : DateTime.now(),
    );
  }
}

class AppBackupSettings {
  const AppBackupSettings({
    required this.authEnabled,
    required this.recurringIncomeReminderDays,
    required this.currencyCode,
    required this.themeMode,
  });

  static const int minReminderLeadDays = 1;
  static const int maxReminderLeadDays = 5;

  final bool authEnabled;
  final int recurringIncomeReminderDays;
  final String? currencyCode;
  final ThemeMode themeMode;

  Map<String, dynamic> toJson() {
    return {
      'authEnabled': authEnabled,
      'recurringIncomeReminderDays': recurringIncomeReminderDays,
      'currencyCode': currencyCode,
      'themeMode': themeMode.name,
    };
  }

  factory AppBackupSettings.fromJson(Map<String, dynamic> json) {
    final rawReminderDays =
        (json['recurringIncomeReminderDays'] as num?)?.toInt() ??
            LocalStorageService.defaultRecurringIncomeReminderDays;
    final normalizedCurrencyCode =
        (json['currencyCode'] as String?)?.trim().toUpperCase();
    final themeModeName = json['themeMode'] as String?;

    return AppBackupSettings(
      authEnabled: json['authEnabled'] as bool? ?? false,
      recurringIncomeReminderDays:
          rawReminderDays.clamp(minReminderLeadDays, maxReminderLeadDays),
      currencyCode:
          normalizedCurrencyCode == null || normalizedCurrencyCode.isEmpty
              ? null
              : normalizedCurrencyCode,
      themeMode: ThemeMode.values.firstWhere(
        (mode) => mode.name == themeModeName,
        orElse: () => ThemeMode.system,
      ),
    );
  }
}

class AppBackup {
  const AppBackup({
    required this.schemaVersion,
    required this.metadata,
    required this.settings,
    required this.incomes,
    required this.expenses,
    required this.savings,
    required this.deletedItems,
    required this.monthlyHistorySnapshots,
    this.activeFinanceMonth,
  });

  static const int currentSchemaVersion = 5;
  static const int oldestSupportedSchemaVersion = 1;

  final int schemaVersion;
  final AppBackupMetadata metadata;
  final AppBackupSettings settings;
  final List<TransactionItem> incomes;
  final List<ExpenseItem> expenses;
  final List<SavingItem> savings;
  final List<DeletedItem> deletedItems;
  final List<MonthlyHistorySnapshot> monthlyHistorySnapshots;
  final DateTime? activeFinanceMonth;

  DateTime get exportedAt => metadata.exportedAt;
  String get appVersion => metadata.appVersion;

  Map<String, dynamic> toJson() {
    return {
      'schemaVersion': schemaVersion,
      'metadata': metadata.toJson(),
      'settings': settings.toJson(),
      'data': {
        'incomes': incomes.map((item) => item.toJson()).toList(),
        'expenses': expenses.map((item) => item.toJson()).toList(),
        'savings': savings.map((item) => item.toJson()).toList(),
        'deletedItems': deletedItems.map((item) => item.toJson()).toList(),
        'monthlyHistorySnapshots':
            monthlyHistorySnapshots.map((item) => item.toJson()).toList(),
        'activeFinanceMonth': activeFinanceMonth?.toIso8601String(),
      },
    };
  }

  factory AppBackup.fromJson(Map<String, dynamic> json) {
    final migratedJson = _migrateToCurrent(json);
    final schemaVersion = (migratedJson['schemaVersion'] as num?)?.toInt() ??
        currentSchemaVersion;

    final rawMetadata = migratedJson['metadata'];
    final rawSettings = migratedJson['settings'];
    final rawData = migratedJson['data'];
    if (rawMetadata is! Map || rawSettings is! Map || rawData is! Map) {
      throw const FormatException('Backup file is missing required sections.');
    }

    return AppBackup(
      schemaVersion: schemaVersion,
      metadata: AppBackupMetadata.fromJson(
        Map<String, dynamic>.from(rawMetadata),
      ),
      settings: AppBackupSettings.fromJson(
        Map<String, dynamic>.from(rawSettings),
      ),
      incomes: _deserializeList(
        rawData['incomes'],
        TransactionItem.fromJson,
      ),
      expenses: _deserializeList(
        rawData['expenses'],
        ExpenseItem.fromJson,
      ),
      savings: _deserializeList(
        rawData['savings'],
        SavingItem.fromJson,
      ),
      deletedItems: _deserializeList(
        rawData['deletedItems'],
        DeletedItem.fromJson,
      ),
      monthlyHistorySnapshots: _deserializeList(
        rawData['monthlyHistorySnapshots'],
        MonthlyHistorySnapshot.fromJson,
      ),
      activeFinanceMonth: _deserializeMonth(rawData['activeFinanceMonth']),
    );
  }

  static Map<String, dynamic> _migrateToCurrent(Map<String, dynamic> json) {
    final schemaVersion = (json['schemaVersion'] as num?)?.toInt() ??
        oldestSupportedSchemaVersion;
    if (schemaVersion < oldestSupportedSchemaVersion) {
      throw FormatException(
        'Unsupported backup schema version: $schemaVersion',
      );
    }
    if (schemaVersion > currentSchemaVersion) {
      throw FormatException(
        'Unsupported backup schema version: $schemaVersion',
      );
    }

    var migrated = Map<String, dynamic>.from(json);
    var currentVersion = schemaVersion;
    while (currentVersion < currentSchemaVersion) {
      switch (currentVersion) {
        case 1:
          migrated = _migrateV1ToV2(migrated);
          currentVersion = 2;
          break;
        case 2:
          migrated = _migrateV2ToV3(migrated);
          currentVersion = 3;
          break;
        case 3:
          migrated = _migrateV3ToV4(migrated);
          currentVersion = 4;
          break;
        case 4:
          migrated = _migrateV4ToV5(migrated);
          currentVersion = 5;
          break;
        default:
          throw FormatException(
            'No migration path for backup schema version: $currentVersion',
          );
      }
    }

    return migrated;
  }

  static Map<String, dynamic> _migrateV1ToV2(Map<String, dynamic> json) {
    final rawData = json['data'] is Map
        ? Map<String, dynamic>.from(json['data'] as Map)
        : {};
    final rawSettings = json['settings'] is Map
        ? Map<String, dynamic>.from(json['settings'] as Map)
        : <String, dynamic>{};

    return {
      'schemaVersion': 2,
      'metadata': {
        'appName': AppMetadata.appName,
        'appVersion': json['appVersion'] as String? ?? '',
        'exportedAt':
            json['exportedAt'] as String? ?? DateTime.now().toIso8601String(),
      },
      'settings': rawSettings,
      'data': {
        'incomes': _copyList(rawData['incomes']),
        'expenses': _copyList(rawData['expenses']),
        'savings': _copyList(rawData['savings']),
        'deletedItems': _copyList(
          rawData['deletedItems'] ?? rawData['recentlyDeleted'],
        ),
      },
    };
  }

  static Map<String, dynamic> _migrateV2ToV3(Map<String, dynamic> json) {
    final migrated = Map<String, dynamic>.from(json);
    final rawMetadata = migrated['metadata'];
    if (rawMetadata is Map) {
      final metadata = Map<String, dynamic>.from(rawMetadata);
      if (metadata['exportedAt'] == null ||
          (metadata['exportedAt'] as String).trim().isEmpty) {
        metadata['exportedAt'] = DateTime.now().toIso8601String();
      }
      if (metadata['appName'] == null ||
          (metadata['appName'] as String).trim().isEmpty) {
        metadata['appName'] = AppMetadata.appName;
      }
      migrated['metadata'] = metadata;
    }

    migrated['schemaVersion'] = 3;
    return migrated;
  }

  static Map<String, dynamic> _migrateV3ToV4(Map<String, dynamic> json) {
    final migrated = Map<String, dynamic>.from(json);
    final rawData = migrated['data'];
    if (rawData is Map) {
      final data = Map<String, dynamic>.from(rawData);
      data['monthlyHistorySnapshots'] =
          _copyList(data['monthlyHistorySnapshots']);
      migrated['data'] = data;
    }

    migrated['schemaVersion'] = 4;
    return migrated;
  }

  static Map<String, dynamic> _migrateV4ToV5(Map<String, dynamic> json) {
    final migrated = Map<String, dynamic>.from(json);
    final rawData = migrated['data'];
    if (rawData is Map) {
      final data = Map<String, dynamic>.from(rawData);
      data['activeFinanceMonth'] =
          data['activeFinanceMonth'] is String ? data['activeFinanceMonth'] : null;
      migrated['data'] = data;
    }

    migrated['schemaVersion'] = 5;
    return migrated;
  }

  static List<dynamic> _copyList(dynamic value) {
    if (value is Iterable) {
      return value.toList(growable: false);
    }
    return <dynamic>[];
  }

  static List<T> _deserializeList<T>(
    dynamic rawItems,
    T Function(Map<String, dynamic>) fromJson,
  ) {
    if (rawItems is! Iterable) {
      return <T>[];
    }

    return rawItems.map<T>((rawItem) {
      if (rawItem is! Map) {
        throw const FormatException('Backup contains an invalid list entry.');
      }
      return fromJson(Map<String, dynamic>.from(rawItem));
    }).toList();
  }

  static DateTime? _deserializeMonth(dynamic rawValue) {
    if (rawValue is! String || rawValue.trim().isEmpty) {
      return null;
    }

    final parsed = DateTime.tryParse(rawValue);
    if (parsed == null) {
      return null;
    }

    return DateTime(parsed.year, parsed.month);
  }
}
