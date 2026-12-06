import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:portfolio_website/app/sections/contact/contact.dart';
import 'package:portfolio_website/app/sections/portfolio/portfolio.dart';
import 'package:portfolio_website/app/sections/services/services.dart';
import 'package:portfolio_website/app/utils/navbar_utils.dart';
import 'package:portfolio_website/app/utils/project_utils.dart';
import 'package:portfolio_website/app/utils/services_utils.dart';
import 'package:portfolio_website/app/widgets/footer.dart';
import 'package:portfolio_website/app/widgets/liquid_glass_container.dart';
import 'package:portfolio_website/changes/img.dart';
import 'package:portfolio_website/core/configs/app.dart';
import 'package:portfolio_website/core/configs/connection/bloc/connected_bloc.dart';
import 'package:portfolio_website/core/res/responsive.dart';
import 'package:portfolio_website/core/theme/app_theme.dart';
import 'package:portfolio_website/core/theme/cubit/theme_cubit.dart';
import 'package:portfolio_website/my_site.dart';
import 'package:sizer/sizer.dart';

void main() {
  group('Theme and Bloc tests', () {
    testWidgets('AppTheme.themeData maps dark and light themes properly',
        (tester) async {
      await tester.pumpWidget(
        Builder(
          builder: (context) {
            final dark = AppTheme.themeData(true, context);
            final light = AppTheme.themeData(false, context);
            expect(dark.brightness, Brightness.dark);
            expect(light.brightness, Brightness.light);
            return const SizedBox.shrink();
          },
        ),
      );
    });

    test('ThemeCubit defaults to dark mode and toggles', () {
      final cubit = ThemeCubit();
      expect(cubit.state.isDarkThemeOn, isTrue);
      cubit.updateTheme(false);
      expect(cubit.state.isDarkThemeOn, isFalse);
      cubit.close();
    });

    test('ConnectedBloc handles OnConnectedEvent and OnNotConnectedEvent',
        () async {
      final bloc = ConnectedBloc();
      expect(bloc.state, isA<ConnectedInitialState>());

      bloc.add(OnConnectedEvent());
      await Future<void>.delayed(Duration.zero);
      expect(bloc.state, isA<ConnectedSucessState>());

      bloc.add(OnNotConnectedEvent());
      await Future<void>.delayed(Duration.zero);
      expect(bloc.state, isA<ConnectedFailureState>());

      await bloc.close();
    });
  });

  group('Configuration and asset integrity', () {
    test('NavBarUtils names and icons have matching lengths', () {
      expect(NavBarUtils.names.length, NavBarUtils.icons.length);
    });

    test('All referenced local assets exist on disk', () {
      final paths = <String>[
        StaticImage.hi,
        StaticImage.profile,
        'assets/imgs/5424482.jpg',
        ...servicesUtils.map((s) => s.icon),
        ...projectUtils.expand((p) => [p.banners, p.icons]),
      ];

      for (final assetPath in paths) {
        expect(
          File(assetPath).existsSync(),
          isTrue,
          reason: 'Missing asset: $assetPath',
        );
      }
    });

    test('ServicesUtils reflects updated Web Development tools', () {
      final webService = servicesUtils.firstWhere(
        (s) => s.name == 'Web Development',
      );
      expect(webService.tool, ['Flutter', 'Html,CSS,Js']);
    });
  });

  group('Responsive and MySite rendering', () {
    testWidgets('Responsive covers all widths without gaps', (tester) async {
      Future<void> checkWidth(
        double width, {
        required bool mobile,
        required bool tablet,
        required bool desktop,
      }) async {
        await tester.pumpWidget(
          MediaQuery(
            data: MediaQueryData(size: Size(width, 800)),
            child: Builder(
              builder: (context) {
                expect(Responsive.isMobile(context), mobile);
                expect(Responsive.isTablet(context), tablet);
                expect(Responsive.isDesktop(context), desktop);
                return const SizedBox.shrink();
              },
            ),
          ),
        );
      }

      await checkWidth(390, mobile: true, tablet: false, desktop: false);
      await checkWidth(550, mobile: true, tablet: false, desktop: false);
      await checkWidth(768, mobile: false, tablet: true, desktop: false);
      await checkWidth(1280, mobile: false, tablet: false, desktop: true);
    });

    for (final size in <Size>[
      const Size(1440, 900),
      const Size(1024, 768),
      const Size(800, 1024),
      const Size(550, 800),
      const Size(390, 844),
      const Size(360, 740),
    ]) {
      testWidgets('MySite renders cleanly at ${size.width}x${size.height}',
          (tester) async {
        tester.view.physicalSize = size;
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        await tester.pumpWidget(const MySite());
        await tester.pump(const Duration(seconds: 1));
        expect(tester.takeException(), isNull);
        expect(find.text("I'm Md. Asif Jahan,"), findsOneWidget);

        await tester.pump(const Duration(seconds: 2));
        expect(tester.takeException(), isNull);
      });
    }

    for (final size in <Size>[
      const Size(1440, 900),
      const Size(1024, 768),
      const Size(768, 1024),
      const Size(360, 740),
    ]) {
      testWidgets(
          'All portfolio sections render without overflow at ${size.width}x${size.height}',
          (tester) async {
        tester.view.physicalSize = size;
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        await tester.pumpWidget(
          BlocProvider<ThemeCubit>(
            create: (_) => ThemeCubit(),
            child: Sizer(
              builder: (context, orientation, deviceType) {
                return MaterialApp(
                  theme: AppTheme.themeData(true, context),
                  home: Scaffold(
                    body: Builder(
                      builder: (context) {
                        App.init(context);
                        return const SingleChildScrollView(
                          child: Column(
                            children: [
                              Services(),
                              Portfolio(),
                              Contact(),
                              Footer(),
                            ],
                          ),
                        );
                      },
                    ),
                  ),
                );
              },
            ),
          ),
        );

        await tester.pump(const Duration(milliseconds: 600));
        expect(tester.takeException(), isNull);
        expect(find.text('HIRE!'), findsOneWidget);
        expect(find.text('SEE MORE'), findsOneWidget);
        expect(find.text('MD. ASIF JAHAN'), findsOneWidget);
      });
    }

    testWidgets(
        '3D Project Theater switches modes and opens Project Detail Modal',
        (tester) async {
      tester.view.physicalSize = const Size(1280, 900);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        BlocProvider<ThemeCubit>(
          create: (_) => ThemeCubit(),
          child: Sizer(
            builder: (context, orientation, deviceType) {
              return MaterialApp(
                theme: AppTheme.themeData(true, context),
                home: Scaffold(
                  body: Builder(
                    builder: (context) {
                      App.init(context);
                      return const SingleChildScrollView(child: Portfolio());
                    },
                  ),
                ),
              );
            },
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 500));

      // Switch to Orbital Ring View
      await tester.ensureVisible(find.text('Orbital Ring View'));
      await tester.tap(find.text('Orbital Ring View'));
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.text('Flutter & Web Architect'), findsOneWidget);

      // Inspect active project modal
      await tester.ensureVisible(find.text('Inspect Project'));
      await tester.tap(find.text('Inspect Project'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      expect(find.text('KEY HIGHLIGHTS'), findsOneWidget);
      expect(find.text('VIEW SOURCE CODE'), findsOneWidget);

      // Cycle to next project in modal
      await tester.tap(find.byTooltip('Next project'));
      await tester.pump(const Duration(milliseconds: 350));
      expect(find.text('02 / 04'), findsOneWidget);

      expect(tester.takeException(), isNull);
    });

    testWidgets('Mobile drawer opens and toggles theme mode', (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(const MySite());
      await tester.pump(const Duration(seconds: 2));

      await tester.tap(find.byIcon(Icons.menu_rounded));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));
      expect(find.text('Dark Mode'), findsOneWidget);
      expect(find.byIcon(Icons.contact_page), findsOneWidget);

      await tester.tap(find.byType(Switch));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.text('Light Mode'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('Desktop Liquid Glass navbar renders and toggles theme',
        (tester) async {
      tester.view.physicalSize = const Size(1280, 900);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(const MySite());
      await tester.pump(const Duration(seconds: 2));

      expect(find.byType(LiquidGlassContainer), findsOneWidget);
      expect(find.byType(OpticalRefractionLens), findsWidgets);

      expect(find.text('HOME'), findsOneWidget);
      expect(find.text('SERVICES'), findsOneWidget);
      expect(find.text('WORKS'), findsOneWidget);
      expect(find.text('CONTACT'), findsOneWidget);

      await tester.tap(find.byIcon(Icons.light_mode_rounded));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.byIcon(Icons.dark_mode_rounded), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets(
        'LiquidGlassContainer OpticalRefractionLens actually displaces backdrop pixels',
        (tester) async {
      tester.view.physicalSize = const Size(240, 120);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final boundaryKey = GlobalKey();
      await tester.pumpWidget(
        MaterialApp(
          theme: ThemeData.dark(),
          home: Scaffold(
            body: RepaintBoundary(
              key: boundaryKey,
              child: SizedBox(
                width: 240,
                height: 120,
                child: Stack(
                  children: [
                    Container(color: Colors.black),
                    // Bright blue vertical bar at x=60..90
                    Positioned(
                      left: 60,
                      top: 0,
                      width: 30,
                      height: 120,
                      child: Container(color: const Color(0xFF00AAFF)),
                    ),
                    // LiquidGlass pill over x=20..220, y=30..90
                    const Positioned(
                      left: 20,
                      top: 30,
                      width: 200,
                      height: 60,
                      child: LiquidGlassContainer(
                        borderRadius: 30,
                        child: SizedBox.expand(),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pump();

      final ByteData? bytes = await tester.runAsync<ByteData?>(() async {
        final boundary = boundaryKey.currentContext!.findRenderObject()!
            as RenderRepaintBoundary;
        final image = await boundary.toImage(pixelRatio: 1.0);
        return image.toByteData(format: ui.ImageByteFormat.rawRgba);
      });

      expect(bytes, isNotNull);
      int blueAt(int x, int y) {
        final idx = (y * 240 + x) * 4;
        return bytes!.getUint8(idx + 2);
      }

      // Check pixel inside top bevel (y=32) at x=57 (just outside original bar x=60..90):
      // Because top outer bevel uses scaleX=1.18 around center x=120, the bar at x=60 shifts outward to x=49!
      final shiftedBlue = blueAt(55, 32);
      final centerBlue = blueAt(55, 60);
      // Center uses scaleX=1.04 (so x=60 shifts only to ~57.6, leaving x=55 dark!),
      // whereas top bevel uses scaleX=1.18 (shifting x=60 outward to x=49, making x=55 bright blue!).
      expect(shiftedBlue, greaterThan(centerBlue + 40),
          reason:
              'Expected top bevel optical refraction to flare bar outward: topBevelBlue=$shiftedBlue vs centerBlue=$centerBlue');
    });

    testWidgets(
        'LiquidGlassContainer refracts behind Scaffold.appBar at 2x Retina DPR',
        (tester) async {
      tester.view.physicalSize = const Size(800, 320);
      tester.view.devicePixelRatio = 2.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final boundaryKey = GlobalKey();
      await tester.pumpWidget(
        RepaintBoundary(
          key: boundaryKey,
          child: MaterialApp(
            theme: ThemeData.dark(),
            home: Scaffold(
              extendBodyBehindAppBar: true,
              appBar: const PreferredSize(
                preferredSize: Size.fromHeight(80),
                child: Padding(
                  padding: EdgeInsets.symmetric(horizontal: 24, vertical: 10),
                  child: LiquidGlassContainer(
                    borderRadius: 30,
                    height: 60,
                    child: SizedBox.expand(),
                  ),
                ),
              ),
              body: Stack(
                children: [
                  Container(color: Colors.black),
                  // Bright cyan vertical bar at x=100..130 passing behind the appBar
                  Positioned(
                    left: 100,
                    top: 0,
                    width: 30,
                    height: 160,
                    child: Container(color: const Color(0xFF00AAFF)),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
      await tester.pump();

      final ByteData? bytes = await tester.runAsync<ByteData?>(() async {
        final boundary = boundaryKey.currentContext!.findRenderObject()!
            as RenderRepaintBoundary;
        final image = await boundary.toImage(pixelRatio: 2.0);
        return image.toByteData(format: ui.ImageByteFormat.rawRgba);
      });

      expect(bytes, isNotNull);
      int blueAtLogical(int lx, int ly) {
        final px = lx * 2;
        final py = ly * 2;
        final idx = (py * 800 + px) * 4;
        return bytes!.getUint8(idx + 2);
      }

      // Navbar center is x=200. Bar left edge is x=100.
      // At top bevel (y=12), scaleX=1.18 moves x=100 outward to x=82 (so x=90 is bright blue!).
      // At center (y=40), scaleX=1.04 moves x=100 only to x=96 (so x=90 stays dark!).
      final bevelBlue = blueAtLogical(90, 12);
      final centerBlue = blueAtLogical(90, 40);
      expect(bevelBlue, greaterThan(centerBlue + 40),
          reason:
              'Expected 2x Retina Scaffold appBar refraction: bevelBlue=$bevelBlue vs centerBlue=$centerBlue');
    });
  });
}
