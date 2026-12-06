import 'dart:math' as math;
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:portfolio_website/core/color/colors.dart';

/// Authentic iOS-style Liquid Glass surface with multi-layer backdrop blur,
/// anisotropic specular edge highlights, glossy top meniscus sheen, and
/// pointer-reactive chromatic caustic glow.
class LiquidGlassContainer extends StatefulWidget {
  final Widget child;
  final double borderRadius;
  final EdgeInsetsGeometry? padding;
  final double blurSigma;
  final bool interactiveHighlight;
  final VoidCallback? onTap;
  final double? width;
  final double? height;

  const LiquidGlassContainer({
    super.key,
    required this.child,
    this.borderRadius = 32,
    this.padding,
    this.blurSigma = 26,
    this.interactiveHighlight = true,
    this.onTap,
    this.width,
    this.height,
  });

  @override
  State<LiquidGlassContainer> createState() => _LiquidGlassContainerState();
}

class _LiquidGlassContainerState extends State<LiquidGlassContainer> {
  bool _isHovered = false;
  Offset _pointer = const Offset(0.35, 0.25);

  void _handleHover(Offset localPos, Size size) {
    if (!widget.interactiveHighlight || size.width <= 0 || size.height <= 0) {
      return;
    }
    setState(() {
      _pointer = Offset(
        (localPos.dx / size.width).clamp(0.0, 1.0),
        (localPos.dy / size.height).clamp(0.0, 1.0),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final radius = BorderRadius.circular(widget.borderRadius);

    return MouseRegion(
      cursor: widget.onTap != null
          ? SystemMouseCursors.click
          : SystemMouseCursors.basic,
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() {
        _isHovered = false;
        _pointer = const Offset(0.35, 0.25);
      }),
      onHover: (event) {
        final box = context.findRenderObject() as RenderBox?;
        if (box != null && box.hasSize) {
          _handleHover(event.localPosition, box.size);
        }
      },
      child: GestureDetector(
        onTap: widget.onTap,
        child: AnimatedScale(
          scale: widget.onTap != null && _isHovered ? 1.04 : 1.0,
          duration: const Duration(milliseconds: 220),
          curve: Curves.easeOutCubic,
          child: Container(
            width: widget.width,
            height: widget.height,
            decoration: BoxDecoration(
              borderRadius: radius,
              boxShadow: [
                // Ambient depth drop shadow
                BoxShadow(
                  color: Colors.black.withValues(alpha: isDark ? 0.45 : 0.12),
                  blurRadius: 28,
                  spreadRadius: -4,
                  offset: const Offset(0, 12),
                ),
                // Soft chromatic under-glow
                BoxShadow(
                  color: (isDark ? primaryColor : const Color(0xFF818CF8))
                      .withValues(alpha: _isHovered ? 0.18 : 0.06),
                  blurRadius: 22,
                  spreadRadius: -2,
                ),
              ],
            ),
            child: ClipRRect(
              borderRadius: radius,
              child: BackdropFilter(
                filter: ImageFilter.blur(
                  sigmaX: widget.blurSigma,
                  sigmaY: widget.blurSigma,
                ),
                child: CustomPaint(
                  foregroundPainter: _LiquidGlassRimPainter(
                    borderRadius: widget.borderRadius,
                    isDark: isDark,
                    isHovered: _isHovered,
                    pointer: _pointer,
                  ),
                  child: Container(
                    padding: widget.padding,
                    decoration: BoxDecoration(
                      borderRadius: radius,
                      // Translucent refractive glass tint
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: isDark
                            ? [
                                Colors.white.withValues(alpha: 0.15),
                                const Color(0xFF14182C).withValues(alpha: 0.46),
                                Colors.white.withValues(alpha: 0.08),
                              ]
                            : [
                                Colors.white.withValues(alpha: 0.72),
                                const Color(0xFFEFF4FF).withValues(alpha: 0.50),
                                Colors.white.withValues(alpha: 0.62),
                              ],
                        stops: const [0.0, 0.52, 1.0],
                      ),
                    ),
                    child: Stack(
                      children: [
                        // Pointer-tracking liquid caustic glow inside glass
                        if (widget.interactiveHighlight)
                          Positioned.fill(
                            child: IgnorePointer(
                              child: AnimatedOpacity(
                                opacity: _isHovered ? 1.0 : 0.45,
                                duration: const Duration(milliseconds: 250),
                                child: DecoratedBox(
                                  decoration: BoxDecoration(
                                    gradient: RadialGradient(
                                      center: Alignment(
                                        (_pointer.dx - 0.5) * 2,
                                        (_pointer.dy - 0.5) * 2,
                                      ),
                                      radius: 1.15,
                                      colors: [
                                        Colors.white.withValues(
                                            alpha: isDark ? 0.16 : 0.45),
                                        primaryColor.withValues(
                                            alpha: isDark ? 0.06 : 0.08),
                                        Colors.transparent,
                                      ],
                                      stops: const [0.0, 0.45, 1.0],
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        // Top curved liquid meniscus sheen
                        Positioned(
                          top: 1,
                          left: widget.borderRadius * 0.35,
                          right: widget.borderRadius * 0.35,
                          height: 12,
                          child: IgnorePointer(
                            child: DecoratedBox(
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.vertical(
                                  top: Radius.circular(widget.borderRadius),
                                ),
                                gradient: LinearGradient(
                                  begin: Alignment.topCenter,
                                  end: Alignment.bottomCenter,
                                  colors: [
                                    Colors.white.withValues(
                                        alpha: isDark ? 0.24 : 0.65),
                                    Colors.white.withValues(alpha: 0.0),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ),
                        widget.child,
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _LiquidGlassRimPainter extends CustomPainter {
  final double borderRadius;
  final bool isDark;
  final bool isHovered;
  final Offset pointer;

  const _LiquidGlassRimPainter({
    required this.borderRadius,
    required this.isDark,
    required this.isHovered,
    required this.pointer,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    final rect = Offset.zero & size;
    final clampedRadius = math.min(
      borderRadius,
      math.min(size.width, size.height) / 2,
    );
    final rrect = RRect.fromRectAndRadius(
      rect.deflate(0.75),
      Radius.circular(clampedRadius),
    );

    // Anisotropic directional glass rim light (top-left bright, side refractive dispersion, bottom bounce)
    final angle = (pointer.dx - 0.5) * 0.9;
    final rimPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.4
      ..shader = SweepGradient(
        center: Alignment((pointer.dx - 0.5) * 0.8, -0.3),
        transform: GradientRotation(-math.pi * 0.72 + angle),
        colors: isDark
            ? [
                Colors.white.withValues(alpha: isHovered ? 0.82 : 0.62),
                primaryColor.withValues(alpha: 0.36),
                Colors.white.withValues(alpha: 0.14),
                emberColor.withValues(alpha: 0.28),
                Colors.white.withValues(alpha: 0.45),
                Colors.white.withValues(alpha: isHovered ? 0.82 : 0.62),
              ]
            : [
                Colors.white.withValues(alpha: 0.95),
                primaryColor.withValues(alpha: 0.35),
                Colors.black.withValues(alpha: 0.08),
                Colors.white.withValues(alpha: 0.75),
                Colors.white.withValues(alpha: 0.95),
              ],
      ).createShader(rect);

    canvas.drawRRect(rrect, rimPaint);

    // Crisp inner hairline refraction edge
    final innerRRect = RRect.fromRectAndRadius(
      rect.deflate(2.0),
      Radius.circular(math.max(0.0, clampedRadius - 1.2)),
    );
    canvas.drawRRect(
      innerRRect,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 0.7
        ..color = Colors.white.withValues(alpha: isDark ? 0.10 : 0.35),
    );
  }

  @override
  bool shouldRepaint(covariant _LiquidGlassRimPainter oldDelegate) {
    return oldDelegate.borderRadius != borderRadius ||
        oldDelegate.isDark != isDark ||
        oldDelegate.isHovered != isHovered ||
        oldDelegate.pointer != pointer;
  }
}
