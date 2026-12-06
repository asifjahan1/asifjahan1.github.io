import 'package:animated_text_kit/animated_text_kit.dart';
import 'package:flutter/material.dart';
import 'package:portfolio_website/app/sections/home/widgets/animation_text.dart';
import 'package:portfolio_website/app/widgets/magnetic_glow_button.dart';
import 'package:portfolio_website/changes/img.dart';
import 'package:portfolio_website/changes/links.dart';
import 'package:portfolio_website/changes/strings.dart';
import 'package:portfolio_website/core/animations/entrance_fader.dart';
import 'package:portfolio_website/core/animations/zoom_animation.dart';
import 'package:portfolio_website/core/color/colors.dart';
import 'package:portfolio_website/core/configs/configs.dart';
import 'package:portfolio_website/core/providers/scroll_provider.dart';
import 'package:portfolio_website/core/util/constants.dart';
import 'package:provider/provider.dart';
import 'package:sizer/sizer.dart';

class HomeDesktop extends StatelessWidget {
  const HomeDesktop({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final scrollProvider = Provider.of<ScrollProvider>(context, listen: false);
    final size = MediaQuery.of(context).size;

    return Container(
      constraints: BoxConstraints(minHeight: (size.height * 0.88).clamp(580.0, 820.0)),
      padding: EdgeInsets.symmetric(
        horizontal: size.width > 1240 ? 9.w : 6.w,
      ).copyWith(top: 105, bottom: 48),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            flex: 6,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                EntranceFader(
                  offset: const Offset(0, 16),
                  duration: const Duration(milliseconds: 500),
                  child: Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(30),
                      color: (isDark ? Colors.white : Colors.black)
                          .withValues(alpha: 0.06),
                      border: Border.all(
                        color: primaryColor.withValues(alpha: 0.4),
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          width: 8,
                          height: 8,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: primaryColor,
                            boxShadow: [
                              BoxShadow(
                                color: primaryColor.withValues(alpha: 0.8),
                                blurRadius: 8,
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          'FLUTTER · MOBILE · WEB ARCHITECT',
                          style: TextStyle(
                            fontSize: 11.5,
                            letterSpacing: 1.4,
                            fontWeight: FontWeight.w600,
                            color: isDark
                                ? primaryColor
                                : const Color(0xFF0F766E),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 18),
                EntranceFader(
                  offset: const Offset(0, 20),
                  delay: const Duration(milliseconds: 120),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Flexible(
                        child: Text(
                          hellotag,
                          style: TextStyle(
                            fontSize: 21,
                            fontWeight: FontWeight.w300,
                            color: theme.textColor.withValues(alpha: 0.85),
                          ),
                        ),
                      ),
                      const SizedBox(width: 6),
                      Image.asset(StaticImage.hi, height: 34),
                    ],
                  ),
                ),
                const SizedBox(height: 10),
                EntranceFader(
                  offset: const Offset(0, 24),
                  delay: const Duration(milliseconds: 220),
                  child: ShaderMask(
                    shaderCallback: (bounds) => LinearGradient(
                      colors: isDark
                          ? [
                              Colors.white,
                              const Color(0xFFE2E8F0),
                              primaryColor,
                            ]
                          : [
                              lightTextColor,
                              const Color(0xFF312E81),
                              const Color(0xFF0F766E),
                            ],
                    ).createShader(bounds),
                    child: Text(
                      yourname,
                      style: TextStyle(
                        fontSize: size.width > 1280 ? 54 : 44,
                        height: 1.12,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                EntranceFader(
                  offset: const Offset(0, 24),
                  delay: const Duration(milliseconds: 320),
                  child: Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(14),
                      gradient: LinearGradient(
                        colors: [
                          emberColor.withValues(alpha: isDark ? 0.14 : 0.08),
                          primaryColor.withValues(alpha: isDark ? 0.08 : 0.05),
                        ],
                      ),
                      border: Border.all(
                        color: (isDark ? Colors.white : Colors.black)
                            .withValues(alpha: 0.12),
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Text(
                          "A ",
                          style: TextStyle(
                            fontSize: 26,
                            fontWeight: FontWeight.w400,
                          ),
                        ),
                        Flexible(
                          child: AnimatedTextKit(
                            isRepeatingAnimation: true,
                            repeatForever: true,
                            animatedTexts: desktopList,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                EntranceFader(
                  offset: const Offset(0, 24),
                  delay: const Duration(milliseconds: 420),
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 560),
                    child: Text(
                      miniDescription,
                      style: TextStyle(
                        fontSize: 17,
                        height: 1.6,
                        fontWeight: FontWeight.w400,
                        color: theme.textColor.withValues(alpha: 0.72),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 28),
                EntranceFader(
                  offset: const Offset(0, 24),
                  delay: const Duration(milliseconds: 520),
                  child: Wrap(
                    spacing: 14,
                    runSpacing: 12,
                    children: [
                      MagneticGlowButton(
                        label: 'Download CV',
                        icon: Icons.download_rounded,
                        filled: true,
                        onTap: () => openURL(resume),
                      ),
                      MagneticGlowButton(
                        label: '3D Project Stage',
                        icon: Icons.view_in_ar_rounded,
                        onTap: () => scrollProvider.jumpTo(2),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 32),
                EntranceFader(
                  offset: const Offset(0, 20),
                  delay: const Duration(milliseconds: 620),
                  child: _HeroMetricsStrip(isDark: isDark),
                ),
              ],
            ),
          ),
          const SizedBox(width: 28),
          const Flexible(
            flex: 4,
            child: Center(child: ZoomAnimations()),
          ),
        ],
      ),
    );
  }
}

class _HeroMetricsStrip extends StatelessWidget {
  final bool isDark;
  const _HeroMetricsStrip({required this.isDark});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Wrap(
      spacing: 28,
      runSpacing: 14,
      children: [
        _MetricItem(value: '2+ Yrs', label: 'App Engineering', theme: theme),
        _MetricItem(value: '4+ Apps', label: 'Shipped Works', theme: theme),
        _MetricItem(
          value: '3 Targets',
          label: 'Android · iOS · Web',
          theme: theme,
        ),
      ],
    );
  }
}

class _MetricItem extends StatelessWidget {
  final String value;
  final String label;
  final ThemeData theme;

  const _MetricItem({
    required this.value,
    required this.label,
    required this.theme,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.only(left: 12),
      decoration: const BoxDecoration(
        border: Border(
          left: BorderSide(color: emberColor, width: 2.5),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            value,
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w700,
              color: theme.textColor,
            ),
          ),
          Text(
            label,
            style: TextStyle(
              fontSize: 12,
              color: theme.textColor.withValues(alpha: 0.62),
            ),
          ),
        ],
      ),
    );
  }
}
