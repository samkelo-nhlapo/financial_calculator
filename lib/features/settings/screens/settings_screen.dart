// lib/features/settings/screens/settings_screen.dart

import 'package:financial_calculator/core/models/backup_preview.dart';
import 'package:financial_calculator/core/utils/currency_helper.dart';
import 'package:financial_calculator/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../../../core/config/app_metadata.dart';
import '../../../core/services/auth_service.dart';
import '../../../core/services/backup_service.dart';
import '../../../core/services/local_storage_service.dart';
import '../../../core/services/theme_service.dart';
import '../../../core/widgets/glass_background.dart';
import '../../../core/widgets/glass_container.dart';
import '../../../core/widgets/glass_dialog.dart';
import '../../../core/widgets/themed_app_bar.dart';
import '../../../core/widgets/action_icon.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  String _formatBackupTimestamp(DateTime timestamp) {
    return DateFormat.yMMMd(
      CurrencyHelper.deviceLocale,
    ).add_jm().format(timestamp);
  }

  Widget _buildPreviewRow(
    BuildContext context, {
    required String label,
    required String value,
    IconData? icon,
  }) {
    final colorScheme = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 18, color: colorScheme.primary),
            const SizedBox(width: 10),
          ],
          Expanded(
            child: Text(
              label,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
            ),
          ),
          const SizedBox(width: 12),
          Flexible(
            child: Text(
              value,
              textAlign: TextAlign.end,
              style: Theme.of(context).textTheme.bodyMedium,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSection(
    BuildContext context, {
    required String title,
    required List<Widget> children,
  }) {
    final colorScheme = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: GlassContainer(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
              child: Text(
                title,
                style: Theme.of(context).textTheme.titleSmall?.copyWith(
                      color: colorScheme.primary,
                      fontWeight: FontWeight.bold,
                    ),
              ),
            ),
            for (int i = 0; i < children.length; i++) ...[
              if (i > 0)
                Divider(
                  height: 1,
                  thickness: 1,
                  indent: 16,
                  endIndent: 16,
                  color: colorScheme.onSurface.withValues(alpha: 0.08),
                ),
              children[i],
            ],
          ],
        ),
      ),
    );
  }

  Future<bool> _showRestorePreviewDialog(
    BuildContext context,
    BackupPreview preview,
  ) async {
    final l10n = AppLocalizations.of(context)!;
    final backup = preview.backup;
    final currencyLabel = backup.settings.currencyCode == null
        ? l10n.systemDefaultCurrency
        : '${CurrencyHelper.currencyDisplayName(backup.settings.currencyCode!)} (${backup.settings.currencyCode})';

    final confirmed = await showDialog<bool>(
          context: context,
          builder: (dialogContext) {
            return GlassDialog(
              title: Text(l10n.backupPreviewTitle),
              content: SizedBox(
                width: 420,
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(l10n.backupPreviewMessage),
                      const SizedBox(height: 16),
                      _buildPreviewRow(
                        dialogContext,
                        label: l10n.backupPreviewFormat,
                        value: preview.isEncrypted
                            ? l10n.backupPreviewEncrypted
                            : l10n.backupPreviewPlain,
                        icon: preview.isEncrypted
                            ? Icons.lock_outline
                            : Icons.description_outlined,
                      ),
                      _buildPreviewRow(
                        dialogContext,
                        label: l10n.backupPreviewExportedAt,
                        value: _formatBackupTimestamp(backup.exportedAt),
                        icon: Icons.schedule_outlined,
                      ),
                      _buildPreviewRow(
                        dialogContext,
                        label: l10n.backupPreviewAppVersion,
                        value: backup.appVersion.isEmpty
                            ? l10n.notSet
                            : backup.appVersion,
                        icon: Icons.info_outline,
                      ),
                      _buildPreviewRow(
                        dialogContext,
                        label: l10n.backupPreviewSchemaVersion,
                        value: backup.schemaVersion.toString(),
                        icon: Icons.account_tree_outlined,
                      ),
                      const Divider(height: 24),
                      _buildPreviewRow(
                        dialogContext,
                        label: l10n.income,
                        value: backup.incomes.length.toString(),
                        icon: Icons.trending_up,
                      ),
                      _buildPreviewRow(
                        dialogContext,
                        label: l10n.expenses,
                        value: backup.expenses.length.toString(),
                        icon: Icons.trending_down,
                      ),
                      _buildPreviewRow(
                        dialogContext,
                        label: l10n.savings,
                        value: backup.savings.length.toString(),
                        icon: Icons.savings_outlined,
                      ),
                      _buildPreviewRow(
                        dialogContext,
                        label: l10n.deletedItems,
                        value: backup.deletedItems.length.toString(),
                        icon: Icons.history,
                      ),
                      const Divider(height: 24),
                      _buildPreviewRow(
                        dialogContext,
                        label: l10n.defaultCurrency,
                        value: currencyLabel,
                        icon: Icons.monetization_on_outlined,
                      ),
                      _buildPreviewRow(
                        dialogContext,
                        label: l10n.theme,
                        value: _localizedThemeModeName(
                          l10n,
                          backup.settings.themeMode,
                        ),
                        icon: Icons.palette_outlined,
                      ),
                      _buildPreviewRow(
                        dialogContext,
                        label: l10n.recurringIncomeReminder,
                        value: l10n.reminderDaysBeforePayday(
                          backup.settings.recurringIncomeReminderDays,
                        ),
                        icon: Icons.calendar_today_outlined,
                      ),
                    ],
                  ),
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.of(dialogContext).pop(false),
                  child: Text(l10n.cancel),
                ),
                FilledButton(
                  onPressed: () => Navigator.of(dialogContext).pop(true),
                  child: Text(l10n.backupPreviewRestoreAction),
                ),
              ],
            );
          },
        ) ??
        false;

    return confirmed;
  }

  Future<String?> _promptForBackupPassphrase({
    required BuildContext context,
    required String title,
    required String message,
    required bool allowEmpty,
    required bool requireConfirmation,
  }) async {
    final l10n = AppLocalizations.of(context)!;
    final backupService = context.read<BackupService>();
    return showDialog<String>(
      context: context,
      builder: (dialogContext) {
        return _BackupPassphraseDialog(
          title: title,
          message: message,
          allowEmpty: allowEmpty,
          requireConfirmation: requireConfirmation,
          minimumLength: backupService.passphraseMinLength,
          l10n: l10n,
        );
      },
    );
  }

  Future<void> _exportBackup(BuildContext context) async {
    final l10n = AppLocalizations.of(context)!;
    final messenger = ScaffoldMessenger.of(context);
    final backupService = context.read<BackupService>();
    final passphrase = await _promptForBackupPassphrase(
      context: context,
      title: l10n.protectBackupTitle,
      message: l10n.protectBackupMessage,
      allowEmpty: true,
      requireConfirmation: true,
    );
    if (passphrase == null || !mounted) {
      return;
    }

    try {
      final exported = await backupService.exportBackup(
        passphrase: passphrase.isEmpty ? null : passphrase,
      );
      if (!mounted || !exported) {
        return;
      }

      messenger.showSnackBar(
        SnackBar(
          content: Text(
            passphrase.isEmpty
                ? l10n.backupExported
                : l10n.encryptedBackupExported,
          ),
        ),
      );
    } catch (error) {
      if (!mounted) {
        return;
      }

      messenger.showSnackBar(
        SnackBar(content: Text(l10n.backupExportFailed('$error'))),
      );
    }
  }

  Future<void> _restoreBackup(BuildContext context) async {
    final l10n = AppLocalizations.of(context)!;
    final navigator = Navigator.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final backupService = context.read<BackupService>();

    try {
      final rawBackup = await backupService.pickBackupContents();
      if (!context.mounted || rawBackup == null) {
        return;
      }

      String? passphrase;
      if (backupService.isEncryptedBackup(rawBackup)) {
        passphrase = await _promptForBackupPassphrase(
          context: context,
          title: l10n.enterBackupPassphraseTitle,
          message: l10n.enterBackupPassphraseMessage,
          allowEmpty: false,
          requireConfirmation: false,
        );
        if (passphrase == null || !context.mounted) {
          return;
        }
      }

      final preview = await backupService.loadBackupPreview(
        rawBackup,
        passphrase: passphrase,
      );
      if (!context.mounted) {
        return;
      }

      final confirmed = await _showRestorePreviewDialog(context, preview);
      if (!context.mounted || !confirmed) {
        return;
      }

      await backupService.restoreBackupData(preview.backup);
      if (!mounted) {
        return;
      }
      messenger.showSnackBar(
        SnackBar(
          content: Text(
            l10n.backupRestoredDetails(
              _formatBackupTimestamp(preview.backup.exportedAt),
              preview.activeItemCount,
            ),
          ),
        ),
      );
      navigator.pop();
    } on BackupInvalidPassphraseException {
      if (!context.mounted) {
        return;
      }

      await _showErrorDialog(
        context,
        title: l10n.backupDecryptionFailedTitle,
        message: l10n.backupDecryptionFailed,
      );
    } on BackupPassphraseRequiredException {
      if (!context.mounted) {
        return;
      }

      await _showErrorDialog(
        context,
        title: l10n.backupPassphraseRequiredTitle,
        message: l10n.backupPassphraseRequired,
      );
    } catch (error) {
      if (!context.mounted) {
        return;
      }

      await _showErrorDialog(
        context,
        title: l10n.backupRestoreFailedTitle,
        message: l10n.backupRestoreFailed('$error'),
      );
    }
  }

  Future<void> _showErrorDialog(
    BuildContext context, {
    required String title,
    required String message,
  }) async {
    final l10n = AppLocalizations.of(context)!;
    await showDialog<void>(
      context: context,
      builder: (dialogContext) => GlassDialog(
        title: Text(title),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: Text(l10n.closeAction),
          ),
        ],
      ),
    );
  }

  void _showReminderDaySelectionDialog(
    BuildContext context,
    LocalStorageService localStorage,
    int selectedReminderDays,
  ) {
    final l10n = AppLocalizations.of(context)!;
    final navigator = Navigator.of(context);
    final messenger = ScaffoldMessenger.of(context);

    showDialog(
      context: context,
      builder: (BuildContext dialogContext) {
        return GlassDialog(
          title: Text(l10n.reminderDialogTitle),
          content: SizedBox(
            width: double.minPositive,
            child: ListView.builder(
              shrinkWrap: true,
              itemCount: 5,
              itemBuilder: (BuildContext context, int index) {
                final day = index + 1;
                return ListTile(
                  selected: selectedReminderDays == day,
                  selectedTileColor:
                      Theme.of(context).primaryColor.withAlpha(25),
                  title: Text(l10n.reminderDaysBefore(day)),
                  onTap: () async {
                    await localStorage.setRecurringIncomeReminderDays(day);
                    if (!mounted) {
                      return;
                    }
                    navigator.pop();
                    messenger.showSnackBar(
                      SnackBar(
                        content: Text(
                          l10n.reminderSaved(l10n.reminderDaysBefore(day)),
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),
          actions: <Widget>[
            TextButton(
              child: Text(l10n.cancel),
              onPressed: () => Navigator.of(dialogContext).pop(),
            ),
          ],
        );
      },
    );
  }

  void _showCurrencySelectionDialog(
    BuildContext context,
    LocalStorageService localStorage,
    String? selectedCurrencyCode,
  ) {
    final l10n = AppLocalizations.of(context)!;
    final navigator = Navigator.of(context);
    final messenger = ScaffoldMessenger.of(context);

    showDialog(
      context: context,
      builder: (dialogContext) {
        return GlassDialog(
          title: Text(l10n.selectCurrency),
          content: SizedBox(
            width: double.minPositive,
            child: ListView(
              shrinkWrap: true,
              children: [
                ListTile(
                  selected: selectedCurrencyCode == null,
                  title: Text(l10n.systemDefaultCurrency),
                  subtitle: Text(
                    CurrencyHelper.effectiveCurrencyCode(
                      selectedCurrencyCode,
                      CurrencyHelper.deviceLocale,
                    ),
                  ),
                  trailing: selectedCurrencyCode == null
                      ? const Icon(Icons.check)
                      : null,
                  onTap: () async {
                    await localStorage.setCurrencyCode(null);
                    if (!mounted) {
                      return;
                    }
                    navigator.pop();
                    messenger.showSnackBar(
                      SnackBar(
                        content: Text(
                          l10n.currencySaved(
                            l10n.systemDefaultCurrencyWithCode(
                              CurrencyHelper.effectiveCurrencyCode(
                                null,
                                CurrencyHelper.deviceLocale,
                              ),
                            ),
                          ),
                        ),
                      ),
                    );
                  },
                ),
                for (final currencyCode
                    in CurrencyHelper.supportedCurrencyCodes)
                  ListTile(
                    selected: selectedCurrencyCode == currencyCode,
                    title: Text(
                      CurrencyHelper.currencyDisplayName(currencyCode),
                    ),
                    subtitle: Text(currencyCode),
                    trailing: selectedCurrencyCode == currencyCode
                        ? const Icon(Icons.check)
                        : null,
                    onTap: () async {
                      await localStorage.setCurrencyCode(currencyCode);
                      if (!mounted) {
                        return;
                      }
                      navigator.pop();
                      messenger.showSnackBar(
                        SnackBar(
                          content: Text(
                            l10n.currencySaved(
                              '${CurrencyHelper.currencyDisplayName(currencyCode)} ($currencyCode)',
                            ),
                          ),
                        ),
                      );
                    },
                  ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: Text(l10n.cancel),
            ),
          ],
        );
      },
    );
  }

  String _localizedThemeModeName(
    AppLocalizations l10n,
    ThemeMode themeMode,
  ) {
    switch (themeMode) {
      case ThemeMode.light:
        return l10n.themeLight;
      case ThemeMode.dark:
        return l10n.themeDark;
      case ThemeMode.system:
        return l10n.themeSystem;
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final themeService = context.watch<ThemeService>();
    final localStorage = context.watch<LocalStorageService>();
    final authService = context.read<AuthService>();
    final selectedReminderDays = localStorage.getRecurringIncomeReminderDays();
    final selectedCurrencyCode = localStorage.getCurrencyCode();
    final currentCurrencyLabel = selectedCurrencyCode == null
        ? l10n.systemDefaultCurrencyWithCode(
            CurrencyHelper.effectiveCurrencyCode(
              null,
              CurrencyHelper.deviceLocale,
            ),
          )
        : '${CurrencyHelper.currencyDisplayName(selectedCurrencyCode)} ($selectedCurrencyCode)';

    return GlassBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: ThemedAppBar(
          title: l10n.settings,
        ),
        body: ListView(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
          children: [
            _buildSection(
              context,
              title: l10n.security,
              children: [
                FutureBuilder<bool>(
                  future: authService.canAuthenticate(),
                  builder: (context, snapshot) {
                    final bool canUseAuth = snapshot.data ?? false;

                    return SwitchListTile(
                      contentPadding:
                          const EdgeInsets.symmetric(horizontal: 16),
                      secondary: const Icon(Icons.fingerprint),
                      title: Text(l10n.secureAppOnStartup),
                      subtitle: Text(canUseAuth
                          ? l10n.secureAppSubtitleAvailable
                          : l10n.secureAppSubtitleUnavailable),
                      value: localStorage.isAuthEnabled() && canUseAuth,
                      onChanged: canUseAuth
                          ? (bool value) {
                              localStorage.setAuthEnabled(value);
                            }
                          : null,
                    );
                  },
                ),
              ],
            ),
            _buildSection(
              context,
              title: l10n.displayAndGeneral,
              children: [
                ListTile(
                  contentPadding: const EdgeInsets.symmetric(horizontal: 16),
                  leading: Icon(
                    themeService.themeMode == ThemeMode.dark
                        ? Icons.dark_mode_outlined
                        : Icons.light_mode_outlined,
                  ),
                  title: Text(l10n.theme),
                  subtitle: Text(
                    l10n.currentTheme(
                      _localizedThemeModeName(l10n, themeService.themeMode),
                    ),
                  ),
                  trailing: Switch(
                    value: themeService.themeMode == ThemeMode.dark,
                    onChanged: (value) {
                      themeService
                          .setTheme(value ? ThemeMode.dark : ThemeMode.light);
                    },
                  ),
                ),
                ListTile(
                  contentPadding: const EdgeInsets.symmetric(horizontal: 16),
                  leading: const Icon(Icons.monetization_on_outlined),
                  title: Text(l10n.defaultCurrency),
                  subtitle: Text(currentCurrencyLabel),
                  onTap: () {
                    _showCurrencySelectionDialog(
                      context,
                      localStorage,
                      selectedCurrencyCode,
                    );
                  },
                ),
              ],
            ),
            _buildSection(
              context,
              title: l10n.notificationsAndReminders,
              children: [
                ListTile(
                  contentPadding: const EdgeInsets.symmetric(horizontal: 16),
                  leading: const Icon(Icons.calendar_today_outlined),
                  title: Text(l10n.recurringIncomeReminder),
                  subtitle: Text(
                    l10n.reminderDaysBeforePayday(selectedReminderDays),
                  ),
                  onTap: () {
                    _showReminderDaySelectionDialog(
                      context,
                      localStorage,
                      selectedReminderDays,
                    );
                  },
                ),
              ],
            ),
            _buildSection(
              context,
              title: l10n.dataManagement,
              children: [
                ListTile(
                  contentPadding: const EdgeInsets.symmetric(horizontal: 16),
                  leading: const Icon(Icons.upload_file_outlined),
                  title: Text(l10n.exportBackup),
                  subtitle: Text(l10n.exportBackupSubtitle),
                  onTap: () => _exportBackup(context),
                ),
                ListTile(
                  contentPadding: const EdgeInsets.symmetric(horizontal: 16),
                  leading: const Icon(Icons.settings_backup_restore_outlined),
                  title: Text(l10n.restoreBackup),
                  subtitle: Text(l10n.restoreBackupSubtitle),
                  onTap: () => _restoreBackup(context),
                ),
              ],
            ),
            _buildSection(
              context,
              title: l10n.about,
              children: [
                ListTile(
                  contentPadding: const EdgeInsets.symmetric(horizontal: 16),
                  leading: const Icon(Icons.info_outline),
                  title: Text(l10n.about),
                  onTap: () {
                    showAboutDialog(
                      context: context,
                      applicationName: AppMetadata.appName,
                      applicationVersion: AppMetadata.appVersion,
                      applicationLegalese: AppMetadata.appLegalese,
                    );
                  },
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _BackupPassphraseDialog extends StatefulWidget {
  const _BackupPassphraseDialog({
    required this.title,
    required this.message,
    required this.allowEmpty,
    required this.requireConfirmation,
    required this.minimumLength,
    required this.l10n,
  });

  final String title;
  final String message;
  final bool allowEmpty;
  final bool requireConfirmation;
  final int minimumLength;
  final AppLocalizations l10n;

  @override
  State<_BackupPassphraseDialog> createState() =>
      _BackupPassphraseDialogState();
}

class _BackupPassphraseDialogState extends State<_BackupPassphraseDialog> {
  late final TextEditingController _passphraseController;
  late final TextEditingController _confirmController;
  String? _errorText;
  bool _obscureText = true;

  @override
  void initState() {
    super.initState();
    _passphraseController = TextEditingController();
    _confirmController = TextEditingController();
  }

  @override
  void dispose() {
    _passphraseController.dispose();
    _confirmController.dispose();
    super.dispose();
  }

  void _clearError() {
    if (_errorText != null) {
      setState(() {
        _errorText = null;
      });
    }
  }

  void _submit() {
    final passphrase = _passphraseController.text;
    if (passphrase.isEmpty && widget.allowEmpty) {
      Navigator.of(context).pop('');
      return;
    }

    if (passphrase.isEmpty) {
      setState(() {
        _errorText = widget.l10n.backupPassphraseRequired;
      });
      return;
    }

    if (passphrase.length < widget.minimumLength) {
      setState(() {
        _errorText = widget.l10n.backupPassphraseTooShort(
          widget.minimumLength,
        );
      });
      return;
    }

    if (widget.requireConfirmation && passphrase != _confirmController.text) {
      setState(() {
        _errorText = widget.l10n.backupPassphrasesDoNotMatch;
      });
      return;
    }

    Navigator.of(context).pop(passphrase);
  }

  @override
  Widget build(BuildContext context) {
    return GlassDialog(
      title: Text(widget.title),
      content: SizedBox(
        width: 360,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(widget.message),
            const SizedBox(height: 16),
            TextField(
              controller: _passphraseController,
              obscureText: _obscureText,
              autofillHints: const [AutofillHints.password],
              onChanged: (_) => _clearError(),
              onSubmitted: (_) => _submit(),
              decoration: InputDecoration(
                labelText: widget.l10n.backupPassphraseLabel,
                errorText: _errorText,
                suffixIcon: ActionIcon(
                  icon: _obscureText
                      ? Icons.visibility_outlined
                      : Icons.visibility_off_outlined,
                  variant: ActionIconVariant.secondary,
                  buttonSize: 32,
                  iconSize: 18,
                  tooltip: _obscureText
                      ? widget.l10n.showPassword
                      : widget.l10n.hidePassword,
                  onPressed: () {
                    setState(() {
                      _obscureText = !_obscureText;
                    });
                  },
                ),
              ),
            ),
            if (widget.requireConfirmation) ...[
              const SizedBox(height: 12),
              TextField(
                controller: _confirmController,
                obscureText: _obscureText,
                autofillHints: const [AutofillHints.password],
                onChanged: (_) => _clearError(),
                onSubmitted: (_) => _submit(),
                decoration: InputDecoration(
                  labelText: widget.l10n.confirmBackupPassphraseLabel,
                ),
              ),
            ],
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(widget.l10n.cancel),
        ),
        FilledButton(
          onPressed: _submit,
          child: Text(widget.l10n.continueAction),
        ),
      ],
    );
  }
}
