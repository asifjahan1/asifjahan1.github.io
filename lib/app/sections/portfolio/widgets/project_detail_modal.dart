import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:portfolio_website/app/utils/project_utils.dart';
import 'package:portfolio_website/app/widgets/fluted_glass_overlay.dart';
import 'package:portfolio_website/app/widgets/magnetic_glow_button.dart';
import 'package:portfolio_website/core/color/colors.dart';
import 'package:portfolio_website/core/configs/configs.dart';
import 'package:portfolio_website/core/util/constants.dart';

class ProjectDetailModal extends StatefulWidget {
  final int initialIndex;

  const ProjectDetailModal({super.key, required this.initialIndex});

  static Future<void> show(BuildContext context, int projectIndex) {
    return showGeneralDialog(
      context: context,
      barrierDismissible: true,
      barrierLabel: 'Close project details',
      barrierColor: Colors.black.withValues(alpha: 0.78),
      transitionDuration: const Duration(milliseconds: 360),
      pageBuilder: (context, animation, secondaryAnimation) {
        return ProjectDetailModal(initialIndex: projectIndex);
      },
      transitionBuilder: (context, animation, secondaryAnimation, child) {
        final curved = CurvedAnimation(
          parent: animation,
          curve: Curves.easeOutCubic,
        );
        return FadeTransition(
          opacity: curved,
          child: ScaleTransition(
            scale: Tween<double>(begin: 0.90, end: 1.0).animate(curved),
            child: child,
          ),
        );
      },
    );
  }

  @override
  State<ProjectDetailModal> createState() => _ProjectDetailModalState();
}

class _ProjectDetailModalState extends State<ProjectDetailModal> {
  late int _currentIndex;

  @override
  void initState() {
    super.initState();
    _currentIndex = widget.initialIndex % projectUtils.length;
  }

  void _step(int delta) {
    setState(() {
      _currentIndex =
          (_currentIndex + delta + projectUtils.length) % projectUtils.length;
    });
  }

  @override
  Widget build(BuildContext context) {
    final project = projectUtils[_currentIndex];
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final size = MediaQuery.of(context).size;
    final isWide = size.width >= 760;

    return Center(
      child: Padding(
        padding: EdgeInsets.symmetric(
          horizontal: isWide ? 36 : 16,
          vertical: 24,
        ),
        child: Material(
          color: Colors.transparent,
          child: ConstrainedBox(
            constraints: BoxConstraints(
              maxWidth: 920,
              maxHeight: size.height * 0.88,
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(26),
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
                child: Container(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(26),
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: isDark
                          ? [
                              const Color(0xFF131728).withValues(alpha: 0.94),
                              const Color(0xFF090B14).withValues(alpha: 0.96),
                            ]
                          : [
                              Colors.white.withValues(alpha: 0.96),
                              const Color(0xFFF3F5FC).withValues(alpha: 0.96),
                            ],
                    ),
                    border: Border.all(
                      color: project.accentColor.withValues(alpha: 0.45),
                      width: 1.5,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: project.accentColor.withValues(alpha: 0.25),
                        blurRadius: 40,
                        spreadRadius: 2,
                      ),
                    ],
                  ),
                  child: SingleChildScrollView(
                    padding: EdgeInsets.all(isWide ? 28 : 20),
                    child: isWide
                        ? Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Expanded(
                                flex: 5,
                                child: _PreviewPane(
                                  project: project,
                                  index: _currentIndex,
                                ),
                              ),
                              const SizedBox(width: 28),
                              Expanded(
                                flex: 6,
                                child: _DetailsPane(
                                  project: project,
                                  theme: theme,
                                  onPrev: () => _step(-1),
                                  onNext: () => _step(1),
                                  onClose: () => Navigator.of(context).pop(),
                                ),
                              ),
                            ],
                          )
                        : Column(
                            mainAxisSize: MainAxisSize.min,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  _CategoryChip(project: project),
                                  IconButton(
                                    onPressed: () =>
                                        Navigator.of(context).pop(),
                                    icon: const Icon(Icons.close_rounded),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 12),
                              _PreviewPane(
                                project: project,
                                index: _currentIndex,
                              ),
                              const SizedBox(height: 18),
                              _DetailsPane(
                                project: project,
                                theme: theme,
                                showTopActions: false,
                                onPrev: () => _step(-1),
                                onNext: () => _step(1),
                                onClose: () => Navigator.of(context).pop(),
                              ),
                            ],
                          ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _PreviewPane extends StatelessWidget {
  final ProjectUtils project;
  final int index;

  const _PreviewPane({required this.project, required this.index});

  @override
  Widget build(BuildContext context) {
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 300),
      child: Container(
        key: ValueKey(index),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: project.accentColor.withValues(alpha: 0.4),
          ),
          boxShadow: [
            BoxShadow(
              color: project.accentColor.withValues(alpha: 0.25),
              blurRadius: 28,
              offset: const Offset(0, 12),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(20),
          child: Stack(
            children: [
              AspectRatio(
                aspectRatio: 16 / 11,
                child: Image.asset(
                  project.banners,
                  fit: BoxFit.cover,
                ),
              ),
              Positioned(
                top: 0,
                bottom: 0,
                right: 0,
                width: 96,
                child: FlutedGlassOverlay(
                  ribCount: 10,
                  intensity: 0.22,
                  child: Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.centerLeft,
                        end: Alignment.centerRight,
                        colors: [
                          Colors.transparent,
                          project.accentColor.withValues(alpha: 0.16),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
              Positioned(
                bottom: 12,
                left: 12,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(10),
                    color: Colors.black.withValues(alpha: 0.65),
                    border: Border.all(
                      color: Colors.white.withValues(alpha: 0.18),
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Image.asset(project.icons, height: 18),
                      const SizedBox(width: 8),
                      Text(
                        '0${index + 1} / 0${projectUtils.length}',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DetailsPane extends StatelessWidget {
  final ProjectUtils project;
  final ThemeData theme;
  final bool showTopActions;
  final VoidCallback onPrev;
  final VoidCallback onNext;
  final VoidCallback onClose;

  const _DetailsPane({
    required this.project,
    required this.theme,
    required this.onPrev,
    required this.onNext,
    required this.onClose,
    this.showTopActions = true,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (showTopActions)
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _CategoryChip(project: project),
              IconButton(
                onPressed: onClose,
                icon: const Icon(Icons.close_rounded),
                tooltip: 'Close',
              ),
            ],
          ),
        const SizedBox(height: 10),
        Text(
          project.titles,
          style: TextStyle(
            fontSize: 26,
            fontWeight: FontWeight.w700,
            color: theme.textColor,
            height: 1.2,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          project.subtitle,
          style: TextStyle(
            fontSize: 14.5,
            fontWeight: FontWeight.w500,
            color: project.accentColor,
          ),
        ),
        const SizedBox(height: 14),
        Text(
          project.description,
          style: TextStyle(
            fontSize: 14.5,
            height: 1.6,
            color: theme.textColor.withValues(alpha: 0.78),
          ),
        ),
        const SizedBox(height: 16),
        Text(
          'KEY HIGHLIGHTS',
          style: TextStyle(
            fontSize: 11.5,
            letterSpacing: 1.3,
            fontWeight: FontWeight.w700,
            color: theme.textColor.withValues(alpha: 0.55),
          ),
        ),
        const SizedBox(height: 8),
        ...project.highlights.map(
          (item) => Padding(
            padding: const EdgeInsets.only(bottom: 6),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(
                  Icons.auto_awesome_rounded,
                  size: 16,
                  color: project.accentColor,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    item,
                    style: TextStyle(
                      fontSize: 13.5,
                      color: theme.textColor.withValues(alpha: 0.82),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 14),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: project.techStack
              .map(
                (tech) => Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 11,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(20),
                    color: project.accentColor.withValues(alpha: 0.12),
                    border: Border.all(
                      color: project.accentColor.withValues(alpha: 0.35),
                    ),
                  ),
                  child: Text(
                    tech,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: theme.textColor,
                    ),
                  ),
                ),
              )
              .toList(),
        ),
        const SizedBox(height: 22),
        Wrap(
          spacing: 12,
          runSpacing: 10,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            MagneticGlowButton(
              label: 'View Source Code',
              icon: Icons.open_in_new_rounded,
              filled: true,
              height: 46,
              onTap: () => openURL(project.links),
            ),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                IconButton.outlined(
                  onPressed: onPrev,
                  icon: const Icon(Icons.arrow_back_rounded),
                  tooltip: 'Previous project',
                ),
                const SizedBox(width: 8),
                IconButton.outlined(
                  onPressed: onNext,
                  icon: const Icon(Icons.arrow_forward_rounded),
                  tooltip: 'Next project',
                ),
              ],
            ),
          ],
        ),
      ],
    );
  }
}

class _CategoryChip extends StatelessWidget {
  final ProjectUtils project;
  const _CategoryChip({required this.project});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        gradient: LinearGradient(
          colors: [
            project.accentColor.withValues(alpha: 0.24),
            emberColor.withValues(alpha: 0.18),
          ],
        ),
        border: Border.all(
          color: project.accentColor.withValues(alpha: 0.5),
        ),
      ),
      child: Text(
        project.category,
        style: TextStyle(
          fontSize: 11,
          letterSpacing: 1.3,
          fontWeight: FontWeight.w700,
          color: Theme.of(context).brightness == Brightness.dark
              ? Colors.white
              : lightTextColor,
        ),
      ),
    );
  }
}
