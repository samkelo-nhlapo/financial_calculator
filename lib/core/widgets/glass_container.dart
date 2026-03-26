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
    this.showInnerShadow = true,
    this.innerShadowBlur = 14,
    this.innerShadowOpacity = 1.0,
    this.innerShadowOffset = const Offset(0, 2),
    this.innerShadowColor,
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
  final bool showInnerShadow;
  final double innerShadowBlur;
  final double innerShadowOpacity;
  final Offset innerShadowOffset;
  final Color? innerShadowColor;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final baseColor =
        tintColor ?? colorScheme.surface.withValues(alpha: opacity);
    final shadows = boxShadow ??
        [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.08),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ];
    final baseInnerShadowColor = innerShadowColor ??
        Colors.black.withValues(alpha: isDark ? 0.22 : 0.12);
    final resolvedInnerShadowColor = baseInnerShadowColor.withValues(
      alpha: baseInnerShadowColor.a * innerShadowOpacity,
    );

    final highlightGradient = LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: [
        Colors.white.withValues(alpha: highlightOpacity),
        Colors.white.withValues(alpha: highlightOpacity * 0.25),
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
                    color: Colors.white.withValues(alpha: borderOpacity),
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
              if (showInnerShadow &&
                  innerShadowBlur > 0 &&
                  resolvedInnerShadowColor.a > 0)
                Positioned.fill(
                  child: IgnorePointer(
                    child: CustomPaint(
                      painter: _InnerShadowPainter(
                        borderRadius: borderRadius,
                        color: resolvedInnerShadowColor,
                        blur: innerShadowBlur,
                        offset: innerShadowOffset,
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
                          color: Colors.white.withValues(
                            alpha: innerBorderOpacity,
                          ),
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

class _InnerShadowPainter extends CustomPainter {
  const _InnerShadowPainter({
    required this.borderRadius,
    required this.color,
    required this.blur,
    required this.offset,
  });

  final BorderRadius borderRadius;
  final Color color;
  final double blur;
  final Offset offset;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final rrect = borderRadius.toRRect(rect);
    final shadowRect = rect.shift(offset).inflate(blur);
    final shadowRRect = borderRadius.toRRect(shadowRect);
    final paint = Paint()
      ..color = color
      ..maskFilter = MaskFilter.blur(BlurStyle.normal, blur);

    canvas.saveLayer(rect, Paint());
    canvas.clipRRect(rrect);
    canvas.drawRRect(shadowRRect, paint);
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _InnerShadowPainter oldDelegate) {
    return oldDelegate.borderRadius != borderRadius ||
        oldDelegate.color != color ||
        oldDelegate.blur != blur ||
        oldDelegate.offset != offset;
  }
}
