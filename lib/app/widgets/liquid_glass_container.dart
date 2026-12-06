import 'dart:math' as math;
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:portfolio_website/core/color/colors.dart';

/// Provides the background [RepaintBoundary] key and repaint ticker to any
/// [LiquidGlassContainer] painted above it so the GLSL Liquid Glass shader
/// captures and refracts live pixels synchronously with zero stair-stepping.
class LiquidGlassBackdropScope extends InheritedWidget {
  final GlobalKey backdropKey;
  final Listenable? repaintListenable;

  const LiquidGlassBackdropScope({
    super.key,
    required this.backdropKey,
    this.repaintListenable,
    required super.child,
  });

  static LiquidGlassBackdropScope? maybeOf(BuildContext context) {
    return context
        .dependOnInheritedWidgetOfExactType<LiquidGlassBackdropScope>();
  }

  @override
  bool updateShouldNotify(covariant LiquidGlassBackdropScope oldWidget) {
    return oldWidget.backdropKey != backdropKey ||
        oldWidget.repaintListenable != repaintListenable;
  }
}

/// Single unified crystal-clear iOS-style Liquid Glass container with ZERO blur,
/// driven by a custom SDF FragmentShader (`shaders/liquid_glass.frag`) for smooth
/// continuous symmetric bevel refraction, chromatic prism dispersion, Fresnel rim,
/// and pointer sheen across both top and bottom edges.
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
  static ui.FragmentProgram? _cachedProgram;
  static Future<ui.FragmentProgram?>? _loadingProgram;

  bool _isHovered = false;
  Offset _pointer = const Offset(0.35, 0.25);

  @override
  void initState() {
    super.initState();
    _ensureShaderLoaded();
  }

  void _ensureShaderLoaded() {
    if (_cachedProgram != null) return;
    _loadingProgram ??=
        ui.FragmentProgram.fromAsset('shaders/liquid_glass.frag')
            .then<ui.FragmentProgram?>((program) {
      _cachedProgram = program;
      return program;
    }).catchError((Object error, StackTrace stackTrace) {
      _loadingProgram = null;
      debugPrint('LiquidGlass shader load failed: $error');
      return null;
    });
    _loadingProgram?.then((program) {
      if (program != null && mounted) setState(() {});
    });
  }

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
    final scope = LiquidGlassBackdropScope.maybeOf(context);
    final dpr = MediaQuery.maybeDevicePixelRatioOf(context) ?? 1.0;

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
              child: _LiquidGlassShaderSurface(
                program: _cachedProgram,
                backdropKey: scope?.backdropKey,
                repaintListenable: scope?.repaintListenable,
                borderRadius: widget.borderRadius,
                isDark: isDark,
                pointer: _pointer,
                devicePixelRatio: dpr,
                child: Container(
                  padding: widget.padding,
                  decoration: _cachedProgram == null || scope == null
                      ? BoxDecoration(
                          borderRadius: radius,
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: isDark
                                ? [
                                    Colors.white.withValues(alpha: 0.12),
                                    const Color(0xFF060914)
                                        .withValues(alpha: 0.20),
                                    Colors.white.withValues(alpha: 0.12),
                                  ]
                                : [
                                    Colors.white.withValues(alpha: 0.38),
                                    Colors.white.withValues(alpha: 0.18),
                                    Colors.white.withValues(alpha: 0.38),
                                  ],
                          ),
                        )
                      : null,
                  child: widget.child,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _LiquidGlassShaderSurface extends SingleChildRenderObjectWidget {
  final ui.FragmentProgram? program;
  final GlobalKey? backdropKey;
  final Listenable? repaintListenable;
  final double borderRadius;
  final bool isDark;
  final Offset pointer;
  final double devicePixelRatio;

  const _LiquidGlassShaderSurface({
    required this.program,
    required this.backdropKey,
    required this.repaintListenable,
    required this.borderRadius,
    required this.isDark,
    required this.pointer,
    required this.devicePixelRatio,
    required super.child,
  });

  @override
  RenderObject createRenderObject(BuildContext context) {
    return RenderLiquidGlassShader(
      program: program,
      backdropKey: backdropKey,
      repaintListenable: repaintListenable,
      borderRadius: borderRadius,
      isDark: isDark,
      pointer: pointer,
      devicePixelRatio: devicePixelRatio,
    );
  }

  @override
  void updateRenderObject(
    BuildContext context,
    covariant RenderLiquidGlassShader renderObject,
  ) {
    renderObject
      ..program = program
      ..backdropKey = backdropKey
      ..repaintListenable = repaintListenable
      ..borderRadius = borderRadius
      ..isDark = isDark
      ..pointer = pointer
      ..devicePixelRatio = devicePixelRatio;
  }
}

/// RenderObject that synchronously captures the backdrop [RenderRepaintBoundary]
/// and shades it using the custom Liquid Glass SDF fragment shader.
class RenderLiquidGlassShader extends RenderProxyBox {
  ui.FragmentProgram? _program;
  ui.FragmentShader? _shader;
  GlobalKey? _backdropKey;
  Listenable? _repaintListenable;
  double _borderRadius;
  bool _isDark;
  Offset _pointer;
  double _devicePixelRatio;

  ui.Image? _currentImage;
  ui.Image? _previousImage;
  Rect? _lastCaptureRect;
  Rect? _lastRectInBackdrop;
  bool _retryScheduled = false;

  /// Indicates whether the most recent paint pass executed the GLSL shader.
  bool didPaintShader = false;

  RenderLiquidGlassShader({
    required ui.FragmentProgram? program,
    required GlobalKey? backdropKey,
    required Listenable? repaintListenable,
    required double borderRadius,
    required bool isDark,
    required Offset pointer,
    required double devicePixelRatio,
  })  : _program = program,
        _backdropKey = backdropKey,
        _repaintListenable = repaintListenable,
        _borderRadius = borderRadius,
        _isDark = isDark,
        _pointer = pointer,
        _devicePixelRatio = devicePixelRatio {
    if (_program != null) {
      _shader = _program!.fragmentShader();
    }
  }

  set program(ui.FragmentProgram? value) {
    if (_program == value) return;
    _program = value;
    _shader?.dispose();
    _shader = value?.fragmentShader();
    markNeedsPaint();
  }

  set backdropKey(GlobalKey? value) {
    if (_backdropKey == value) return;
    _backdropKey = value;
    markNeedsPaint();
  }

  set repaintListenable(Listenable? value) {
    if (_repaintListenable == value) return;
    if (attached) {
      _repaintListenable?.removeListener(_onBackdropTick);
    }
    _repaintListenable = value;
    if (attached) {
      _repaintListenable?.addListener(_onBackdropTick);
    }
  }

  set borderRadius(double value) {
    if (_borderRadius == value) return;
    _borderRadius = value;
    markNeedsPaint();
  }

  set isDark(bool value) {
    if (_isDark == value) return;
    _isDark = value;
    markNeedsPaint();
  }

  set pointer(Offset value) {
    if (_pointer == value) return;
    _pointer = value;
    markNeedsPaint();
  }

  set devicePixelRatio(double value) {
    if (_devicePixelRatio == value) return;
    _devicePixelRatio = value;
    markNeedsPaint();
  }

  void _onBackdropTick() {
    markNeedsPaint();
  }

  @override
  void attach(PipelineOwner owner) {
    super.attach(owner);
    _repaintListenable?.addListener(_onBackdropTick);
  }

  @override
  void detach() {
    _repaintListenable?.removeListener(_onBackdropTick);
    super.detach();
  }

  @override
  void dispose() {
    _shader?.dispose();
    _shader = null;
    _currentImage?.dispose();
    _currentImage = null;
    _previousImage?.dispose();
    _previousImage = null;
    super.dispose();
  }

  void _scheduleRetryPaint() {
    if (_retryScheduled) return;
    _retryScheduled = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _retryScheduled = false;
      if (attached) markNeedsPaint();
    });
  }

  void _paintTranslucentFallback(Canvas canvas) {
    final rect = Offset.zero & size;
    final rrect = RRect.fromRectAndRadius(rect, Radius.circular(_borderRadius));
    final gradient = LinearGradient(
      begin: Alignment.topCenter,
      end: Alignment.bottomCenter,
      colors: _isDark
          ? [
              Colors.white.withValues(alpha: 0.12),
              const Color(0xFF060914).withValues(alpha: 0.20),
              Colors.white.withValues(alpha: 0.12),
            ]
          : [
              Colors.white.withValues(alpha: 0.38),
              Colors.white.withValues(alpha: 0.18),
              Colors.white.withValues(alpha: 0.38),
            ],
    );
    canvas.drawRRect(
      rrect,
      Paint()..shader = gradient.createShader(rect),
    );
  }

  @override
  void paint(PaintingContext context, Offset offset) {
    final shader = _shader;
    final boundary = _backdropKey?.currentContext?.findRenderObject();
    ui.Image? sampleImage;
    Rect? sampleCaptureRect;
    Rect? sampleRectInBackdrop;

    if (shader != null &&
        attached &&
        owner != null &&
        boundary is RenderRepaintBoundary &&
        boundary.attached &&
        boundary.owner == owner &&
        boundary.hasSize &&
        !size.isEmpty) {
      final transform = getTransformTo(boundary);
      final rectInBackdrop =
          MatrixUtils.transformRect(transform, Offset.zero & size);
      const margin = 24.0;
      final boundaryBounds = Offset.zero & boundary.size;
      final captureRect =
          rectInBackdrop.inflate(margin).intersect(boundaryBounds);

      if (!captureRect.isEmpty) {
        if (!boundary.debugNeedsPaint && boundary.layer is OffsetLayer) {
          final offsetLayer = boundary.layer! as OffsetLayer;
          final dpr = _devicePixelRatio.clamp(1.0, 2.0);
          try {
            final captured =
                offsetLayer.toImageSync(captureRect, pixelRatio: dpr);
            _previousImage?.dispose();
            _previousImage = _currentImage;
            _currentImage = captured;
            _lastCaptureRect = captureRect;
            _lastRectInBackdrop = rectInBackdrop;
          } catch (error) {
            debugPrint('LiquidGlass backdrop capture failed: $error');
            _scheduleRetryPaint();
          }
        } else {
          _scheduleRetryPaint();
        }

        if (_currentImage != null && _lastCaptureRect != null) {
          sampleImage = _currentImage;
          sampleCaptureRect = _lastCaptureRect;
          sampleRectInBackdrop =
              boundary.debugNeedsPaint && _lastRectInBackdrop != null
                  ? _lastRectInBackdrop!
                  : rectInBackdrop;
        }
      }
    }

    if (shader != null &&
        sampleImage != null &&
        sampleCaptureRect != null &&
        sampleRectInBackdrop != null) {
      final texOffset =
          sampleRectInBackdrop.topLeft - sampleCaptureRect.topLeft;
      final bevel = math.min(13.5, size.height * 0.26);

      shader
        ..setFloat(0, size.width)
        ..setFloat(1, size.height)
        ..setFloat(2, _borderRadius)
        ..setFloat(3, bevel)
        ..setFloat(4, 14.0)
        ..setFloat(5, 1.6)
        ..setFloat(6, sampleCaptureRect.width)
        ..setFloat(7, sampleCaptureRect.height)
        ..setFloat(8, texOffset.dx)
        ..setFloat(9, texOffset.dy)
        ..setFloat(10, _isDark ? 1.0 : 0.0)
        ..setFloat(11, _pointer.dx)
        ..setFloat(12, _pointer.dy)
        ..setImageSampler(0, sampleImage);

      context.canvas.save();
      context.canvas.translate(offset.dx, offset.dy);
      context.canvas.drawRect(Offset.zero & size, Paint()..shader = shader);
      context.canvas.restore();
      didPaintShader = true;
    } else {
      didPaintShader = false;
      if (_program != null && _backdropKey != null && !size.isEmpty) {
        context.canvas.save();
        context.canvas.translate(offset.dx, offset.dy);
        _paintTranslucentFallback(context.canvas);
        context.canvas.restore();
      }
    }

    super.paint(context, offset);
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

    final angle = (pointer.dx - 0.5) * 0.7;
    final rimPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.4
      ..shader = SweepGradient(
        center: Alignment((pointer.dx - 0.5) * 0.6, 0.0),
        transform: GradientRotation(-math.pi * 0.5 + angle),
        colors: isDark
            ? [
                Colors.white.withValues(alpha: isHovered ? 0.90 : 0.78),
                const Color(0xFF60A5FA).withValues(alpha: 0.58),
                Colors.white.withValues(alpha: 0.42),
                Colors.white.withValues(alpha: isHovered ? 0.88 : 0.76),
                emberColor.withValues(alpha: 0.40),
                const Color(0xFF60A5FA).withValues(alpha: 0.52),
                Colors.white.withValues(alpha: isHovered ? 0.90 : 0.78),
              ]
            : [
                Colors.white.withValues(alpha: 0.98),
                const Color(0xFF3B82F6).withValues(alpha: 0.46),
                Colors.white.withValues(alpha: 0.62),
                Colors.white.withValues(alpha: 0.96),
                const Color(0xFF3B82F6).withValues(alpha: 0.42),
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
