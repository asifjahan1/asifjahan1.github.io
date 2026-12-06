import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:portfolio_website/core/color/colors.dart';

class AmbientMotionStage extends StatefulWidget {
  final bool isDarkMode;
  final double scrollOffset;
  final Offset pointerNormalized;

  const AmbientMotionStage({
    super.key,
    required this.isDarkMode,
    required this.scrollOffset,
    required this.pointerNormalized,
  });

  @override
  State<AmbientMotionStage> createState() => _AmbientMotionStageState();
}

class _AmbientMotionStageState extends State<AmbientMotionStage>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 18),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return RepaintBoundary(
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, _) {
          return CustomPaint(
            painter: _AmbientMotionPainter(
              time: _controller.value * 2 * math.pi,
              isDarkMode: widget.isDarkMode,
              scrollOffset: widget.scrollOffset,
              pointer: widget.pointerNormalized,
            ),
            size: Size.infinite,
          );
        },
      ),
    );
  }
}

class _AmbientMotionPainter extends CustomPainter {
  final double time;
  final bool isDarkMode;
  final double scrollOffset;
  final Offset pointer;

  const _AmbientMotionPainter({
    required this.time,
    required this.isDarkMode,
    required this.scrollOffset,
    required this.pointer,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;

    final px = (pointer.dx - 0.5) * 60;
    final py = (pointer.dy - 0.5) * 40;
    final scrollShift = (scrollOffset * 0.12) % (size.height + 200);

    // 1. Primary ambient aurora orbs (Ember + Cyan + Violet)
    _drawOrb(
      canvas,
      center: Offset(
        size.width * 0.16 + math.sin(time) * 40 - px * 0.8,
        size.height * 0.22 + math.cos(time * 0.8) * 30 - py * 0.6,
      ),
      radius: size.width * 0.34,
      color: (isDarkMode ? secondaryColor : secondaryColor)
          .withValues(alpha: isDarkMode ? 0.16 : 0.08),
    );

    _drawOrb(
      canvas,
      center: Offset(
        size.width * 0.84 + math.cos(time * 0.7) * 50 + px * 0.9,
        size.height * 0.30 + math.sin(time * 0.9) * 35 + py * 0.7,
      ),
      radius: size.width * 0.36,
      color: primaryColor.withValues(alpha: isDarkMode ? 0.14 : 0.09),
    );

    _drawOrb(
      canvas,
      center: Offset(
        size.width * 0.52 + math.sin(time * 0.5) * 60 + px * 0.5,
        size.height * 0.76 - (scrollShift * 0.15) + math.cos(time) * 24,
      ),
      radius: size.width * 0.32,
      color: emberColor.withValues(alpha: isDarkMode ? 0.12 : 0.07),
    );

    // 2. Interactive pointer spotlight
    _drawOrb(
      canvas,
      center: Offset(
        pointer.dx.clamp(0.0, 1.0) * size.width,
        pointer.dy.clamp(0.0, 1.0) * size.height,
      ),
      radius: size.shortestSide * 0.28,
      color: (isDarkMode ? violetGlowColor : primaryColor)
          .withValues(alpha: isDarkMode ? 0.11 : 0.06),
    );

    // 3. Subtle architectural perspective lines / coordinate grid
    final gridPaint = Paint()
      ..color = (isDarkMode ? Colors.white : Colors.black)
          .withValues(alpha: isDarkMode ? 0.032 : 0.035)
      ..strokeWidth = 1.0;

    final spacing = size.width > 900 ? 96.0 : 68.0;
    final gridOffsetY = -(scrollOffset * 0.25) % spacing;
    for (double x = 0; x <= size.width; x += spacing) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), gridPaint);
    }
    for (double y = gridOffsetY; y <= size.height; y += spacing) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), gridPaint);
    }

    // 4. Multi-layer parallax particles
    final starPaint = Paint();
    for (int i = 0; i < 42; i++) {
      final depth = (i % 3 + 1) * 0.35;
      final baseX = ((i * 197.3) % 1000) / 1000.0;
      final baseY = ((i * 353.7) % 1000) / 1000.0;

      final x = (baseX * size.width +
              math.sin(time * 0.5 + i) * 14 * depth -
              px * depth * 0.6) %
          size.width;
      final y = (baseY * size.height -
              scrollOffset * 0.08 * depth +
              math.cos(time * 0.4 + i) * 10) %
          size.height;

      final twinkle = 0.35 + 0.65 * (0.5 + 0.5 * math.sin(time * 2 + i * 1.3));
      final color = i % 5 == 0
          ? primaryColor
          : i % 7 == 0
              ? emberColor
              : (isDarkMode ? Colors.white : violetGlowColor);

      starPaint.color =
          color.withValues(alpha: (isDarkMode ? 0.55 : 0.25) * twinkle);
      canvas.drawCircle(
        Offset(x < 0 ? x + size.width : x, y < 0 ? y + size.height : y),
        1.0 + (i % 3) * 0.65,
        starPaint,
      );
    }
  }

  void _drawOrb(
    Canvas canvas, {
    required Offset center,
    required double radius,
    required Color color,
  }) {
    if (radius <= 0) return;
    final rect = Rect.fromCircle(center: center, radius: radius);
    final paint = Paint()
      ..shader = RadialGradient(
        colors: [color, color.withValues(alpha: 0)],
      ).createShader(rect);
    canvas.drawCircle(center, radius, paint);
  }

  @override
  bool shouldRepaint(covariant _AmbientMotionPainter oldDelegate) {
    return oldDelegate.time != time ||
        oldDelegate.isDarkMode != isDarkMode ||
        oldDelegate.scrollOffset != scrollOffset ||
        oldDelegate.pointer != pointer;
  }
}
