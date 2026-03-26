import 'package:flutter/material.dart';

enum ActionIconVariant {
  primary,
  secondary,
  danger,
}

class ActionIcon extends StatelessWidget {
  const ActionIcon({
    super.key,
    required this.icon,
    required this.onPressed,
    this.tooltip,
    this.variant = ActionIconVariant.secondary,
    this.iconSize = 20,
    this.buttonSize = 44,
  });

  final IconData icon;
  final VoidCallback? onPressed;
  final String? tooltip;
  final ActionIconVariant variant;
  final double iconSize;
  final double buttonSize;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final enabled = onPressed != null;

    Color baseColor;
    switch (variant) {
      case ActionIconVariant.primary:
        baseColor = theme.colorScheme.primary;
        break;
      case ActionIconVariant.secondary:
        baseColor = theme.colorScheme.secondary;
        break;
      case ActionIconVariant.danger:
        baseColor = theme.colorScheme.error;
        break;
    }

    final iconColor = enabled
        ? baseColor
        : theme.colorScheme.onSurface.withValues(alpha: 0.35);
    final backgroundColor = enabled
        ? baseColor.withValues(alpha: isDark ? 0.2 : 0.12)
        : theme.colorScheme.onSurface.withValues(
            alpha: isDark ? 0.12 : 0.08,
          );
    final borderColor = enabled
        ? baseColor.withValues(alpha: isDark ? 0.35 : 0.45)
        : Colors.transparent;
    final borderRadius = BorderRadius.circular(buttonSize / 2);

    Widget button = Material(
      color: Colors.transparent,
      child: Ink(
        width: buttonSize,
        height: buttonSize,
        decoration: BoxDecoration(
          color: backgroundColor,
          borderRadius: borderRadius,
          border: Border.all(color: borderColor, width: 1),
        ),
        child: InkWell(
          onTap: onPressed,
          borderRadius: borderRadius,
          child: Icon(icon, size: iconSize, color: iconColor),
        ),
      ),
    );

    if (tooltip != null && tooltip!.isNotEmpty) {
      button = Tooltip(message: tooltip!, child: button);
      button = Semantics(
        button: true,
        label: tooltip,
        child: button,
      );
    }

    return button;
  }
}
