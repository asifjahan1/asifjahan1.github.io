import 'package:flutter/material.dart';
import 'package:portfolio_website/app/sections/portfolio/widgets/portfolio_portal_stage.dart';

class HomePage extends StatelessWidget {
  final Key? worksAnchorKey;

  const HomePage({super.key, this.worksAnchorKey});

  @override
  Widget build(BuildContext context) {
    return PortfolioPortalStage(worksAnchorKey: worksAnchorKey);
  }
}
