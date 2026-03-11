import 'dart:ui';

import 'package:flutter/material.dart';

class GlassContainer extends StatelessWidget {
  const GlassContainer({
    super.key,
    required this.child,
    this.blur = 18,
    this.opacity = 0.14,
    this.borderRadius = const BorderRadius.all(Radius.circular(20)),
    this.padding = EdgeInsets.zero,
    this.gradient,
    this.tintColor,
    this.borderOpacity = 0.28,
    this.boxShadow,
    this.showHighlight = true,
    this.highlightOpacity = 0.32,
    this.innerBorderOpacity = 0.08,
  });

  final Widget child;
  final double blur;
  final double opacity;
  final BorderRadius borderRadius;
  final EdgeInsetsGeometry padding;
  final Gradient? gradient;
  final Color? tintColor;
  final double borderOpacity;
  final List<BoxShadow>? boxShadow;
  final bool showHighlight;
  final double highlightOpacity;
  final double innerBorderOpacity;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final baseColor = tintColor ?? colorScheme.surface.withOpacity(opacity);
    final shadows = boxShadow ??
        [
          BoxShadow(
            color: Colors.black.withOpacity(0.08),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ];

    final highlightGradient = LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: [
        Colors.white.withOpacity(highlightOpacity),
        Colors.white.withOpacity(highlightOpacity * 0.25),
        Colors.transparent,
      ],
      stops: const [0.0, 0.35, 1.0],
    );

    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: borderRadius,
        boxShadow: shadows,
      ),
      child: ClipRRect(
        borderRadius: borderRadius,
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: blur, sigmaY: blur),
          child: Stack(
            children: [
              DecoratedBox(
                decoration: BoxDecoration(
                  color: gradient == null ? baseColor : null,
                  gradient: gradient,
                  borderRadius: borderRadius,
                  border: Border.all(
                    color: Colors.white.withOpacity(borderOpacity),
                    width: 1,
                  ),
                ),
              ),
              if (showHighlight)
                Positioned.fill(
                  child: IgnorePointer(
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        borderRadius: borderRadius,
                        gradient: highlightGradient,
                      ),
                    ),
                  ),
                ),
              if (innerBorderOpacity > 0)
                Positioned.fill(
                  child: IgnorePointer(
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        borderRadius: borderRadius,
                        border: Border.all(
                          color: Colors.white.withOpacity(innerBorderOpacity),
                          width: 0.6,
                        ),
                      ),
                    ),
                  ),
                ),
              Padding(
                padding: padding,
                child: child,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
