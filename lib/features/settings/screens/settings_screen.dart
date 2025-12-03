// lib/features/settings/screens/settings_screen.dart

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

// --- FIX 1: Import the services we need ---
import '../../../core/services/auth_service.dart';
import '../../../core/services/local_storage_service.dart';
import '../../../core/services/theme_service.dart';
import '../../../core/widgets/themed_app_bar.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  // This state management for reminders is correct and can stay.
  static const String reminderDaysKey = 'recurring_income_reminder_days';
  int _selectedReminderDays = 3;

  @override
  void initState() {
    super.initState();
    _loadReminderSetting();
  }

  Future<void> _loadReminderSetting() async {
    final prefs = await SharedPreferences.getInstance();
    if (mounted) {
      setState(() {
        _selectedReminderDays = prefs.getInt(reminderDaysKey) ?? 3;
      });
    }
  }

  Future<void> _saveReminderSetting(int days) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(reminderDaysKey, days);
  }

  // The dialog for reminder settings is also fine.
  void _showReminderDaySelectionDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Set Reminder'),
          content: SizedBox(
            width: double.minPositive,
            child: ListView.builder(
              shrinkWrap: true,
              itemCount: 5,
              itemBuilder: (BuildContext context, int index) {
                final day = index + 1;
                return ListTile(
                  selected: _selectedReminderDays == day,
                  selectedTileColor: Theme.of(context).primaryColor.withAlpha(25),
                  title: Text('$day day${day > 1 ? 's' : ''} before'),
                  onTap: () {
                    setState(() {
                      _selectedReminderDays = day;
                    });
                    _saveReminderSetting(day);
                    Navigator.of(context).pop();
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('Reminder saved: $day day${day > 1 ? 's' : ''} before.')),
                    );
                  },
                );
              },
            ),
          ),
          actions: <Widget>[
            TextButton(
              child: const Text('Cancel'),
              onPressed: () => Navigator.of(context).pop(),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    // --- FIX 2: Access all required services via Provider ---
    final themeService = context.watch<ThemeService>();
    final localStorage = context.watch<LocalStorageService>();
    final authService = context.read<AuthService>();

    return Scaffold(
      appBar: const ThemedAppBar(
        title: 'Settings',
      ),
      body: ListView(
        padding: const EdgeInsets.symmetric(vertical: 16.0),
        children: [
          // --- NEW SECURITY SECTION ---
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
            child: Text(
              'Security',
              style: Theme.of(context).textTheme.titleSmall?.copyWith(
                color: Theme.of(context).colorScheme.primary,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),

          // --- FIX 3: Add the Biometric/Local Auth SwitchListTile ---
          // This FutureBuilder checks if the device can use biometrics or a PIN.
          FutureBuilder<bool>(
            future: authService.canAuthenticate(),
            builder: (context, snapshot) {
              final bool canUseAuth = snapshot.data ?? false;

              return SwitchListTile(
                secondary: const Icon(Icons.fingerprint),
                title: const Text('Secure App on Startup'),
                subtitle: Text(canUseAuth
                    ? 'Use fingerprint, face, or PIN to unlock'
                    : 'No device security found'),
                // The value is read directly from our LocalStorageService
                value: localStorage.isAuthEnabled() && canUseAuth,
                // The switch is only enabled if authentication hardware/software exists
                onChanged: canUseAuth
                    ? (bool value) {
                  // When the switch is toggled, save the new setting.
                  // The `watch` on LocalStorageService will cause the UI to rebuild.
                  localStorage.setAuthEnabled(value);
                }
                    : null, // This disables the switch if no auth method is available.
              );
            },
          ),
          const Divider(indent: 16, endIndent: 16),

          // --- Your existing DISPLAY & GENERAL section ---
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
            child: Text(
              'Display & General',
              style: Theme.of(context).textTheme.titleSmall?.copyWith(
                color: Theme.of(context).colorScheme.primary,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          ListTile(
            leading: Icon(
              themeService.themeMode == ThemeMode.dark
                  ? Icons.dark_mode_outlined
                  : Icons.light_mode_outlined,
            ),
            title: const Text('Theme'),
            subtitle: Text(
                'Current: ${themeService.themeMode.name[0].toUpperCase()}${themeService.themeMode.name.substring(1)}'),
            trailing: Switch(
              value: themeService.themeMode == ThemeMode.dark,
              onChanged: (value) {
                themeService.setTheme(value ? ThemeMode.dark : ThemeMode.light);
              },
            ),
          ),
          const Divider(indent: 16, endIndent: 16),

          // --- All other settings sections (Currency, Notifications, About) can remain below ---
          ListTile(
            leading: const Icon(Icons.monetization_on_outlined),
            title: const Text('Default Currency'),
            subtitle: const Text('System Default (Device Location)'),
            onTap: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Currency selection coming soon!')),
              );
            },
          ),
          const Divider(indent: 16, endIndent: 16),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
            child: Text(
              'Notifications & Reminders',
              style: Theme.of(context).textTheme.titleSmall?.copyWith(
                color: Theme.of(context).colorScheme.primary,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          ListTile(
            leading: const Icon(Icons.calendar_today_outlined),
            title: const Text('Recurring Income Reminder'),
            subtitle: Text(
                '$_selectedReminderDays day${_selectedReminderDays > 1 ? 's' : ''} before you get paid'),
            onTap: () {
              _showReminderDaySelectionDialog(context);
            },
          ),
          const Divider(indent: 16, endIndent: 16),
          ListTile(
            leading: const Icon(Icons.info_outline),
            title: const Text('About'),
            onTap: () {
              showAboutDialog(
                context: context,
                applicationName: 'Financial Calculator',
                applicationVersion: '1.0.0',
                applicationLegalese: '© 2025 Samkelo Nhlapo',
              );
            },
          ),
        ],
      ),
    );
  }
}
