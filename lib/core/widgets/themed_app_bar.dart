// This is a custom AppBar widget that's styled to match our app's theme.
// By using this widget, we can make sure all our app bars look the same
// without having to style them individually every time.
import 'package:flutter/material.dart';

// It implements `PreferredSizeWidget` because AppBar needs to know how tall it should be.
class ThemedAppBar extends StatelessWidget implements PreferredSizeWidget {
  // The text to display in the app bar's title.
  final String title;
  // A list of widgets to display on the right side of the app bar (like buttons).
  final List<Widget>? actions;

  const ThemedAppBar({
    super.key,
    required this.title,
    this.actions,
  });

  @override
  Widget build(BuildContext context) {
    return AppBar(
      // The main title text.
      title: Text(title),
      // We set the background color using the theme. This color will change
      // depending on whether the app is in light or dark mode.
      backgroundColor: Theme.of(context).colorScheme.primaryContainer,
      // These are the action buttons on the right.
      actions: actions,
    );
  }

  // This is required by `PreferredSizeWidget`. It tells the Scaffold how much
  // space the app bar will take up. `kToolbarHeight` is the standard height for an app bar.
  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);
}
