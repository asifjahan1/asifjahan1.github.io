import 'dart:math' as math;
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:portfolio_website/core/color/colors.dart';

/// Crystal-clear iOS-style Liquid Glass surface with ZERO blur and real
/// multi-zone optical edge refraction (`ImageFilter.matrix`), bevel pinching,
/// chromatic edge dispersion, glossy meniscus sheen, and specular rim light.
class LiquidGlassContainer extends StatefulWidget {
  final Widget child;
  final double borderRadius;
  final EdgeInsetsGeometry? padding;
  final bool interactiveHighlight;
  final VoidCallback? onTap;
  final double? width;
  final double? height;

  const LiquidGlassContainer({
    super.key,
    required this.child,
    this.borderRadius = 32,
    this.padding,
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
                BoxShadow(
                  color: Colors.black.withValues(alpha: isDark ? 0.36 : 0.10),
                  blurRadius: 24,
                  spreadRadius: -4,
                  offset: const Offset(0, 10),
                ),
                BoxShadow(
                  color: (isDark ? primaryColor : const Color(0xFF60A5FA))
                      .withValues(alpha: _isHovered ? 0.20 : 0.07),
                  blurRadius: 18,
                  spreadRadius: -2,
                ),
              ],
            ),
            child: ClipRRect(
              borderRadius: radius,
              child: CustomPaint(
                foregroundPainter: _LiquidGlassRimPainter(
                  borderRadius: widget.borderRadius,
                  isDark: isDark,
                  isHovered: _isHovered,
                  pointer: _pointer,
                ),
                child: Stack(
                  children: [
                    // Real-time multi-zone optical refraction lenses (ZERO blur)
                    Positioned.fill(
                      child: LayoutBuilder(
                        builder: (context, constraints) {
                          final w = constraints.maxWidth;
                          final h = constraints.maxHeight;
                          if (w <= 2 || h <= 2) {
                            return const SizedBox.shrink();
                          }

                          final isCircular = w <= h * 1.45;
                          if (isCircular) {
                            return _CircularDropletLenses(
                              width: w,
                              height: h,
                            );
                          }
                          return _CapsuleBevelLenses(
                            width: w,
                            height: h,
                          );
                        },
                      ),
                    ),
                    // Translucent crystal surface tint + bevel chromatic caustic + content
                    Container(
                      padding: widget.padding,
                      decoration: BoxDecoration(
                        borderRadius: radius,
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: isDark
                              ? [
                                  Colors.white.withValues(alpha: 0.09),
                                  Colors.white.withValues(alpha: 0.01),
                                  Colors.white.withValues(alpha: 0.05),
                                ]
                              : [
                                  Colors.white.withValues(alpha: 0.26),
                                  Colors.white.withValues(alpha: 0.05),
                                  Colors.white.withValues(alpha: 0.18),
                                ],
                          stops: const [0.0, 0.5, 1.0],
                        ),
                      ),
                      child: Stack(
                        children: [
                          // Pointer-tracking liquid caustic highlight
                          if (widget.interactiveHighlight)
                            Positioned.fill(
                              child: IgnorePointer(
                                child: AnimatedOpacity(
                                  opacity: _isHovered ? 1.0 : 0.35,
                                  duration: const Duration(milliseconds: 240),
                                  child: DecoratedBox(
                                    decoration: BoxDecoration(
                                      gradient: RadialGradient(
                                        center: Alignment(
                                          (_pointer.dx - 0.5) * 2,
                                          (_pointer.dy - 0.5) * 2,
                                        ),
                                        radius: 1.1,
                                        colors: [
                                          Colors.white.withValues(
                                              alpha: isDark ? 0.12 : 0.28),
                                          primaryColor.withValues(
                                              alpha: isDark ? 0.05 : 0.06),
                                          Colors.transparent,
                                        ],
                                        stops: const [0.0, 0.45, 1.0],
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          // Top curved glossy liquid meniscus sheen
                          Positioned(
                            top: 1,
                            left: widget.borderRadius * 0.28,
                            right: widget.borderRadius * 0.28,
                            height: 10,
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
                                          alpha: isDark ? 0.26 : 0.55),
                                      Colors.white.withValues(alpha: 0.0),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ),
                          // Bottom internal bevel reflection line
                          Positioned(
                            bottom: 1,
                            left: widget.borderRadius * 0.30,
                            right: widget.borderRadius * 0.30,
                            height: 8,
                            child: IgnorePointer(
                              child: DecoratedBox(
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.vertical(
                                    bottom:
                                        Radius.circular(widget.borderRadius),
                                  ),
                                  gradient: LinearGradient(
                                    begin: Alignment.bottomCenter,
                                    end: Alignment.topCenter,
                                    colors: [
                                      Colors.white.withValues(
                                          alpha: isDark ? 0.14 : 0.35),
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
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// 5 non-overlapping optical refraction bands simulating curved cylindrical glass
/// over a pill/capsule: pinched top & bottom bevel lips, curved left/right caps,
/// and slightly magnified crystal-clear center lens.
class _CapsuleBevelLenses extends StatelessWidget {
  final double width;
  final double height;

  const _CapsuleBevelLenses({required this.width, required this.height});

  @override
  Widget build(BuildContext context) {
    final bevel = math.min(10.0, height * 0.22);
    final cap = math.min(24.0, width * 0.14);
    final midH = math.max(0.0, height - bevel * 2);
    final midW = math.max(0.0, width - cap * 2);

    return Stack(
      children: [
        // Top curved glass bevel: compresses & bends background entering top rim
        Positioned(
          top: 0,
          left: 0,
          right: 0,
          height: bevel,
          child: const ClipRect(
            child: OpticalRefractionLens(
              scaleX: 1.04,
              scaleY: 0.44,
              anchorFraction: Offset(0.5, 0.0),
              child: SizedBox.expand(),
            ),
          ),
        ),
        // Bottom curved glass bevel: pinches & reflects bottom edge caustics
        Positioned(
          bottom: 0,
          left: 0,
          right: 0,
          height: bevel,
          child: const ClipRect(
            child: OpticalRefractionLens(
              scaleX: 1.04,
              scaleY: -0.48,
              anchorFraction: Offset(0.5, 1.0),
              child: SizedBox.expand(),
            ),
          ),
        ),
        // Left curved end-cap refraction
        if (midH > 0)
          Positioned(
            top: bevel,
            left: 0,
            width: cap,
            height: midH,
            child: const ClipRect(
              child: OpticalRefractionLens(
                scaleX: 0.48,
                scaleY: 1.08,
                anchorFraction: Offset(0.0, 0.5),
                child: SizedBox.expand(),
              ),
            ),
          ),
        // Right curved end-cap refraction
        if (midH > 0)
          Positioned(
            top: bevel,
            right: 0,
            width: cap,
            height: midH,
            child: const ClipRect(
              child: OpticalRefractionLens(
                scaleX: 0.48,
                scaleY: 1.08,
                anchorFraction: Offset(1.0, 0.5),
                child: SizedBox.expand(),
              ),
            ),
          ),
        // Crystal-clear convex core magnification (ZERO blur)
        if (midH > 0 && midW > 0)
          Positioned(
            top: bevel,
            left: cap,
            width: midW,
            height: midH,
            child: const ClipRect(
              child: OpticalRefractionLens(
                scaleX: 1.06,
                scaleY: 1.07,
                anchorFraction: Offset(0.5, 0.5),
                child: SizedBox.expand(),
              ),
            ),
          ),
      ],
    );
  }
}

/// Optical refraction for circular Liquid Glass droplets (outer bevel compression
/// + convex center magnification).
class _CircularDropletLenses extends StatelessWidget {
  final double width;
  final double height;

  const _CircularDropletLenses({required this.width, required this.height});

  @override
  Widget build(BuildContext context) {
    final rim = math.min(width, height) * 0.18;
    final innerW = math.max(0.0, width - rim * 2);
    final innerH = math.max(0.0, height - rim * 2);

    return Stack(
      children: [
        Positioned.fill(
          child: ClipPath(
            clipper: _AnnularBevelClipper(inset: rim),
            child: const OpticalRefractionLens(
              scaleX: 0.68,
              scaleY: 0.68,
              anchorFraction: Offset(0.5, 0.5),
              child: SizedBox.expand(),
            ),
          ),
        ),
        if (innerW > 0 && innerH > 0)
          Positioned(
            left: rim,
            top: rim,
            width: innerW,
            height: innerH,
            child: ClipOval(
              child: const OpticalRefractionLens(
                scaleX: 1.14,
                scaleY: 1.14,
                anchorFraction: Offset(0.5, 0.5),
                child: SizedBox.expand(),
              ),
            ),
          ),
      ],
    );
  }
}

class _AnnularBevelClipper extends CustomClipper<Path> {
  final double inset;
  const _AnnularBevelClipper({required this.inset});

  @override
  Path getClip(Size size) {
    final outer = Path()..addOval(Offset.zero & size);
    final innerRect = (Offset.zero & size).deflate(inset);
    if (innerRect.width <= 0 || innerRect.height <= 0) return outer;
    final inner = Path()..addOval(innerRect);
    return Path.combine(PathOperation.difference, outer, inner);
  }

  @override
  bool shouldReclip(covariant _AnnularBevelClipper oldClipper) {
    return oldClipper.inset != inset;
  }
}

/// Real-time GPU backdrop matrix refraction filter anchored to the widget's
/// exact painted bounds (`offset & size`), working on Flutter Web & all targets
/// without blur or async frame readback.
class OpticalRefractionLens extends SingleChildRenderObjectWidget {
  final double scaleX;
  final double scaleY;
  final Offset anchorFraction;

  const OpticalRefractionLens({
    super.key,
    required this.scaleX,
    required this.scaleY,
    this.anchorFraction = const Offset(0.5, 0.5),
    required super.child,
  });

  @override
  RenderObject createRenderObject(BuildContext context) {
    return RenderOpticalRefractionLens(
      scaleX: scaleX,
      scaleY: scaleY,
      anchorFraction: anchorFraction,
    );
  }

  @override
  void updateRenderObject(
    BuildContext context,
    covariant RenderOpticalRefractionLens renderObject,
  ) {
    renderObject
      ..scaleX = scaleX
      ..scaleY = scaleY
      ..anchorFraction = anchorFraction;
  }
}

class RenderOpticalRefractionLens extends RenderProxyBox {
  double _scaleX;
  double _scaleY;
  Offset _anchorFraction;

  RenderOpticalRefractionLens({
    required double scaleX,
    required double scaleY,
    required Offset anchorFraction,
  })  : _scaleX = scaleX,
        _scaleY = scaleY,
        _anchorFraction = anchorFraction;

  set scaleX(double value) {
    if (_scaleX == value) return;
    _scaleX = value;
    markNeedsPaint();
  }

  set scaleY(double value) {
    if (_scaleY == value) return;
    _scaleY = value;
    markNeedsPaint();
  }

  set anchorFraction(Offset value) {
    if (_anchorFraction == value) return;
    _anchorFraction = value;
    markNeedsPaint();
  }

  @override
  bool get alwaysNeedsCompositing => child != null;

  @override
  BackdropFilterLayer? get layer => super.layer as BackdropFilterLayer?;

  @override
  void paint(PaintingContext context, Offset offset) {
    if (child == null || size.isEmpty) {
      layer = null;
      return;
    }

    final anchor = Offset(
      offset.dx + size.width * _anchorFraction.dx,
      offset.dy + size.height * _anchorFraction.dy,
    );

    final matrix = Matrix4.identity()
      ..translateByDouble(anchor.dx, anchor.dy, 0.0, 1.0)
      ..scaleByDouble(_scaleX, _scaleY, 1.0, 1.0)
      ..translateByDouble(-anchor.dx, -anchor.dy, 0.0, 1.0);

    layer ??= BackdropFilterLayer();
    layer!.filter = ui.ImageFilter.matrix(
      matrix.storage,
      filterQuality: ui.FilterQuality.medium,
    );
    layer!.blendMode = BlendMode.srcOver;
    context.pushLayer(layer!, super.paint, offset);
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

    // Chromatic rim light + specular edge dispersion (like iOS 26 prism rim)
    final angle = (pointer.dx - 0.5) * 0.9;
    final rimPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.45
      ..shader = SweepGradient(
        center: Alignment((pointer.dx - 0.5) * 0.8, -0.3),
        transform: GradientRotation(-math.pi * 0.72 + angle),
        colors: isDark
            ? [
                Colors.white.withValues(alpha: isHovered ? 0.90 : 0.72),
                const Color(0xFF60A5FA).withValues(alpha: 0.55),
                Colors.white.withValues(alpha: 0.16),
                emberColor.withValues(alpha: 0.32),
                Colors.white.withValues(alpha: 0.52),
                Colors.white.withValues(alpha: isHovered ? 0.90 : 0.72),
              ]
            : [
                Colors.white.withValues(alpha: 0.96),
                const Color(0xFF3B82F6).withValues(alpha: 0.42),
                Colors.black.withValues(alpha: 0.10),
                Colors.white.withValues(alpha: 0.78),
                Colors.white.withValues(alpha: 0.96),
              ],
      ).createShader(rect);

    canvas.drawRRect(rrect, rimPaint);

    // Inner bevel edge refraction ring
    final innerRRect = RRect.fromRectAndRadius(
      rect.deflate(2.2),
      Radius.circular(math.max(0.0, clampedRadius - 1.3)),
    );
    canvas.drawRRect(
      innerRRect,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 0.8
        ..color = Colors.white.withValues(alpha: isDark ? 0.16 : 0.40),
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
