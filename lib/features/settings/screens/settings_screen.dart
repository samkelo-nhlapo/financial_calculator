import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/services/theme_service.dart';
import '../../../core/widgets/themed_app_bar.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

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
                const SnackBar(content: Text('Pop-up reminder setting saved (not really yet)!')),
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
                const SnackBar(content: Text('Bill reminder setting saved (not really yet)!')),
              );
            },
            secondary: const Icon(Icons.notifications_active_outlined),
          ),

          // --- NEW SETTING ADDED HERE ---
          SwitchListTile(
            title: const Text('Recurring Expense Alerts'),
            subtitle: const Text('Notify for expenses with a payment frequency'),
            value: true, // Placeholder value
            onChanged: (bool value) {
              // TODO: Implement logic to save this setting
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Recurring expense alert setting saved (not really yet)!')),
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
