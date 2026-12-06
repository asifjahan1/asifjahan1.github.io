import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:portfolio_website/changes/img.dart';
import 'package:portfolio_website/core/color/colors.dart';

class ZoomAnimations extends StatefulWidget {
  final double? diameter;

  const ZoomAnimations({super.key, this.diameter});

  @override
  State<ZoomAnimations> createState() => _ZoomAnimationsState();
}

class _ZoomAnimationsState extends State<ZoomAnimations>
    with TickerProviderStateMixin {
  late final AnimationController _entranceController;
  late final AnimationController _orbitController;
  late final AnimationController _floatController;
  late final Animation<double> _scaleAnimation;
  late final Animation<AlignmentGeometry> _alignAnimation;

  bool _isHovered = false;
  Offset _pointer = const Offset(0.5, 0.5);

  @override
  void initState() {
    super.initState();
    _entranceController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1400),
    );
    _scaleAnimation = CurvedAnimation(
      parent: _entranceController,
      curve: Curves.easeOutBack,
    );
    _entranceController.forward();

    _orbitController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 14),
    )..repeat();

    _floatController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 3400),
    )..repeat(reverse: true);

    _alignAnimation = Tween<AlignmentGeometry>(
      begin: const Alignment(0, -0.35),
      end: const Alignment(0, 0.35),
    ).animate(
      CurvedAnimation(
        parent: _floatController,
        curve: Curves.easeInOutCubic,
      ),
    );
  }

  @override
  void dispose() {
    _entranceController.dispose();
    _orbitController.dispose();
    _floatController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final baseDiameter = widget.diameter ??
        (size.width >= 1024
            ? (size.width * 0.24).clamp(240.0, 340.0)
            : size.width >= 600
                ? (size.width * 0.26).clamp(170.0, 230.0)
                : (size.width * 0.28).clamp(108.0, 145.0));

    final tiltX = _isHovered ? (_pointer.dy - 0.5) * -0.22 : 0.0;
    final tiltY = _isHovered ? (_pointer.dx - 0.5) * 0.22 : 0.0;

    return MouseRegion(
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() {
        _isHovered = false;
        _pointer = const Offset(0.5, 0.5);
      }),
      onHover: (event) {
        final box = context.findRenderObject() as RenderBox?;
        if (box != null && box.hasSize) {
          setState(() {
            _pointer = Offset(
              (event.localPosition.dx / box.size.width).clamp(0.0, 1.0),
              (event.localPosition.dy / box.size.height).clamp(0.0, 1.0),
            );
          });
        }
      },
      child: SizedBox(
        width: baseDiameter * 1.24,
        height: baseDiameter * 1.28,
        child: AlignTransition(
          alignment: _alignAnimation,
          child: ScaleTransition(
            scale: _scaleAnimation,
            child: TweenAnimationBuilder<Matrix4>(
              duration: const Duration(milliseconds: 220),
              curve: Curves.easeOutCubic,
              tween: Matrix4Tween(
                begin: Matrix4.identity(),
                end: Matrix4.identity()
                  ..setEntry(3, 2, 0.0012)
                  ..rotateX(tiltX)
                  ..rotateY(tiltY)
                  ..scaleByDouble(
                    _isHovered ? 1.05 : 1.0,
                    _isHovered ? 1.05 : 1.0,
                    1.0,
                    1.0,
                  ),
              ),
              builder: (context, transform, child) {
                return Transform(
                  alignment: Alignment.center,
                  transform: transform,
                  child: child,
                );
              },
              child: AnimatedBuilder(
                animation: _orbitController,
                builder: (context, child) {
                  return CustomPaint(
                    painter: _OrbitalHaloPainter(
                      progress: _orbitController.value,
                      isHovered: _isHovered,
                    ),
                    child: Padding(
                      padding: EdgeInsets.all(baseDiameter * 0.1),
                      child: child,
                    ),
                  );
                },
                child: Container(
                  width: baseDiameter,
                  height: baseDiameter,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: const LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [emberColor, secondaryColor, primaryColor],
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: primaryColor.withValues(alpha: 0.35),
                        blurRadius: 32,
                        spreadRadius: 2,
                      ),
                      BoxShadow(
                        color: emberColor.withValues(alpha: 0.25),
                        blurRadius: 42,
                        offset: const Offset(-10, 12),
                      ),
                    ],
                  ),
                  padding: const EdgeInsets.all(3.5),
                  child: ClipOval(
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        Container(color: const Color(0xFF0A0D18)),
                        Image.asset(
                          StaticImage.profile,
                          fit: BoxFit.cover,
                          alignment: Alignment.topCenter,
                        ),
                        // Subtle edge blend & rim lighting
                        DecoratedBox(
                          decoration: BoxDecoration(
                            gradient: RadialGradient(
                              radius: 0.92,
                              colors: [
                                Colors.transparent,
                                Colors.transparent,
                                const Color(0xFF070A14).withValues(alpha: 0.55),
                              ],
                              stops: const [0.0, 0.72, 1.0],
                            ),
                          ),
                        ),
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

class _OrbitalHaloPainter extends CustomPainter {
  final double progress;
  final bool isHovered;

  const _OrbitalHaloPainter({
    required this.progress,
    required this.isHovered,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final outerRadius = math.min(size.width, size.height) / 2;
    final angle = progress * 2 * math.pi;

    // Subtle concentric dashed/arc ring
    final ringPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = isHovered ? 2.2 : 1.5
      ..shader = SweepGradient(
        transform: GradientRotation(angle),
        colors: [
          primaryColor.withValues(alpha: 0.0),
          primaryColor,
          emberColor,
          secondaryColor.withValues(alpha: 0.0),
        ],
        stops: const [0.0, 0.35, 0.7, 1.0],
      ).createShader(Rect.fromCircle(center: center, radius: outerRadius));

    canvas.drawCircle(center, outerRadius * 0.97, ringPaint);

    final innerArcPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2
      ..color = emberColor.withValues(alpha: 0.45);

    canvas.drawArc(
      Rect.fromCircle(center: center, radius: outerRadius * 0.91),
      -angle,
      math.pi * 0.75,
      false,
      innerArcPaint,
    );
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: outerRadius * 0.91),
      -angle + math.pi,
      math.pi * 0.55,
      false,
      innerArcPaint..color = primaryColor.withValues(alpha: 0.45),
    );

    // Orbiting satellite nodes
    final sat1 = Offset(
      center.dx + math.cos(angle) * outerRadius * 0.97,
      center.dy + math.sin(angle) * outerRadius * 0.97,
    );
    final sat2 = Offset(
      center.dx + math.cos(-angle + math.pi * 0.6) * outerRadius * 0.91,
      center.dy + math.sin(-angle + math.pi * 0.6) * outerRadius * 0.91,
    );

    canvas.drawCircle(
      sat1,
      4.5,
      Paint()..color = primaryColor,
    );
    canvas.drawCircle(
      sat1,
      10,
      Paint()..color = primaryColor.withValues(alpha: 0.35),
    );
    canvas.drawCircle(
      sat2,
      3.5,
      Paint()..color = emberColor,
    );
  }

  @override
  bool shouldRepaint(covariant _OrbitalHaloPainter oldDelegate) {
    return oldDelegate.progress != progress ||
        oldDelegate.isHovered != isHovered;
  }
}
