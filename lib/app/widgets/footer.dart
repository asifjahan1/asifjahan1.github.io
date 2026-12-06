import 'package:flutter/material.dart';
import 'package:portfolio_website/changes/links.dart';
import 'package:portfolio_website/core/color/colors.dart';
import 'package:portfolio_website/core/configs/configs.dart';
import 'package:portfolio_website/core/util/constants.dart';

class Footer extends StatelessWidget {
  const Footer({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      margin: const EdgeInsets.only(top: 28),
      padding: const EdgeInsets.symmetric(vertical: 22, horizontal: 16),
      width: double.infinity,
      decoration: BoxDecoration(
        border: Border(
          top: BorderSide(
            color: theme.textColor.withValues(alpha: 0.10),
          ),
        ),
      ),
      child: Center(
        child: Wrap(
          alignment: WrapAlignment.center,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            Text(
              "Developed by ",
              style: TextStyle(color: theme.textColor.withValues(alpha: 0.78)),
            ),
            InkWell(
              onTap: () => openURL(gitHub),
              child: const Text(
                "Asif",
                style: TextStyle(
                  fontWeight: FontWeight.w700,
                  color: primaryColor,
                ),
              ),
            ),
            Text(
              ' © ${DateTime.now().year}',
              style: TextStyle(color: theme.textColor.withValues(alpha: 0.78)),
            ),
          ],
        ),
      ),
    );
  }
}
