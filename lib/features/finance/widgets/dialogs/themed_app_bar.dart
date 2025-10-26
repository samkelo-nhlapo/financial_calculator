import 'package:flutter/material.dart';

/// A custom AppBar that automatically applies the application's theme.
///
/// This widget standardizes the appearance of AppBars across the app,
/// ensuring they all share the same themed background color and text styles.
class ThemedAppBar extends StatelessWidget implements PreferredSizeWidget {
  /// The title displayed in the AppBar.
  final String title;

  /// A list of widgets to display in a row after the [title] widget.
  ///
  /// Typically these widgets are [IconButton]s.
  final List<Widget>? actions;

  /// Creates a themed AppBar.
  const ThemedAppBar({
    super.key,
    required this.title,
    this.actions,
  });

  @override
  Widget build(BuildContext context) {
    // This AppBar automatically uses the color scheme from the active theme.
    return AppBar(
      title: Text(title),
      // Using 'primaryContainer' from the color scheme is a common practice
      // for AppBar backgrounds in Material 3 design.
      backgroundColor: Theme.of(context).colorScheme.primaryContainer,
      actions: actions,
    );
  }

  /// The default height of an AppBar (kToolbarHeight).
  /// This is required when implementing the PreferredSizeWidget interface.
  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);
}
