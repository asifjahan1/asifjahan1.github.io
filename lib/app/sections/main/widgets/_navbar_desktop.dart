part of '../main_section.dart';

class _NavbarDesktop extends StatefulWidget {
  const _NavbarDesktop();

  @override
  State<_NavbarDesktop> createState() => _NavbarDesktopState();
}

class _NavbarDesktopState extends State<_NavbarDesktop> {
  int? _hoveredIndex;

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final horizontalPadding =
        size.width > 1240 ? size.width * 0.075 : size.width * 0.04;
    final itemWidth = size.width > 1200 ? 104.0 : 88.0;

    return BlocBuilder<ThemeCubit, ThemeState>(
      builder: (context, state) {
        final isDark = state.isDarkThemeOn;
        return Consumer<ScrollProvider>(
          builder: (context, scrollProvider, _) {
            final targetIndex = (_hoveredIndex ?? scrollProvider.activeIndex)
                .clamp(0, NavBarUtils.names.length - 1);

            return SafeArea(
              bottom: false,
              child: Padding(
                padding: EdgeInsets.symmetric(
                  horizontal: horizontalPadding,
                  vertical: 10,
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    // Primary iOS Liquid Glass Navigation Pill
                    Expanded(
                      child: LiquidGlassContainer(
                        borderRadius: 34,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 18,
                          vertical: 7,
                        ),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Row(
                              children: [
                                InkWell(
                                  borderRadius: BorderRadius.circular(20),
                                  onTap: () => scrollProvider.jumpTo(0),
                                  child: const Padding(
                                    padding: EdgeInsets.symmetric(
                                      horizontal: 8,
                                      vertical: 4,
                                    ),
                                    child: NavBarLogo(),
                                  ),
                                ),
                                const Spacer(),
                                // Segmented Liquid Glass Sliding Lens Track
                                SizedBox(
                                  width: itemWidth * NavBarUtils.names.length,
                                  height: 40,
                                  child: Stack(
                                    children: [
                                      // Gliding liquid glass lens pill
                                      AnimatedPositioned(
                                        duration:
                                            const Duration(milliseconds: 340),
                                        curve: Curves.easeOutBack,
                                        left: targetIndex * itemWidth,
                                        top: 0,
                                        width: itemWidth,
                                        height: 40,
                                        child: _LiquidGlassLensPill(
                                          isDark: isDark,
                                          isHovering: _hoveredIndex != null,
                                        ),
                                      ),
                                      Row(
                                        children: NavBarUtils.names
                                            .asMap()
                                            .entries
                                            .map(
                                              (e) => SizedBox(
                                                width: itemWidth,
                                                height: 40,
                                                child: NavBarActionButton(
                                                  label: e.value,
                                                  index: e.key,
                                                  isActive: scrollProvider
                                                          .activeIndex ==
                                                      e.key,
                                                  isHovered:
                                                      _hoveredIndex == e.key,
                                                  onHoverChanged: (hover) {
                                                    setState(() {
                                                      _hoveredIndex =
                                                          hover ? e.key : null;
                                                    });
                                                  },
                                                ),
                                              ),
                                            )
                                            .toList(),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                            // Subtle bottom scroll-progress refraction filament
                            const SizedBox(height: 3),
                            Padding(
                              padding:
                                  const EdgeInsets.symmetric(horizontal: 14),
                              child: Align(
                                alignment: Alignment.centerLeft,
                                child: LayoutBuilder(
                                  builder: (context, constraints) {
                                    return AnimatedContainer(
                                      duration:
                                          const Duration(milliseconds: 120),
                                      height: 1.8,
                                      width: constraints.maxWidth *
                                          scrollProvider.scrollProgress,
                                      decoration: BoxDecoration(
                                        borderRadius: BorderRadius.circular(2),
                                        gradient: emberCyanGradient,
                                      ),
                                    );
                                  },
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    // Detached iOS Liquid Glass Circular Theme Droplet
                    LiquidGlassContainer(
                      width: 54,
                      height: 54,
                      borderRadius: 27,
                      onTap: () => context
                          .read<ThemeCubit>()
                          .updateTheme(!state.isDarkThemeOn),
                      child: Center(
                        child: AnimatedSwitcher(
                          duration: const Duration(milliseconds: 260),
                          transitionBuilder: (child, anim) => RotationTransition(
                            turns: anim,
                            child: FadeTransition(opacity: anim, child: child),
                          ),
                          child: Icon(
                            isDark
                                ? Icons.light_mode_rounded
                                : Icons.dark_mode_rounded,
                            key: ValueKey(isDark),
                            size: 22,
                            color: isDark
                                ? Colors.white
                                : const Color(0xFF1E1B4B),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }
}

class _LiquidGlassLensPill extends StatelessWidget {
  final bool isDark;
  final bool isHovering;

  const _LiquidGlassLensPill({
    required this.isDark,
    required this.isHovering,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 2, vertical: 1),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(22),
        border: Border.all(
          color: isDark
              ? Colors.white.withValues(alpha: isHovering ? 0.65 : 0.45)
              : Colors.white.withValues(alpha: 0.92),
          width: 1.2,
        ),
        boxShadow: [
          BoxShadow(
            color: (isDark ? primaryColor : const Color(0xFF60A5FA))
                .withValues(alpha: isHovering ? 0.25 : 0.14),
            blurRadius: 12,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(21),
        child: OpticalRefractionLens(
          scaleX: 1.07,
          scaleY: 1.10,
          child: Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: isDark
                    ? [
                        Colors.white
                            .withValues(alpha: isHovering ? 0.20 : 0.14),
                        Colors.white.withValues(alpha: 0.02),
                        Colors.white.withValues(alpha: 0.09),
                      ]
                    : [
                        Colors.white.withValues(alpha: 0.48),
                        Colors.white.withValues(alpha: 0.10),
                        Colors.white.withValues(alpha: 0.28),
                      ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _NavBarTablet extends StatelessWidget {
  const _NavBarTablet();

  @override
  Widget build(BuildContext context) {
    final drawerProvider = Provider.of<DrawerProvider>(context);
    return BlocBuilder<ThemeCubit, ThemeState>(
      builder: (context, state) {
        final isDark = state.isDarkThemeOn;
        return SafeArea(
          bottom: false,
          child: Padding(
            padding: EdgeInsets.symmetric(
              horizontal: Responsive.isTablet(context) ? 5.w : 12,
              vertical: 8,
            ),
            child: Row(
              children: [
                // Circular Liquid Glass Menu Droplet
                LiquidGlassContainer(
                  width: 48,
                  height: 48,
                  borderRadius: 24,
                  onTap: () => drawerProvider.key.currentState?.openDrawer(),
                  child: Center(
                    child: Icon(
                      Icons.menu_rounded,
                      size: 22,
                      color: isDark ? Colors.white : lightTextColor,
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                // Center Liquid Glass Brand Pill
                Expanded(
                  child: LiquidGlassContainer(
                    height: 48,
                    borderRadius: 24,
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: const Center(child: NavBarLogo()),
                  ),
                ),
                const SizedBox(width: 10),
                // Circular Liquid Glass Theme Toggle Droplet
                LiquidGlassContainer(
                  width: 48,
                  height: 48,
                  borderRadius: 24,
                  onTap: () => context
                      .read<ThemeCubit>()
                      .updateTheme(!state.isDarkThemeOn),
                  child: Center(
                    child: Icon(
                      isDark
                          ? Icons.light_mode_rounded
                          : Icons.dark_mode_rounded,
                      size: 20,
                      color: isDark ? Colors.white : const Color(0xFF1E1B4B),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
