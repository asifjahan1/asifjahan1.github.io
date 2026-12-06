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

class HomeTab extends StatelessWidget {
  const HomeTab({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final scrollProvider = Provider.of<ScrollProvider>(context, listen: false);

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 7.w).copyWith(
        top: 100,
        bottom: 36,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Expanded(
            flex: 6,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Flexible(
                      child: Text(
                        hellotag,
                        style: AppText.h3!.copyWith(
                          fontSize: 18,
                          color: theme.textColor.withValues(alpha: 0.85),
                        ),
                      ),
                    ),
                    const SizedBox(width: 6),
                    Image.asset(StaticImage.hi, height: 24),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  yourname,
                  style: const TextStyle(
                    fontSize: 36,
                    fontWeight: FontWeight.w700,
                    height: 1.15,
                  ),
                ),
                const SizedBox(height: 10),
                EntranceFader(
                  offset: const Offset(-10, 0),
                  delay: const Duration(milliseconds: 200),
                  duration: const Duration(milliseconds: 600),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      const Text(
                        "A ",
                        style: TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.w400,
                        ),
                      ),
                      Flexible(
                        child: AnimatedTextKit(
                          animatedTexts: tabList,
                          isRepeatingAnimation: true,
                          repeatForever: true,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),
                Text(
                  miniDescription,
                  style: TextStyle(
                    fontSize: 15,
                    height: 1.55,
                    fontWeight: FontWeight.w300,
                    color: theme.textColor.withValues(alpha: 0.72),
                  ),
                ),
                const SizedBox(height: 22),
                Wrap(
                  spacing: 12,
                  runSpacing: 10,
                  children: [
                    MagneticGlowButton(
                      label: 'Download CV',
                      icon: Icons.download_rounded,
                      filled: true,
                      height: 46,
                      onTap: () => openURL(resume),
                    ),
                    MagneticGlowButton(
                      label: '3D Stage',
                      icon: Icons.view_in_ar_rounded,
                      height: 46,
                      onTap: () => scrollProvider.jumpTo(2),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                Container(
                  padding: const EdgeInsets.only(left: 10),
                  decoration: BoxDecoration(
                    border: Border(
                      left: BorderSide(
                        color: isDark ? emberColor : primaryColor,
                        width: 2.5,
                      ),
                    ),
                  ),
                  child: Text(
                    '2+ Yrs Experience · 4+ Shipped Flutter Apps',
                    style: TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w500,
                      color: theme.textColor.withValues(alpha: 0.7),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 16),
          const Flexible(
            flex: 4,
            child: Center(child: ZoomAnimations()),
          ),
        ],
      ),
    );
  }
}
