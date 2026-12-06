part of '../main_section.dart';

class _MobileDrawer extends StatelessWidget {
  const _MobileDrawer();

  @override
  Widget build(BuildContext context) {
    final scrollProvider = Provider.of<ScrollProvider>(context);
    final theme = Theme.of(context);
    return Drawer(
      child: BlocBuilder<ThemeCubit, ThemeState>(
        builder: (context, state) {
          return Material(
            color: theme.scaffoldBackgroundColor,
            child: SafeArea(
              child: Padding(
                padding: EdgeInsets.only(top: 2.h),
                child: Column(
                  children: [
                    const Center(child: NavBarLogo()),
                    const Divider(),
                    ListTile(
                      leading: Icon(
                        state.isDarkThemeOn
                            ? Icons.dark_mode_outlined
                            : Icons.light_mode,
                      ),
                      title: Text(
                        state.isDarkThemeOn ? "Dark Mode" : "Light Mode",
                      ),
                      trailing: Switch(
                        value: state.isDarkThemeOn,
                        activeThumbColor: theme.primaryColor,
                        inactiveTrackColor: Colors.grey,
                        onChanged: (newValue) {
                          context.read<ThemeCubit>().updateTheme(newValue);
                        },
                      ),
                    ),
                    const Divider(),
                    ...NavBarUtils.names.asMap().entries.map(
                          (e) => Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 4,
                            ),
                            child: MaterialButton(
                              hoverColor: theme.primaryColor.withAlpha(70),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                              onPressed: () {
                                Navigator.pop(context);
                                scrollProvider.jumpTo(e.key);
                              },
                              child: ListTile(
                                leading: Icon(NavBarUtils.icons[e.key]),
                                title: Text(e.value),
                              ),
                            ),
                          ),
                        ),
                    const SizedBox(height: 16),
                    ColorChageButton(
                      text: 'RESUME',
                      onTap: () {
                        Navigator.pop(context);
                        openURL(resume);
                      },
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
