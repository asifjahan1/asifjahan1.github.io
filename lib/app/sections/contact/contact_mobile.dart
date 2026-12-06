import 'package:flutter/material.dart';
import 'package:portfolio_website/app/utils/contact_utils.dart';
import 'package:portfolio_website/app/widgets/custom_text_heading.dart';
import 'package:portfolio_website/app/widgets/magnetic_glow_button.dart';
import 'package:portfolio_website/changes/links.dart';
import 'package:portfolio_website/changes/strings.dart';
import 'package:portfolio_website/core/color/colors.dart';
import 'package:portfolio_website/core/configs/configs.dart';
import 'package:portfolio_website/core/util/constants.dart';
import 'package:sizer/sizer.dart';

class ContactMobileTab extends StatelessWidget {
  const ContactMobileTab({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 6.w).copyWith(
        top: 24,
        bottom: 24,
      ),
      child: Container(
        padding: const EdgeInsets.all(22),
        decoration: BoxDecoration(
          gradient: theme.contactCard,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(
            color: primaryColor.withValues(alpha: 0.3),
          ),
        ),
        child: Column(
          children: [
            CustomSectionHeading(text: contactHeadding),
            const SizedBox(height: 10),
            CustomSectionSubHeading(text: contactSubHeadding),
            const SizedBox(height: 18),
            MagneticGlowButton(
              label: 'Hire!',
              icon: Icons.bolt_rounded,
              filled: true,
              height: 44,
              onTap: () => openURL(whatsapp),
            ),
            const SizedBox(height: 22),
            Wrap(
              alignment: WrapAlignment.center,
              spacing: 12,
              runSpacing: 12,
              children: contactUtils
                  .map(
                    (contact) => InkWell(
                      borderRadius: BorderRadius.circular(24),
                      onTap: () => openURL(contact.url),
                      child: Container(
                        width: 44,
                        height: 44,
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: (isDark ? Colors.white : Colors.black)
                              .withValues(alpha: 0.07),
                          border: Border.all(
                            color: (isDark ? Colors.white : Colors.black)
                                .withValues(alpha: 0.14),
                          ),
                        ),
                        child: Image.network(
                          contact.icon,
                          color: theme.textColor,
                          errorBuilder: (_, __, ___) => Icon(
                            Icons.link_rounded,
                            color: theme.textColor,
                          ),
                        ),
                      ),
                    ),
                  )
                  .toList(),
            ),
          ],
        ),
      ),
    );
  }
}
