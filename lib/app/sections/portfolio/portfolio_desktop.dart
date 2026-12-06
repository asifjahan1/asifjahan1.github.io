import 'package:flutter/material.dart';
import 'package:portfolio_website/app/sections/portfolio/widgets/spatial_project_theater.dart';
import 'package:portfolio_website/app/widgets/custom_text_heading.dart';
import 'package:portfolio_website/app/widgets/magnetic_glow_button.dart';
import 'package:portfolio_website/changes/links.dart';
import 'package:portfolio_website/changes/strings.dart';
import 'package:portfolio_website/core/util/constants.dart';
import 'package:sizer/sizer.dart';

class PortfolioDesktop extends StatefulWidget {
  const PortfolioDesktop({super.key});

  @override
  State<PortfolioDesktop> createState() => _PortfolioDesktopState();
}

class _PortfolioDesktopState extends State<PortfolioDesktop> {
  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: size.width > 1240 ? size.width * 0.08 : size.width * 0.05,
      ).copyWith(top: 40, bottom: 56),
      child: Column(
        children: [
          const CustomSectionHeading(text: "\nProjects"),
          const SizedBox(height: 10),
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 720),
            child: CustomSectionSubHeading(text: protfolioSubHeading),
          ),
          SizedBox(height: 2.5.w),
          const SpatialProjectTheater(),
          SizedBox(height: 2.5.w),
          MagneticGlowButton(
            label: 'See More',
            icon: Icons.open_in_new_rounded,
            onTap: () => openURL(gitHub),
          ),
        ],
      ),
    );
  }
}
