import 'package:animated_text_kit/animated_text_kit.dart';
import 'package:flutter/material.dart';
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

import 'widgets/animation_text.dart';

class HomeMobile extends StatelessWidget {
  const HomeMobile({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final scrollProvider = Provider.of<ScrollProvider>(context, listen: false);

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 6.w).copyWith(
        top: 96,
        bottom: 24,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(
            child: EntranceFader(
              offset: const Offset(0, 12),
              duration: const Duration(milliseconds: 500),
              child: const ZoomAnimations(diameter: 140),
            ),
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(24),
              color:
                  (isDark ? Colors.white : Colors.black).withValues(alpha: 0.06),
              border: Border.all(
                color: primaryColor.withValues(alpha: 0.35),
              ),
            ),
            child: Text(
              'FLUTTER · MOBILE · WEB',
              style: TextStyle(
                fontSize: 10.5,
                letterSpacing: 1.2,
                fontWeight: FontWeight.w600,
                color: isDark ? primaryColor : const Color(0xFF0F766E),
              ),
            ),
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Flexible(
                child: Text(
                  hellotag,
                  style: AppText.h3!.copyWith(
                    fontSize: 15,
                    color: theme.textColor.withValues(alpha: 0.85),
                  ),
                ),
              ),
              const SizedBox(width: 4),
              Image.asset(StaticImage.hi, height: 22),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            yourname,
            style: const TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.w700,
              height: 1.15,
            ),
          ),
          const SizedBox(height: 8),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              const Text(
                "A ",
                style: TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w400,
                ),
              ),
              Flexible(
                child: AnimatedTextKit(
                  animatedTexts: mobileList,
                  repeatForever: true,
                  isRepeatingAnimation: true,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            miniDescription,
            style: TextStyle(
              fontSize: 13.5,
              height: 1.5,
              color: theme.textColor.withValues(alpha: 0.72),
            ),
          ),
          const SizedBox(height: 18),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: [
              MagneticGlowButton(
                label: 'Download CV',
                icon: Icons.download_rounded,
                filled: true,
                height: 44,
                onTap: () => openURL(resume),
              ),
              MagneticGlowButton(
                label: '3D Stage',
                icon: Icons.view_in_ar_rounded,
                height: 44,
                onTap: () => scrollProvider.jumpTo(2),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
