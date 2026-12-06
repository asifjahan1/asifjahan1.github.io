import 'package:flutter/material.dart';

/// Vertical fluted-glass refraction overlay inspired by modern editorial motion graphics.
class FlutedGlassOverlay extends StatelessWidget {
  final Widget child;
  final int ribCount;
  final double intensity;
  final BorderRadius? borderRadius;

  const FlutedGlassOverlay({
    super.key,
    required this.child,
    this.ribCount = 14,
    this.intensity = 0.14,
    this.borderRadius,
  });

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: borderRadius ?? BorderRadius.zero,
      child: Stack(
        fit: StackFit.passthrough,
        children: [
          child,
          Positioned.fill(
            child: IgnorePointer(
              child: CustomPaint(
                painter: _FlutedRibPainter(
                  ribCount: ribCount,
                  intensity: intensity,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _FlutedRibPainter extends CustomPainter {
  final int ribCount;
  final double intensity;

  const _FlutedRibPainter({
    required this.ribCount,
    required this.intensity,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty || ribCount <= 0) return;
    final ribWidth = size.width / ribCount;
    for (int i = 0; i < ribCount; i++) {
      final left = i * ribWidth;
      final rect = Rect.fromLTWH(left, 0, ribWidth, size.height);
      final paint = Paint()
        ..shader = LinearGradient(
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
          colors: [
            Colors.white.withValues(alpha: intensity * 0.9),
            Colors.white.withValues(alpha: 0.01),
            Colors.black.withValues(alpha: intensity * 0.75),
          ],
          stops: const [0.0, 0.35, 1.0],
        ).createShader(rect);
      canvas.drawRect(rect, paint);
    }
  }

  @override
  bool shouldRepaint(covariant _FlutedRibPainter oldDelegate) {
    return oldDelegate.ribCount != ribCount ||
        oldDelegate.intensity != intensity;
  }
}
