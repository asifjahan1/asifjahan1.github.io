import 'package:flutter/material.dart';
import 'package:portfolio_website/core/color/colors.dart';

/// Interactive 3D perspective tilt container with cursor-tracking specular sheen.
class HoloTiltCard extends StatefulWidget {
  final Widget Function(BuildContext context, bool isHovered) builder;
  final VoidCallback? onTap;
  final double borderRadius;
  final Color? glowColor;
  final double maxTilt;

  const HoloTiltCard({
    super.key,
    required this.builder,
    this.onTap,
    this.borderRadius = 20,
    this.glowColor,
    this.maxTilt = 0.14,
  });

  @override
  State<HoloTiltCard> createState() => _HoloTiltCardState();
}

class _HoloTiltCardState extends State<HoloTiltCard> {
  bool _isHovered = false;
  Offset _localNormalized = const Offset(0.5, 0.5);

  void _updatePointer(Offset localPos, Size size) {
    if (size.width <= 0 || size.height <= 0) return;
    setState(() {
      _localNormalized = Offset(
        (localPos.dx / size.width).clamp(0.0, 1.0),
        (localPos.dy / size.height).clamp(0.0, 1.0),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final tiltX = _isHovered ? (_localNormalized.dy - 0.5) * -widget.maxTilt : 0.0;
    final tiltY = _isHovered ? (_localNormalized.dx - 0.5) * widget.maxTilt : 0.0;
    final glow = widget.glowColor ?? primaryColor;

    return LayoutBuilder(
      builder: (context, constraints) {
        return MouseRegion(
          cursor: widget.onTap != null
              ? SystemMouseCursors.click
              : SystemMouseCursors.basic,
          onEnter: (_) => setState(() => _isHovered = true),
          onExit: (_) => setState(() {
            _isHovered = false;
            _localNormalized = const Offset(0.5, 0.5);
          }),
          onHover: (event) {
            final box = context.findRenderObject() as RenderBox?;
            if (box != null && box.hasSize) {
              _updatePointer(event.localPosition, box.size);
            }
          },
          child: GestureDetector(
            onTap: widget.onTap,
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
                    _isHovered ? 1.025 : 1.0,
                    _isHovered ? 1.025 : 1.0,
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
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 260),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(widget.borderRadius),
                  boxShadow: [
                    if (_isHovered)
                      BoxShadow(
                        color: glow.withValues(alpha: 0.35),
                        blurRadius: 28,
                        spreadRadius: 1,
                        offset: const Offset(0, 10),
                      )
                    else
                      blackColorShadow,
                  ],
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(widget.borderRadius),
                  child: Stack(
                    children: [
                      widget.builder(context, _isHovered),
                      if (_isHovered)
                        Positioned.fill(
                          child: IgnorePointer(
                            child: DecoratedBox(
                              decoration: BoxDecoration(
                                gradient: RadialGradient(
                                  center: Alignment(
                                    (_localNormalized.dx - 0.5) * 2,
                                    (_localNormalized.dy - 0.5) * 2,
                                  ),
                                  radius: 0.9,
                                  colors: [
                                    Colors.white.withValues(alpha: 0.18),
                                    glow.withValues(alpha: 0.05),
                                    Colors.transparent,
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
