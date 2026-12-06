import 'package:flutter/material.dart';
import 'package:portfolio_website/core/color/colors.dart';

class MagneticGlowButton extends StatefulWidget {
  final String label;
  final VoidCallback onTap;
  final IconData? icon;
  final bool filled;
  final double height;

  const MagneticGlowButton({
    super.key,
    required this.label,
    required this.onTap,
    this.icon,
    this.filled = false,
    this.height = 50,
  });

  @override
  State<MagneticGlowButton> createState() => _MagneticGlowButtonState();
}

class _MagneticGlowButtonState extends State<MagneticGlowButton>
    with SingleTickerProviderStateMixin {
  bool _isHovered = false;
  late final AnimationController _sheenController;

  @override
  void initState() {
    super.initState();
    _sheenController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2200),
    )..repeat();
  }

  @override
  void dispose() {
    _sheenController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final borderRadius = BorderRadius.circular(14);

    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      child: GestureDetector(
        onTap: widget.onTap,
        child: AnimatedScale(
          scale: _isHovered ? 1.04 : 1.0,
          duration: const Duration(milliseconds: 180),
          curve: Curves.easeOutCubic,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 240),
            height: widget.height,
            padding: const EdgeInsets.symmetric(horizontal: 22),
            decoration: BoxDecoration(
              borderRadius: borderRadius,
              gradient: widget.filled || _isHovered
                  ? emberCyanGradient
                  : LinearGradient(
                      colors: [
                        (isDark ? Colors.white : Colors.black)
                            .withValues(alpha: 0.08),
                        (isDark ? Colors.white : Colors.black)
                            .withValues(alpha: 0.03),
                      ],
                    ),
              border: Border.all(
                color: _isHovered
                    ? primaryColor
                    : (isDark ? Colors.white : Colors.black)
                        .withValues(alpha: 0.24),
                width: 1.4,
              ),
              boxShadow: [
                if (_isHovered || widget.filled)
                  BoxShadow(
                    color: (_isHovered ? primaryColor : emberColor)
                        .withValues(alpha: 0.35),
                    blurRadius: _isHovered ? 24 : 14,
                    offset: const Offset(0, 6),
                  ),
              ],
            ),
            child: ClipRRect(
              borderRadius: borderRadius,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  if (_isHovered || widget.filled)
                    AnimatedBuilder(
                      animation: _sheenController,
                      builder: (context, _) {
                        final shift = _sheenController.value * 3.0 - 1.5;
                        return Positioned.fill(
                          child: IgnorePointer(
                            child: Transform.translate(
                              offset: Offset(shift * 120, 0),
                              child: Container(
                                width: 48,
                                decoration: BoxDecoration(
                                  gradient: LinearGradient(
                                    colors: [
                                      Colors.white.withValues(alpha: 0),
                                      Colors.white.withValues(alpha: 0.25),
                                      Colors.white.withValues(alpha: 0),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        widget.label.toUpperCase(),
                        style: TextStyle(
                          fontSize: 13.5,
                          letterSpacing: 1.2,
                          fontWeight: FontWeight.w700,
                          color: widget.filled || _isHovered
                              ? Colors.white
                              : (isDark ? Colors.white : lightTextColor),
                        ),
                      ),
                      if (widget.icon != null) ...[
                        const SizedBox(width: 8),
                        Icon(
                          widget.icon,
                          size: 17,
                          color: widget.filled || _isHovered
                              ? Colors.white
                              : (isDark ? Colors.white : lightTextColor),
                        ),
                      ],
                    ],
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
