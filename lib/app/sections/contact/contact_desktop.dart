import 'package:flutter/material.dart';
import 'package:portfolio_website/app/utils/contact_utils.dart';
import 'package:portfolio_website/app/widgets/custom_text_heading.dart';
import 'package:portfolio_website/app/widgets/fluted_glass_overlay.dart';
import 'package:portfolio_website/app/widgets/magnetic_glow_button.dart';
import 'package:portfolio_website/changes/links.dart';
import 'package:portfolio_website/changes/strings.dart';
import 'package:portfolio_website/core/color/colors.dart';
import 'package:portfolio_website/core/configs/configs.dart';
import 'package:portfolio_website/core/util/constants.dart';
import 'package:sizer/sizer.dart';

class ContactDesktop extends StatelessWidget {
  const ContactDesktop({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final size = MediaQuery.of(context).size;

    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: size.width > 1240 ? size.width * 0.1 : size.width * 0.06,
      ).copyWith(top: 24, bottom: 24),
      child: Column(
        children: [
          const CustomSectionHeading(text: "\nGet in Touch"),
          const SizedBox(height: 10),
          const CustomSectionSubHeading(
            text:
                "If you want to hire me, you can contact me at the links below.",
          ),
          SizedBox(height: 2.5.w),
          Container(
            decoration: BoxDecoration(
              gradient: theme.contactCard,
              borderRadius: BorderRadius.circular(28),
              border: Border.all(
                color: primaryColor.withValues(alpha: isDark ? 0.28 : 0.35),
                width: 1.4,
              ),
              boxShadow: [
                BoxShadow(
                  color: primaryColor.withValues(alpha: isDark ? 0.14 : 0.08),
                  blurRadius: 36,
                  offset: const Offset(0, 12),
                ),
              ],
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(27),
              child: Stack(
                children: [
                  Positioned(
                    top: 0,
                    bottom: 0,
                    right: 0,
                    width: 130,
                    child: FlutedGlassOverlay(
                      ribCount: 12,
                      intensity: 0.14,
                      child: Container(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.centerLeft,
                            end: Alignment.centerRight,
                            colors: [
                              Colors.transparent,
                              emberColor.withValues(alpha: 0.12),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                  Padding(
                    padding: EdgeInsets.all(size.width * 0.045)
                        .copyWith(bottom: 24),
                    child: Column(
                      children: [
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    contactHeadding,
                                    style: TextStyle(
                                      height: 1.15,
                                      fontSize: (size.width * 0.03).clamp(
                                        26.0,
                                        40.0,
                                      ),
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  Text(
                                    contactSubHeadding,
                                    style: TextStyle(
                                      fontSize: 16,
                                      color:
                                          theme.textColor.withValues(alpha: 0.72),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 20),
                            MagneticGlowButton(
                              label: 'Hire!',
                              icon: Icons.bolt_rounded,
                              filled: true,
                              onTap: () => openURL(whatsapp),
                            ),
                          ],
                        ),
                        const SizedBox(height: 24),
                        Container(
                          height: 1,
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              colors: [
                                Colors.transparent,
                                primaryColor.withValues(alpha: 0.45),
                                emberColor.withValues(alpha: 0.45),
                                Colors.transparent,
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(height: 22),
                        Wrap(
                          alignment: WrapAlignment.center,
                          spacing: 14,
                          runSpacing: 14,
                          children: contactUtils
                              .map((contact) => _SocialOrb(contact: contact))
                              .toList(),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SocialOrb extends StatefulWidget {
  final ContactUtils contact;
  const _SocialOrb({required this.contact});

  @override
  State<_SocialOrb> createState() => _SocialOrbState();
}

class _SocialOrbState extends State<_SocialOrb> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: GestureDetector(
        onTap: () => openURL(widget.contact.url),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 220),
          transform: Matrix4.translationValues(0, _hovered ? -4 : 0, 0),
          width: 52,
          height: 52,
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: _hovered ? emberCyanGradient : null,
            color: _hovered
                ? null
                : (isDark ? Colors.white : Colors.black)
                    .withValues(alpha: 0.07),
            border: Border.all(
              color: _hovered
                  ? primaryColor
                  : (isDark ? Colors.white : Colors.black)
                      .withValues(alpha: 0.16),
            ),
            boxShadow: _hovered
                ? [
                    BoxShadow(
                      color: primaryColor.withValues(alpha: 0.35),
                      blurRadius: 18,
                    ),
                  ]
                : null,
          ),
          child: Image.network(
            widget.contact.icon,
            color: _hovered ? Colors.white : theme.textColor,
            errorBuilder: (_, __, ___) => Icon(
              Icons.link_rounded,
              color: _hovered ? Colors.white : theme.textColor,
            ),
          ),
        ),
      ),
    );
  }
}
