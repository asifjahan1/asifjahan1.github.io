import 'package:flutter/material.dart';
import 'package:portfolio_website/app/sections/portfolio/widgets/spatial_project_theater.dart';
import 'package:portfolio_website/app/widgets/custom_text_heading.dart';
import 'package:portfolio_website/app/widgets/magnetic_glow_button.dart';
import 'package:portfolio_website/changes/links.dart';
import 'package:portfolio_website/changes/strings.dart';
import 'package:portfolio_website/core/util/constants.dart';
import 'package:sizer/sizer.dart';

class PortfolioMobileTab extends StatelessWidget {
  const PortfolioMobileTab({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 5.w).copyWith(
        top: 24,
        bottom: 36,
      ),
      child: Column(
        children: [
          const CustomSectionHeading(text: "\nProjects"),
          const SizedBox(height: 10),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 4.w),
            child: CustomSectionSubHeading(text: protfolioSubHeading),
          ),
          const SizedBox(height: 20),
          const SpatialProjectTheater(),
          const SizedBox(height: 20),
          MagneticGlowButton(
            label: 'See More',
            icon: Icons.open_in_new_rounded,
            height: 44,
            onTap: () => openURL(gitHub),
          ),
        ],
      ),
    );
  }
}
