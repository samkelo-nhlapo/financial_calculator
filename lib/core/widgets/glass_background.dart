import 'package:flutter/material.dart';

class GlassBackground extends StatelessWidget {
  const GlassBackground({
    super.key,
    required this.child,
  });

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final gradient = LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: isDark
          ? const [Color(0xFF0A1222), Color(0xFF0D1E2B), Color(0xFF0A1B24)]
          : const [Color(0xFFF4FAFF), Color(0xFFECF9F4), Color(0xFFFFF2E6)],
    );

    return Stack(
      children: [
        Container(decoration: BoxDecoration(gradient: gradient)),
        IgnorePointer(
          child: Stack(
            children: [
              Positioned(
                top: -120,
                right: -60,
                child: _GlassOrb(
                  size: 260,
                  colors: isDark
                      ? const [Color(0xFF1D4ED8), Color(0xFF0EA5E9)]
                      : const [Color(0xFF93C5FD), Color(0xFF38BDF8)],
                ),
              ),
              Positioned(
                bottom: -140,
                left: -40,
                child: _GlassOrb(
                  size: 280,
                  colors: isDark
                      ? const [Color(0xFF14B8A6), Color(0xFF22C55E)]
                      : const [Color(0xFFFDA4AF), Color(0xFFFCD34D)],
                ),
              ),
              Positioned(
                top: 160,
                left: 40,
                child: _GlassOrb(
                  size: 140,
                  colors: isDark
                      ? const [Color(0xFF38BDF8), Color(0xFF2DD4BF)]
                      : const [Color(0xFF99F6E4), Color(0xFF60A5FA)],
                ),
              ),
            ],
          ),
        ),
        child,
      ],
    );
  }
}

class _GlassOrb extends StatelessWidget {
  const _GlassOrb({
    required this.size,
    required this.colors,
  });

  final double size;
  final List<Color> colors;

  @override
  Widget build(BuildContext context) {
    return Opacity(
      opacity: 0.35,
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: RadialGradient(
            colors: [
              colors.first.withValues(alpha: 0.9),
              colors.last.withValues(alpha: 0),
            ],
          ),
        ),
      ),
    );
  }
}
