import 'package:flutter/material.dart';

/// A custom, theme-aware AppBar for the application.
///
/// This widget provides a consistent look and feel for AppBars across the app.
/// It automatically adapts its colors based on the current theme and provides
/// a standard layout for a title and action buttons.
class ThemedAppBar extends StatelessWidget implements PreferredSizeWidget {
  /// The primary text to be displayed in the AppBar.
  final String title;

  /// A list of widgets to be displayed after the title.
  ///
  /// Typically, these are [IconButton]s for actions like settings, search, etc.
  final List<Widget>? actions;

  /// Creates a [ThemedAppBar].
  const ThemedAppBar({
    super.key,
    required this.title,
    this.actions,
  });

  @override
  Widget build(BuildContext context) {
    // Builds a standard AppBar, automatically styled by the parent MaterialApp's theme.
    return AppBar(
      title: Text(title),
      // By default, the AppBar uses the colors defined in the ThemeData.
      backgroundColor: Theme.of(context).colorScheme.primaryContainer,
      actions: actions,
    );
  }

  /// Defines the height of the AppBar.
  /// This is required by the [PreferredSizeWidget] interface.
  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);
}
