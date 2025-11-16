import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../core/services/theme_service.dart';
import '../../../core/widgets/themed_app_bar.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  // Key to store and retrieve the setting
  static const String reminderDaysKey = 'recurring_income_reminder_days';

  // Default value is set initially, but will be updated from saved preferences
  int _selectedReminderDays = 3;

  @override
  void initState() {
    super.initState();
    // Load the saved setting when the screen is first created
    _loadReminderSetting();
  }

  /// Loads the reminder day setting from SharedPreferences.
  Future<void> _loadReminderSetting() async {
    final prefs = await SharedPreferences.getInstance();
    // Retrieve the saved value, using the default if it doesn't exist.
    setState(() {
      _selectedReminderDays = prefs.getInt(reminderDaysKey) ?? 3;
    });
  }

  /// Saves the reminder day setting to SharedPreferences.
  Future<void> _saveReminderSetting(int days) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(reminderDaysKey, days);
  }

  // Method to show the day selection dialog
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
              itemCount: 5, // Offering a choice of 1 to 5 days
              itemBuilder: (BuildContext context, int index) {
                final day = index + 1;
                return ListTile(
                  // Highlight the currently selected day
                  selected: _selectedReminderDays == day,
                  selectedTileColor: Theme.of(context).primaryColor.withAlpha((0.1).round()),
                  title: Text('$day day${day > 1 ? 's' : ''} before'),
                  onTap: () {
                    // Update the state with the new selection
                    setState(() {
                      _selectedReminderDays = day;
                    });

                    // --- SAVE THE SETTING ---
                    _saveReminderSetting(day);

                    Navigator.of(context).pop(); // Close the dialog
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                          content: Text(
                              'Reminder saved: $day day${day > 1 ? 's' : ''} before.')),
                    );
                  },
                );
              },
            ),
          ),
          actions: <Widget>[
            TextButton(
              child: const Text('Cancel'),
              onPressed: () {
                Navigator.of(context).pop();
              },
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    // Access the ThemeService to manage theme state
    final themeService = Provider.of<ThemeService>(context);

    return Scaffold(
      appBar: const ThemedAppBar(
        title: 'Settings',
      ),
      body: ListView(
        padding: const EdgeInsets.symmetric(vertical: 16.0),
        children: [
          // --- Theme Settings ---
          ListTile(
            leading: Icon(
              themeService.themeMode == ThemeMode.dark
                  ? Icons.dark_mode_outlined
                  : Icons.light_mode_outlined,
            ),
            title: const Text('Theme'),
            subtitle: Text(
                'Current: ${themeService.themeMode == ThemeMode.dark ? 'Dark' : 'Light'}'),
            trailing: Switch(
              value: themeService.themeMode == ThemeMode.dark,
              onChanged: (value) {
                themeService.setTheme(value ? ThemeMode.dark : ThemeMode.light);
              },
            ),
          ),
          const Divider(indent: 16, endIndent: 16),

          // --- Currency Settings ---
          ListTile(
            leading: const Icon(Icons.monetization_on_outlined),
            title: const Text('Default Currency'),
            subtitle: const Text('System Default (Device Location)'), // Placeholder
            onTap: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Currency selection coming soon!')),
              );
            },
          ),
          const Divider(indent: 16, endIndent: 16),

          // --- NOTIFICATIONS SECTION ---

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

          // Setting for Post-Income Summary
          SwitchListTile(
            title: const Text('Post-Income Summary'),
            subtitle: const Text('Show a summary pop-up after adding an income source'),
            value: true, // Placeholder value
            onChanged: (bool value) {
              // TODO: Implement logic to save this setting
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Pop-up reminder setting changed (not saved yet)!')),
              );
            },
            secondary: const Icon(Icons.post_add_outlined),
          ),

          // Setting for Bill Reminders
          SwitchListTile(
            title: const Text('Bill Payment Reminders'),
            subtitle: const Text('Get push notifications for upcoming bills'),
            value: false, // Placeholder value
            onChanged: (bool value) {
              // TODO: Implement logic to save this setting
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Bill reminder setting changed (not saved yet)!')),
              );
            },
            secondary: const Icon(Icons.notifications_active_outlined),
          ),

          // --- FUNCTIONAL INCOME REMINDER SETTING ---
          ListTile(
            leading: const Icon(Icons.calendar_today_outlined),
            title: const Text('Recurring Income Reminder'),
            subtitle: Text(
                '$_selectedReminderDays day${_selectedReminderDays > 1 ? 's' : ''} before you get paid'), // Dynamic subtitle
            onTap: () {
              // Show the dialog to change the setting
              _showReminderDaySelectionDialog(context);
            },
          ),
          // --- END OF FUNCTIONAL INCOME REMINDER SETTING ---

          // --- NEW SETTING ADDED HERE ---
          SwitchListTile(
            title: const Text('Recurring Expense Alerts'),
            subtitle: const Text('Notify for expenses with a payment frequency'),
            value: true, // Placeholder value
            onChanged: (bool value) {
              // TODO: Implement logic to save this setting
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Recurring expense alert setting changed (not saved yet)!')),
              );
            },
            secondary: const Icon(Icons.event_repeat_outlined),
          ),
          // --- END OF NEW SETTING ---

          const Divider(indent: 16, endIndent: 16),

          // --- About Section ---
          ListTile(
            leading: const Icon(Icons.info_outline),
            title: const Text('About'),
            onTap: () {
              showAboutDialog(
                context: context,
                applicationName: 'Financial Calculator',
                applicationVersion: '1.0.0', // Replace with your app version
                applicationLegalese: '© 2025 Samkelo Nhlapo ',
              );
            },
          ),
        ],
      ),
    );
  }
}
