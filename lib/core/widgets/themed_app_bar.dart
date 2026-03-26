// This is a custom AppBar widget that's styled to match our app's theme.
// By using this widget, we can make sure all our app bars look the same
// without having to style them individually every time.
import 'dart:ui';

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
    final colorScheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return AppBar(
      // The main title text.
      title: Text(title),
      // We set the background color using the theme. This color will change
      // depending on whether the app is in light or dark mode.
      backgroundColor: Colors.transparent,
      elevation: 0,
      scrolledUnderElevation: 0,
      // These are the action buttons on the right.
      actions: actions,
      flexibleSpace: ClipRect(
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
          child: Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: isDark
                    ? [
                        colorScheme.surface.withValues(alpha: 0.75),
                        colorScheme.surface.withValues(alpha: 0.45),
                        colorScheme.surfaceTint.withValues(alpha: 0.15),
                      ]
                    : [
                        Colors.white.withValues(alpha: 0.85),
                        colorScheme.surfaceTint.withValues(alpha: 0.4),
                        colorScheme.surface.withValues(alpha: 0.2),
                      ],
                stops: const [0.0, 0.55, 1.0],
              ),
              border: Border(
                bottom: BorderSide(
                  color: Colors.white.withValues(alpha: isDark ? 0.12 : 0.4),
                ),
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: isDark ? 0.4 : 0.08),
                  blurRadius: 20,
                  offset: const Offset(0, 12),
                ),
              ],
            ),
            child: Align(
              alignment: Alignment.topCenter,
              child: Container(
                height: 6,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      Colors.white.withValues(alpha: isDark ? 0.12 : 0.5),
                      Colors.transparent,
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  // This is required by `PreferredSizeWidget`. It tells the Scaffold how much
  // space the app bar will take up. `kToolbarHeight` is the standard height for an app bar.
  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);
}
