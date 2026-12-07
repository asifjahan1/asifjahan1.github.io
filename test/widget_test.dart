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
        StaticImage.standing,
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
        expect(find.text("I'm Asif"), findsOneWidget);

        await tester.pump(const Duration(seconds: 2));
        expect(tester.takeException(), isNull);
      });
    }

    testWidgets(
        'Website entry shows Orbital Ring Portal with "I\'m Asif" and scrolling dives into 4K Panoramic Projects Stage',
        (tester) async {
      tester.view.physicalSize = const Size(1280, 900);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(const MySite());
      await tester.pump(const Duration(milliseconds: 500));

      // Entry: Orbital Ring Portal with "I'm Asif" + animated text + Download CV
      expect(find.text("I'm Asif"), findsOneWidget);
      expect(find.text('Dive Inside'), findsOneWidget);
      expect(find.text('Download CV'), findsOneWidget);

      // Scroll down to dive inside the ring straight into 4K Panoramic Projects Stage
      await tester.drag(
          find.byType(SingleChildScrollView), const Offset(0, -1040));
      await tester.pump(const Duration(milliseconds: 200));
      await tester.pump(const Duration(milliseconds: 300));

      expect(find.image(const AssetImage(StaticImage.standing)), findsOneWidget);
      expect(find.text('Exit Ring'), findsOneWidget);
      expect(find.text('See More'), findsOneWidget);
      expect(find.text('Services & More'), findsOneWidget);

      // Click a curved project screen to open modal
      await tester.tap(find.bySemanticsLabel('JU Bus Route Tracer').first);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      expect(find.text('KEY HIGHLIGHTS'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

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
        expect(find.text("I'm Asif"), findsOneWidget);
        expect(find.text(' © ${DateTime.now().year}'), findsOneWidget);
      });
    }

    testWidgets(
        'Portfolio section starts at Orbital Ring with "I\'m Asif", dives into 4K Panoramic Stage, and opens Project Detail Modal',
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

      // Stage 1: Orbital Ring Portal with "I'm Asif" + Dive Inside
      expect(find.text("I'm Asif"), findsOneWidget);
      expect(find.text('Dive Inside'), findsOneWidget);

      // Scroll inside Portfolio section to dive into Stage 2 4K Panoramic Arena
      await tester.drag(
          find.byType(SingleChildScrollView), const Offset(0, -1040));
      await tester.pump(const Duration(milliseconds: 200));
      await tester.pump(const Duration(milliseconds: 300));

      expect(find.image(const AssetImage(StaticImage.standing)), findsOneWidget);
      expect(find.text('Exit Ring'), findsOneWidget);
      expect(find.text('See More'), findsOneWidget);

      expect(find.bySemanticsLabel('FlightOS'), findsWidgets);
      expect(find.bySemanticsLabel('SkyNav'), findsWidgets);
      expect(find.bySemanticsLabel('OmniCam'), findsWidgets);
      expect(find.bySemanticsLabel('GPS Spoof Share'), findsWidgets);
      expect(find.bySemanticsLabel('Room Scanner 3D'), findsWidgets);
      expect(find.bySemanticsLabel('Custom Bottom Navigation Bar'), findsNothing);
      expect(find.text('Custom Bottom Navigation Bar'), findsNothing);
      expect(find.textContaining('4K ·'), findsNothing);

      // Open project detail modal from Stage 2 curved screen
      await tester.tap(find.bySemanticsLabel('JU Bus Route Tracer').first);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      expect(find.text('KEY HIGHLIGHTS'), findsOneWidget);
      expect(find.text('VIEW SOURCE CODE'), findsOneWidget);

      // Cycle to next project in modal
      await tester.tap(find.byTooltip('Next project'));
      await tester.pump(const Duration(milliseconds: 350));
      expect(find.text('02 / 08'), findsOneWidget);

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

    testWidgets(
        'Resizing MySite across desktop and mobile breakpoints handles ScrollProvider safely and keeps shader active',
        (tester) async {
      tester.view.physicalSize = const Size(1280, 900);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(const MySite());
      await tester.pump(const Duration(seconds: 1));

      tester.view.physicalSize = const Size(390, 844);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));

      final shaderRender = tester.renderObject<RenderLiquidGlassShader>(
        find.byWidgetPredicate((w) =>
            w is SingleChildRenderObjectWidget &&
            w.runtimeType.toString() == '_LiquidGlassShaderSurface'),
      );
      expect(shaderRender.didPaintShader, isTrue);

      await tester.drag(
          find.byType(SingleChildScrollView), const Offset(0, -180));
      await tester.pump();
      expect(shaderRender.didPaintShader, isTrue);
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
      expect(find.byType(LiquidGlassBackdropScope), findsOneWidget);

      final shaderRender = tester.renderObject<RenderLiquidGlassShader>(
        find.byWidgetPredicate((w) =>
            w is SingleChildRenderObjectWidget &&
            w.runtimeType.toString() == '_LiquidGlassShaderSurface'),
      );
      expect(shaderRender.didPaintShader, isTrue,
          reason:
              'Expected RenderLiquidGlassShader inside MySite() to paint the GLSL shader on live frames');

      // Scroll down so hero text passes behind the Liquid Glass navbar and verify shader still paints
      await tester.drag(find.byType(SingleChildScrollView), const Offset(0, -140));
      await tester.pump();
      expect(shaderRender.didPaintShader, isTrue,
          reason: 'Expected GLSL shader to stay active during live scroll');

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
        'LiquidGlassContainer GLSL shader loads and refracts backdrop inside LiquidGlassBackdropScope',
        (tester) async {
      tester.view.physicalSize = const Size(800, 320);
      tester.view.devicePixelRatio = 2.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final backdropKey = GlobalKey();
      final boundaryKey = GlobalKey();
      await tester.runAsync(() async {
        await ui.FragmentProgram.fromAsset('shaders/liquid_glass.frag');
      });

      await tester.pumpWidget(
        RepaintBoundary(
          key: boundaryKey,
          child: MaterialApp(
            theme: ThemeData.dark(),
            home: Scaffold(
              body: Stack(
                children: [
                  RepaintBoundary(
                    key: backdropKey,
                    child: Stack(
                      children: [
                        Container(color: Colors.black),
                        Positioned(
                          left: 0,
                          top: 20,
                          width: 400,
                          height: 6,
                          child: Container(color: const Color(0xFF00AAFF)),
                        ),
                        Positioned(
                          left: 0,
                          top: 54,
                          width: 400,
                          height: 6,
                          child: Container(color: const Color(0xFF00AAFF)),
                        ),
                      ],
                    ),
                  ),
                  Positioned(
                    top: 10,
                    left: 24,
                    right: 24,
                    child: LiquidGlassBackdropScope(
                      backdropKey: backdropKey,
                      child: const LiquidGlassContainer(
                        borderRadius: 30,
                        height: 60,
                        child: SizedBox.expand(),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));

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

      // Stripes sit just inside upper (y=20..26) and lower (y=54..60) zones of the pill (y=10..70).
      // Near the outer top & bottom bevel lips (y=12 top, y=68 bottom), the inward-folding rim
      // pulls nearby content symmetrically into a smooth glowing shed along both curved edges,
      // while x=10 outside the pill remains black.
      final outsideTopBlue = blueAtLogical(10, 12);
      final refractedTopBlue = blueAtLogical(200, 12);
      final outsideBottomBlue = blueAtLogical(10, 68);
      final refractedBottomBlue = blueAtLogical(200, 68);
      expect(refractedTopBlue, greaterThan(outsideTopBlue + 40),
          reason:
              'Expected GLSL top bevel shed to reflect upper stripe cleanly: refractedTopBlue=$refractedTopBlue vs outsideTopBlue=$outsideTopBlue');
      expect(refractedBottomBlue, greaterThan(outsideBottomBlue + 40),
          reason:
              'Expected GLSL bottom bevel shed to match symmetrically: refractedBottomBlue=$refractedBottomBlue vs outsideBottomBlue=$outsideBottomBlue');
      expect(tester.takeException(), isNull);
    });
  });
}
