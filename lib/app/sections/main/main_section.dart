import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:portfolio_website/app/utils/navbar_utils.dart';
import 'package:portfolio_website/app/utils/utils.dart';
import 'package:portfolio_website/app/widgets/arrow_on_top.dart';
import 'package:portfolio_website/app/widgets/color_chage_btn.dart';
import 'package:portfolio_website/app/widgets/liquid_glass_container.dart';
import 'package:portfolio_website/app/widgets/navbar_actions_button.dart';
import 'package:portfolio_website/app/widgets/navbar_logo.dart';
import 'package:portfolio_website/changes/links.dart';
import 'package:portfolio_website/core/animations/ambient_motion_stage.dart';
import 'package:portfolio_website/core/color/colors.dart';
import 'package:portfolio_website/core/configs/app.dart';
import 'package:portfolio_website/core/providers/drawer_provider.dart';
import 'package:portfolio_website/core/providers/scroll_provider.dart';
import 'package:portfolio_website/core/res/responsive.dart';
import 'package:portfolio_website/core/theme/cubit/theme_cubit.dart';
import 'package:portfolio_website/core/util/constants.dart';
import 'package:provider/provider.dart';
import 'package:sizer/sizer.dart';

part 'widgets/_navbar_desktop.dart';
part 'widgets/_mobile_drawer.dart';
part 'widgets/_body.dart';

class MainPage extends StatefulWidget {
  const MainPage({super.key});

  @override
  State<MainPage> createState() => _MainPageState();
}

class _MainPageState extends State<MainPage> {
  final ValueNotifier<Offset> _pointerNotifier =
      ValueNotifier<Offset>(const Offset(0.5, 0.35));

  @override
  void dispose() {
    _pointerNotifier.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    App.init(context);
    final drawerProvider = Provider.of<DrawerProvider>(context);
    final size = MediaQuery.of(context).size;

    return Scaffold(
      key: drawerProvider.key,
      extendBodyBehindAppBar: true,
      appBar: const PreferredSize(
        preferredSize: Size.fromHeight(96),
        child: Responsive(
          desktop: _NavbarDesktop(),
          mobile: _NavBarTablet(),
          tablet: _NavBarTablet(),
        ),
      ),
      drawer: !Responsive.isDesktop(context) ? const _MobileDrawer() : null,
      body: MouseRegion(
        onHover: (event) {
          if (size.width <= 0 || size.height <= 0) return;
          _pointerNotifier.value = Offset(
            (event.position.dx / size.width).clamp(0.0, 1.0),
            (event.position.dy / size.height).clamp(0.0, 1.0),
          );
        },
        child: BlocBuilder<ThemeCubit, ThemeState>(
          builder: (context, state) {
            return Consumer<ScrollProvider>(
              builder: (context, scrollProvider, _) {
                return Stack(
                  children: [
                    if (state.isDarkThemeOn)
                      Positioned.fill(
                        child: Image.asset(
                          'assets/imgs/5424482.jpg',
                          opacity: const AlwaysStoppedAnimation<double>(0.16),
                          fit: BoxFit.cover,
                          alignment: Alignment.topCenter,
                        ),
                      ),
                    Positioned.fill(
                      child: ValueListenableBuilder<Offset>(
                        valueListenable: _pointerNotifier,
                        builder: (context, pointer, _) {
                          return AmbientMotionStage(
                            isDarkMode: state.isDarkThemeOn,
                            scrollOffset: scrollProvider.scrollOffset,
                            pointerNormalized: pointer,
                          );
                        },
                      ),
                    ),
                    const _Body(),
                    const ArrowOnTop(),
                  ],
                );
              },
            );
          },
        ),
      ),
    );
  }
}
