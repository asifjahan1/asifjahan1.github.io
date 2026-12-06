import 'package:flutter/material.dart';
import 'package:portfolio_website/core/animations/entrance_fader.dart';
import 'package:portfolio_website/core/color/colors.dart';
import 'package:portfolio_website/core/configs/configs.dart';
import 'package:portfolio_website/core/providers/scroll_provider.dart';
import 'package:provider/provider.dart';

class NavBarActionButton extends StatelessWidget {
  final String label;
  final int index;
  final bool isActive;
  final bool isHovered;
  final ValueChanged<bool>? onHoverChanged;

  const NavBarActionButton({
    super.key,
    required this.label,
    required this.index,
    this.isActive = false,
    this.isHovered = false,
    this.onHoverChanged,
  });

  @override
  Widget build(BuildContext context) {
    final scrollProvider = Provider.of<ScrollProvider>(context, listen: false);
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final highlighted = isHovered || isActive;

    return EntranceFader(
      offset: const Offset(0, -10),
      delay: Duration(milliseconds: 100 + index * 70),
      duration: const Duration(milliseconds: 350),
      child: MouseRegion(
        cursor: SystemMouseCursors.click,
        onEnter: (_) => onHoverChanged?.call(true),
        onExit: (_) => onHoverChanged?.call(false),
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: () => scrollProvider.jumpTo(index),
          child: Center(
            child: AnimatedDefaultTextStyle(
              duration: const Duration(milliseconds: 200),
              style: TextStyle(
                fontFamily: 'Poppins',
                fontSize: 13,
                letterSpacing: 0.9,
                fontWeight: highlighted ? FontWeight.w700 : FontWeight.w500,
                color: highlighted
                    ? (isDark ? Colors.white : const Color(0xFF0F172A))
                    : theme.textColor.withValues(alpha: isDark ? 0.78 : 0.72),
                shadows: isDark && highlighted
                    ? [
                        Shadow(
                          color: primaryColor.withValues(alpha: 0.55),
                          blurRadius: 10,
                        ),
                      ]
                    : null,
              ),
              child: Text(label),
            ),
          ),
        ),
      ),
    );
  }
}
