import 'dart:math' as math;
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:portfolio_website/core/color/colors.dart';

/// Single unified crystal-clear iOS-style Liquid Glass container with ZERO blur
/// and smooth non-inverted convex optical refraction (`ImageFilter.matrix`),
/// subtle glass legibility tint, chromatic outer rim light, and pointer-reactive glow.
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
                  // Smooth continuous convex optical refraction lenses (ZERO blur)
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
                        return _SmoothCapsuleLenses(width: w, height: h);
                      },
                    ),
                  ),
                  // Unified crystal surface tint & specular meniscus shading
                  Container(
                    padding: widget.padding,
                    decoration: BoxDecoration(
                      borderRadius: radius,
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: isDark
                            ? [
                                Colors.white.withValues(alpha: 0.14),
                                const Color(0xFF060914).withValues(alpha: 0.22),
                                const Color(0xFF060914).withValues(alpha: 0.24),
                                Colors.white.withValues(alpha: 0.10),
                              ]
                            : [
                                Colors.white.withValues(alpha: 0.48),
                                Colors.white.withValues(alpha: 0.22),
                                Colors.white.withValues(alpha: 0.24),
                                Colors.white.withValues(alpha: 0.36),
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

/// Smooth convex optical refraction bands without negative inversion or wide
/// horizontal tearing: `scaleX = 1.0` across the main span so letters stay
/// vertically aligned, while vertical `scaleY` gently intensifies from center
/// (`1.03x`) toward the top/bottom curved rims (`1.12x` -> `1.22x`) around the
/// capsule's vertical centerline, and left/right caps gently curve outward
/// around their own inner edges.
class _SmoothCapsuleLenses extends StatelessWidget {
  final double width;
  final double height;

  const _SmoothCapsuleLenses({required this.width, required this.height});

  @override
  Widget build(BuildContext context) {
    final outerBevel = math.min(5.0, height * 0.09);
    final innerBevel = math.min(7.0, height * 0.13);
    final totalBevel = outerBevel + innerBevel;

    final cap = math.min(20.0, width * 0.06);
    final midH = math.max(0.0, height - totalBevel * 2);
    final midW = math.max(0.0, width - cap * 2);

    // Express anchorFraction relative to each band's height so EVERY vertical band
    // shares the EXACT same vertical centerline of the capsule (y = height / 2).
    final outerTopAnchorY = outerBevel > 0 ? (height / 2) / outerBevel : 0.5;
    final innerTopAnchorY =
        innerBevel > 0 ? ((height / 2) - outerBevel) / innerBevel : 0.5;
    final innerBotAnchorY = innerBevel > 0
        ? (-(height / 2 - totalBevel)) / innerBevel
        : 0.5;
    final outerBotAnchorY =
        outerBevel > 0 ? (-(height / 2 - outerBevel)) / outerBevel : 0.5;

    return Stack(
      children: [
        // Top outer curved rim (1.22x convex flare, zero horizontal tear)
        Positioned(
          top: 0,
          left: 0,
          right: 0,
          height: outerBevel,
          child: ClipRect(
            child: OpticalRefractionLens(
              scaleX: 1.0,
              scaleY: 1.22,
              anchorFraction: Offset(0.5, outerTopAnchorY),
              child: const SizedBox.expand(),
            ),
          ),
        ),
        // Top inner transition (1.12x)
        Positioned(
          top: outerBevel,
          left: 0,
          right: 0,
          height: innerBevel,
          child: ClipRect(
            child: OpticalRefractionLens(
              scaleX: 1.0,
              scaleY: 1.12,
              anchorFraction: Offset(0.5, innerTopAnchorY),
              child: const SizedBox.expand(),
            ),
          ),
        ),
        // Bottom inner transition (1.12x)
        Positioned(
          bottom: outerBevel,
          left: 0,
          right: 0,
          height: innerBevel,
          child: ClipRect(
            child: OpticalRefractionLens(
              scaleX: 1.0,
              scaleY: 1.12,
              anchorFraction: Offset(0.5, innerBotAnchorY),
              child: const SizedBox.expand(),
            ),
          ),
        ),
        // Bottom outer curved rim (1.22x convex flare, right-side up!)
        Positioned(
          bottom: 0,
          left: 0,
          right: 0,
          height: outerBevel,
          child: ClipRect(
            child: OpticalRefractionLens(
              scaleX: 1.0,
              scaleY: 1.22,
              anchorFraction: Offset(0.5, outerBotAnchorY),
              child: const SizedBox.expand(),
            ),
          ),
        ),
        // Left rounded end-cap anchored at inner cap boundary (max 2-3px curve)
        if (midH > 0) ...[
          Positioned(
            top: totalBevel,
            left: 0,
            width: cap,
            height: midH,
            child: const ClipRect(
              child: OpticalRefractionLens(
                scaleX: 1.14,
                scaleY: 1.04,
                anchorFraction: Offset(1.0, 0.5),
                child: SizedBox.expand(),
              ),
            ),
          ),
          // Right rounded end-cap anchored at inner cap boundary
          Positioned(
            top: totalBevel,
            right: 0,
            width: cap,
            height: midH,
            child: const ClipRect(
              child: OpticalRefractionLens(
                scaleX: 1.14,
                scaleY: 1.04,
                anchorFraction: Offset(0.0, 0.5),
                child: SizedBox.expand(),
              ),
            ),
          ),
        ],
        // Center crystal glass core (subtle 1.04x lens magnification)
        if (midH > 0 && midW > 0)
          Positioned(
            top: totalBevel,
            left: cap,
            width: midW,
            height: midH,
            child: const ClipRect(
              child: OpticalRefractionLens(
                scaleX: 1.0,
                scaleY: 1.04,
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
              scaleX: 1.18,
              scaleY: 1.18,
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
                scaleX: 1.06,
                scaleY: 1.06,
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
