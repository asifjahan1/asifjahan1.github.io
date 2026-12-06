part of '../main_section.dart';

class _NavbarDesktop extends StatefulWidget {
  const _NavbarDesktop();

  @override
  State<_NavbarDesktop> createState() => _NavbarDesktopState();
}

class _NavbarDesktopState extends State<_NavbarDesktop> {
  @override
  Widget build(BuildContext context) {
    Size size = MediaQuery.of(context).size;
    // theme
    var theme = Theme.of(context);
    return BlocBuilder<ThemeCubit, ThemeState>(builder: (context, state) {
      final horizontalPadding =
          size.width > 1200 ? size.width / 8 : size.width / 16;
      return Container(
        padding:
            EdgeInsets.symmetric(horizontal: horizontalPadding, vertical: 10),
        color: theme.navBarColor,
        child: Row(
          children: [
            const NavBarLogo(),
            const Spacer(),
            ...NavBarUtils.names.asMap().entries.map(
                  (e) => NavBarActionButton(
                    label: e.value,
                    index: e.key,
                  ),
                ),
            // Space.x!,
            InkWell(
              onTap: () {
                context.read<ThemeCubit>().updateTheme(!state.isDarkThemeOn);
              },
              child: Image.network(
                state.isDarkThemeOn ? IconUrls.lightIcon : IconUrls.darkIcon,
                height: 30,
                width: 30,
                color: state.isDarkThemeOn ? Colors.white : Colors.black,
                errorBuilder: (_, __, ___) => Icon(
                  state.isDarkThemeOn ? Icons.light_mode : Icons.dark_mode,
                  color: state.isDarkThemeOn ? Colors.white : Colors.black,
                  size: 26,
                ),
              ),
            ),
            // Space.x!,
          ],
        ),
      );
    });
  }
}

class _NavBarTablet extends StatelessWidget {
  const _NavBarTablet();

  @override
  Widget build(BuildContext context) {
    final drawerProvider = Provider.of<DrawerProvider>(context);
    var theme = Theme.of(context);
    return Container(
      color: theme.navBarColor,
      padding: EdgeInsets.symmetric(
          horizontal: Responsive.isTablet(context) ? 10.w : 10, vertical: 10),
      child: Row(
        children: [
          IconButton(
            highlightColor: Colors.white54,
            onPressed: () {
              drawerProvider.key.currentState?.openDrawer();
            },
            icon: const Icon(Icons.menu),
          ),
          Space.xm!,
          const NavBarLogo(),
          // Space.x1!,
        ],
      ),
    );
  }
}
