import 'package:flutter/material.dart';

import 'glass_container.dart';

class GlassDialog extends StatelessWidget {
  const GlassDialog({
    super.key,
    this.title,
    this.content,
    this.actions,
    this.titlePadding = const EdgeInsets.fromLTRB(24, 24, 24, 8),
    this.contentPadding = const EdgeInsets.fromLTRB(24, 0, 24, 16),
    this.actionsPadding = const EdgeInsets.fromLTRB(16, 0, 16, 16),
    this.insetPadding = const EdgeInsets.all(24),
    this.constraints = const BoxConstraints(minWidth: 280, maxWidth: 520),
  });

  final Widget? title;
  final Widget? content;
  final List<Widget>? actions;
  final EdgeInsetsGeometry titlePadding;
  final EdgeInsetsGeometry contentPadding;
  final EdgeInsetsGeometry actionsPadding;
  final EdgeInsets insetPadding;
  final BoxConstraints constraints;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final actionsWidget =
        actions == null || actions!.isEmpty ? null : actions!;

    return Dialog(
      backgroundColor: Colors.transparent,
      elevation: 0,
      insetPadding: insetPadding,
      child: GlassContainer(
        borderRadius: BorderRadius.circular(28),
        blur: 24,
        opacity: 0.14,
        borderOpacity: 0.32,
        padding: EdgeInsets.zero,
        child: IntrinsicWidth(
          stepWidth: 56,
          child: ConstrainedBox(
            constraints: constraints,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (title != null)
                  Padding(
                    padding: titlePadding,
                    child: DefaultTextStyle(
                      style: theme.textTheme.titleLarge ??
                          const TextStyle(fontSize: 20),
                      child: title!,
                    ),
                  ),
                if (content != null)
                  Flexible(
                    child: Padding(
                      padding: contentPadding,
                      child: content!,
                    ),
                  ),
                if (actionsWidget != null)
                  Padding(
                    padding: actionsPadding,
                    child: OverflowBar(
                      alignment: MainAxisAlignment.end,
                      overflowAlignment: OverflowBarAlignment.end,
                      spacing: 12,
                      overflowSpacing: 8,
                      children: actionsWidget,
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
