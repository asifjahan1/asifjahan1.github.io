import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:portfolio_website/app/sections/contact/contact.dart';
import 'package:portfolio_website/app/sections/home/home.dart';
import 'package:portfolio_website/app/sections/services/services.dart';
import 'package:portfolio_website/app/utils/navbar_utils.dart';
import 'package:portfolio_website/app/widgets/arrow_on_top.dart';
import 'package:portfolio_website/app/widgets/color_chage_btn.dart';
import 'package:portfolio_website/app/widgets/footer.dart';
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

class _MainPageState extends State<MainPage>
    with SingleTickerProviderStateMixin {
  final ValueNotifier<Offset> _pointerNotifier =
      ValueNotifier<Offset>(const Offset(0.5, 0.35));
  final ValueNotifier<int> _ambientTickNotifier = ValueNotifier<int>(0);
  final GlobalKey _backdropBoundaryKey = GlobalKey();
  late final AnimationController _ambientController;
  int _lastAmbientBucket = -1;

  @override
  void initState() {
    super.initState();
    _ambientController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 18),
    )
      ..addListener(() {
        final bucket = (_ambientController.value * 90).floor();
        if (bucket != _lastAmbientBucket) {
          _lastAmbientBucket = bucket;
          _ambientTickNotifier.value++;
        }
      })
      ..repeat();
  }

  @override
  void dispose() {
    _ambientController.dispose();
    _ambientTickNotifier.dispose();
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
                    Positioned.fill(
                      child: RepaintBoundary(
                        key: _backdropBoundaryKey,
                        child: Stack(
                          children: [
                            Positioned.fill(
                              child: ColoredBox(
                                color:
                                    Theme.of(context).scaffoldBackgroundColor,
                              ),
                            ),
                            if (state.isDarkThemeOn)
                              Positioned.fill(
                                child: Image.asset(
                                  'assets/imgs/5424482.jpg',
                                  opacity:
                                      const AlwaysStoppedAnimation<double>(0.16),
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
                            const Positioned.fill(
                              child: _Body(),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const ArrowOnTop(),
                    Positioned(
                      top: 0,
                      left: 0,
                      right: 0,
                      child: LiquidGlassBackdropScope(
                        backdropKey: _backdropBoundaryKey,
                        repaintListenable: Listenable.merge([
                          scrollProvider,
                          _pointerNotifier,
                          _ambientTickNotifier,
                        ]),
                        child: const Responsive(
                          desktop: _NavbarDesktop(),
                          mobile: _NavBarTablet(),
                          tablet: _NavBarTablet(),
                        ),
                      ),
                    ),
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
