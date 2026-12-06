import 'dart:math' as math;
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:portfolio_website/core/color/colors.dart';

/// Single unified crystal-clear iOS-style Liquid Glass container with ZERO blur
/// and progressive multi-band optical edge refraction (`ImageFilter.matrix`),
/// curved bevel pinching, chromatic outer rim light, and pointer-reactive glow.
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
        child: Container(
          width: widget.width,
          height: widget.height,
          decoration: BoxDecoration(
            borderRadius: radius,
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: isDark ? 0.34 : 0.10),
                blurRadius: 24,
                spreadRadius: -4,
                offset: const Offset(0, 10),
              ),
              BoxShadow(
                color: (isDark ? primaryColor : const Color(0xFF60A5FA))
                    .withValues(alpha: _isHovered ? 0.18 : 0.06),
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
                  // Multi-step progressive optical refraction lenses (ZERO blur)
                  Positioned.fill(
                    child: LayoutBuilder(
                      builder: (context, constraints) {
                        final w = constraints.maxWidth;
                        final h = constraints.maxHeight;
                        if (w <= 4 || h <= 4) {
                          return const SizedBox.shrink();
                        }
                        if (w <= h * 1.45) {
                          return _CircularDropletLenses(width: w, height: h);
                        }
                        return _ProgressiveCapsuleLenses(width: w, height: h);
                      },
                    ),
                  ),
                  // Unified crystal surface gradient (no nested inner boxes)
                  Container(
                    padding: widget.padding,
                    decoration: BoxDecoration(
                      borderRadius: radius,
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: isDark
                            ? [
                                Colors.white.withValues(alpha: 0.12),
                                Colors.white.withValues(alpha: 0.015),
                                Colors.white.withValues(alpha: 0.02),
                                Colors.white.withValues(alpha: 0.08),
                              ]
                            : [
                                Colors.white.withValues(alpha: 0.36),
                                Colors.white.withValues(alpha: 0.06),
                                Colors.white.withValues(alpha: 0.08),
                                Colors.white.withValues(alpha: 0.24),
                              ],
                        stops: const [0.0, 0.22, 0.78, 1.0],
                      ),
                    ),
                    child: Stack(
                      children: [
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
                                      radius: 1.15,
                                      colors: [
                                        Colors.white.withValues(
                                            alpha: isDark ? 0.11 : 0.26),
                                        primaryColor.withValues(
                                            alpha: isDark ? 0.04 : 0.05),
                                        Colors.transparent,
                                      ],
                                      stops: const [0.0, 0.45, 1.0],
                                    ),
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
    );
  }
}

/// Progressive multi-step optical refraction bands along all 4 curved glass edges.
/// Varying scaleX (1.03 -> 1.10 -> 1.20) + scaleY (1.06 -> 0.58 -> 0.28 / -0.44)
/// visibly curves straight lines, text, and icons passing behind the glass pill.
class _ProgressiveCapsuleLenses extends StatelessWidget {
  final double width;
  final double height;

  const _ProgressiveCapsuleLenses({required this.width, required this.height});

  @override
  Widget build(BuildContext context) {
    final outerBevel = math.min(5.0, height * 0.10);
    final innerBevel = math.min(6.0, height * 0.12);
    final totalBevel = outerBevel + innerBevel;

    final outerCap = math.min(12.0, width * 0.07);
    final innerCap = math.min(14.0, width * 0.08);
    final totalCap = outerCap + innerCap;

    final midH = math.max(0.0, height - totalBevel * 2);
    final midW = math.max(0.0, width - totalCap * 2);

    return Stack(
      children: [
        // Top outer bevel: strong flare + compression
        Positioned(
          top: 0,
          left: 0,
          right: 0,
          height: outerBevel,
          child: const ClipRect(
            child: OpticalRefractionLens(
              scaleX: 1.18,
              scaleY: 0.28,
              anchorFraction: Offset(0.5, 0.0),
              child: SizedBox.expand(),
            ),
          ),
        ),
        // Top inner bevel transition
        Positioned(
          top: outerBevel,
          left: 0,
          right: 0,
          height: innerBevel,
          child: const ClipRect(
            child: OpticalRefractionLens(
              scaleX: 1.09,
              scaleY: 0.58,
              anchorFraction: Offset(0.5, 0.0),
              child: SizedBox.expand(),
            ),
          ),
        ),
        // Bottom outer bevel: reflected caustic edge
        Positioned(
          bottom: 0,
          left: 0,
          right: 0,
          height: outerBevel,
          child: const ClipRect(
            child: OpticalRefractionLens(
              scaleX: 1.18,
              scaleY: -0.44,
              anchorFraction: Offset(0.5, 1.0),
              child: SizedBox.expand(),
            ),
          ),
        ),
        // Bottom inner bevel transition
        Positioned(
          bottom: outerBevel,
          left: 0,
          right: 0,
          height: innerBevel,
          child: const ClipRect(
            child: OpticalRefractionLens(
              scaleX: 1.09,
              scaleY: 0.58,
              anchorFraction: Offset(0.5, 1.0),
              child: SizedBox.expand(),
            ),
          ),
        ),
        // Left curved end-cap (2 progressive steps)
        if (midH > 0) ...[
          Positioned(
            top: totalBevel,
            left: 0,
            width: outerCap,
            height: midH,
            child: const ClipRect(
              child: OpticalRefractionLens(
                scaleX: 0.34,
                scaleY: 1.18,
                anchorFraction: Offset(0.0, 0.5),
                child: SizedBox.expand(),
              ),
            ),
          ),
          Positioned(
            top: totalBevel,
            left: outerCap,
            width: innerCap,
            height: midH,
            child: const ClipRect(
              child: OpticalRefractionLens(
                scaleX: 0.68,
                scaleY: 1.10,
                anchorFraction: Offset(0.0, 0.5),
                child: SizedBox.expand(),
              ),
            ),
          ),
          // Right curved end-cap (2 progressive steps)
          Positioned(
            top: totalBevel,
            right: 0,
            width: outerCap,
            height: midH,
            child: const ClipRect(
              child: OpticalRefractionLens(
                scaleX: 0.34,
                scaleY: 1.18,
                anchorFraction: Offset(1.0, 0.5),
                child: SizedBox.expand(),
              ),
            ),
          ),
          Positioned(
            top: totalBevel,
            right: outerCap,
            width: innerCap,
            height: midH,
            child: const ClipRect(
              child: OpticalRefractionLens(
                scaleX: 0.68,
                scaleY: 1.10,
                anchorFraction: Offset(1.0, 0.5),
                child: SizedBox.expand(),
              ),
            ),
          ),
        ],
        // Center crystal lens (clear magnification, zero blur)
        if (midH > 0 && midW > 0)
          Positioned(
            top: totalBevel,
            left: totalCap,
            width: midW,
            height: midH,
            child: const ClipRect(
              child: OpticalRefractionLens(
                scaleX: 1.04,
                scaleY: 1.08,
                anchorFraction: Offset(0.5, 0.5),
                child: SizedBox.expand(),
              ),
            ),
          ),
      ],
    );
  }
}

class _CircularDropletLenses extends StatelessWidget {
  final double width;
  final double height;

  const _CircularDropletLenses({required this.width, required this.height});

  @override
  Widget build(BuildContext context) {
    final rim = math.min(width, height) * 0.20;
    final innerW = math.max(0.0, width - rim * 2);
    final innerH = math.max(0.0, height - rim * 2);

    return Stack(
      children: [
        Positioned.fill(
          child: ClipPath(
            clipper: _AnnularBevelClipper(inset: rim),
            child: const OpticalRefractionLens(
              scaleX: 0.62,
              scaleY: 0.62,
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
            child: const ClipOval(
              child: OpticalRefractionLens(
                scaleX: 1.15,
                scaleY: 1.15,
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
/// exact painted bounds (`offset & size`).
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

    // Single crisp outer specular glass rim (no second inner border container)
    final angle = (pointer.dx - 0.5) * 0.9;
    final rimPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.4
      ..shader = SweepGradient(
        center: Alignment((pointer.dx - 0.5) * 0.8, -0.3),
        transform: GradientRotation(-math.pi * 0.72 + angle),
        colors: isDark
            ? [
                Colors.white.withValues(alpha: isHovered ? 0.92 : 0.75),
                const Color(0xFF60A5FA).withValues(alpha: 0.55),
                Colors.white.withValues(alpha: 0.16),
                emberColor.withValues(alpha: 0.34),
                Colors.white.withValues(alpha: 0.52),
                Colors.white.withValues(alpha: isHovered ? 0.92 : 0.75),
              ]
            : [
                Colors.white.withValues(alpha: 0.98),
                const Color(0xFF3B82F6).withValues(alpha: 0.45),
                Colors.black.withValues(alpha: 0.10),
                Colors.white.withValues(alpha: 0.78),
                Colors.white.withValues(alpha: 0.98),
              ],
      ).createShader(rect);

    canvas.drawRRect(rrect, rimPaint);
  }

  @override
  bool shouldRepaint(covariant _LiquidGlassRimPainter oldDelegate) {
    return oldDelegate.borderRadius != borderRadius ||
        oldDelegate.isDark != isDark ||
        oldDelegate.isHovered != isHovered ||
        oldDelegate.pointer != pointer;
  }
}
