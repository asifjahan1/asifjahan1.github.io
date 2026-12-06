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
                // Single unified iOS Liquid Glass Navbar container
                child: LiquidGlassContainer(
                  borderRadius: 34,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20,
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
                                horizontal: 6,
                                vertical: 4,
                              ),
                              child: NavBarLogo(),
                            ),
                          ),
                          const Spacer(),
                          SizedBox(
                            width: itemWidth * NavBarUtils.names.length,
                            height: 40,
                            child: Stack(
                              children: [
                                AnimatedPositioned(
                                  duration: const Duration(milliseconds: 340),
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
                                            isActive:
                                                scrollProvider.activeIndex ==
                                                    e.key,
                                            isHovered: _hoveredIndex == e.key,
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
                          const SizedBox(width: 10),
                          _InlineThemeButton(
                            isDark: isDark,
                            onTap: () => context
                                .read<ThemeCubit>()
                                .updateTheme(!state.isDarkThemeOn),
                          ),
                        ],
                      ),
                      const SizedBox(height: 3),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 14),
                        child: Align(
                          alignment: Alignment.centerLeft,
                          child: LayoutBuilder(
                            builder: (context, constraints) {
                              return AnimatedContainer(
                                duration: const Duration(milliseconds: 120),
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
            );
          },
        );
      },
    );
  }
}

class _InlineThemeButton extends StatefulWidget {
  final bool isDark;
  final VoidCallback onTap;

  const _InlineThemeButton({
    required this.isDark,
    required this.onTap,
  });

  @override
  State<_InlineThemeButton> createState() => _InlineThemeButtonState();
}

class _InlineThemeButtonState extends State<_InlineThemeButton> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: GestureDetector(
        onTap: widget.onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          width: 38,
          height: 38,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: _hovered
                ? (widget.isDark ? Colors.white : Colors.black)
                    .withValues(alpha: 0.14)
                : Colors.transparent,
            border: _hovered
                ? Border.all(
                    color: Colors.white
                        .withValues(alpha: widget.isDark ? 0.45 : 0.8),
                  )
                : null,
          ),
          child: Center(
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 260),
              transitionBuilder: (child, anim) => RotationTransition(
                turns: anim,
                child: FadeTransition(opacity: anim, child: child),
              ),
              child: Icon(
                widget.isDark
                    ? Icons.light_mode_rounded
                    : Icons.dark_mode_rounded,
                key: ValueKey(widget.isDark),
                size: 20,
                color:
                    widget.isDark ? Colors.white : const Color(0xFF1E1B4B),
              ),
            ),
          ),
        ),
      ),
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
                .withValues(alpha: isHovering ? 0.24 : 0.12),
            blurRadius: 12,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(21),
        child: OpticalRefractionLens(
          scaleX: 1.08,
          scaleY: 1.12,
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
            // Single unified iOS Liquid Glass pill on mobile/tablet
            child: LiquidGlassContainer(
              height: 50,
              borderRadius: 25,
              padding: const EdgeInsets.symmetric(horizontal: 8),
              child: Row(
                children: [
                  IconButton(
                    onPressed: () => drawerProvider.key.currentState?.openDrawer(),
                    icon: Icon(
                      Icons.menu_rounded,
                      size: 22,
                      color: isDark ? Colors.white : lightTextColor,
                    ),
                  ),
                  const Spacer(),
                  const NavBarLogo(),
                  const Spacer(),
                  IconButton(
                    onPressed: () => context
                        .read<ThemeCubit>()
                        .updateTheme(!state.isDarkThemeOn),
                    icon: Icon(
                      isDark
                          ? Icons.light_mode_rounded
                          : Icons.dark_mode_rounded,
                      size: 20,
                      color: isDark ? Colors.white : const Color(0xFF1E1B4B),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
