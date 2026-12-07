import 'package:flutter/material.dart';
import 'package:portfolio_website/app/sections/portfolio/widgets/portfolio_portal_stage.dart';
import 'package:portfolio_website/app/widgets/magnetic_glow_button.dart';
import 'package:portfolio_website/changes/links.dart';
import 'package:portfolio_website/core/util/constants.dart';

class Portfolio extends StatelessWidget {
  const Portfolio({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        const PortfolioPortalStage(),
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 28),
          child: MagneticGlowButton(
            label: 'See More',
            icon: Icons.open_in_new_rounded,
            onTap: () => openURL(gitHub),
          ),
        ),
      ],
    );
  }
}
