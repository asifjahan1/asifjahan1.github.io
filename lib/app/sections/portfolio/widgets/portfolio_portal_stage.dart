import 'dart:math' as math;
import 'package:animated_text_kit/animated_text_kit.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/scheduler.dart';
import 'package:portfolio_website/app/sections/portfolio/widgets/project_detail_modal.dart';
import 'package:portfolio_website/app/utils/project_utils.dart';
import 'package:portfolio_website/changes/img.dart';
import 'package:portfolio_website/changes/links.dart';
import 'package:portfolio_website/changes/strings.dart';
import 'package:portfolio_website/core/color/colors.dart';
import 'package:portfolio_website/core/providers/scroll_provider.dart';
import 'package:portfolio_website/core/util/constants.dart';
import 'package:provider/provider.dart';

/// Interactive Scroll-Driven 3D Project Portal (replacement for the Projects section):
/// - Progress 0.0: Concentric 3D Orbital Ring with "I'm Asif" + animated roles.
/// - Progress 0.0 -> 1.0: Smooth cinematic camera dive straight through the ring aperture.
/// - Progress 1.0: 4K-crisp Curved Panoramic Arena with Asif floating in the middle
///   surrounded by interactive curved project screens.
class PortfolioPortalStage extends StatefulWidget {
  final Key? worksAnchorKey;

  const PortfolioPortalStage({super.key, this.worksAnchorKey});

  @override
  State<PortfolioPortalStage> createState() => _PortfolioPortalStageState();
}

class _PortfolioPortalStageState extends State<PortfolioPortalStage>
    with SingleTickerProviderStateMixin {
  late final Ticker _scrubTicker;
  final ValueNotifier<double> _smoothProgressNotifier =
      ValueNotifier<double>(0.0);
  final GlobalKey _stageKey = GlobalKey();

  ScrollPosition? _scrollPosition;
  ScrollProvider? _scrollProvider;
  double? _sectionStartOffset;
  bool _measureScheduled = false;
  double _targetProgress = 0.0;
  double _smoothProgress = 0.0;
  Duration? _lastScrubElapsed;
  double _lastDiveDistance = 800.0;

  Offset _pointer = const Offset(0.5, 0.5);
  int? _hoveredRingTile;
  int? _hoveredArenaTile;
  int _selectedProject = 0;

  @override
  void initState() {
    super.initState();
    _scrubTicker = createTicker(_onScrubTick);
    _scheduleSectionMeasure();
  }

  void _onScrubTick(Duration elapsed) {
    final dtRaw = _lastScrubElapsed == null
        ? 0.016
        : (elapsed - _lastScrubElapsed!).inMicroseconds / 1000000.0;
    _lastScrubElapsed = elapsed;
    final dt = dtRaw.clamp(0.004, 0.25);
    final factor = 1.0 - math.exp(-dt * 12.0);
    final next = _smoothProgress + (_targetProgress - _smoothProgress) * factor;
    if ((_targetProgress - next).abs() < 0.002) {
      _smoothProgress = _targetProgress;
      _smoothProgressNotifier.value = _smoothProgress;
      _lastScrubElapsed = null;
      _scrubTicker.stop();
    } else {
      _smoothProgress = next;
      _smoothProgressNotifier.value = _smoothProgress;
    }
  }

  void _updateTargetProgress(double nextTarget) {
    _targetProgress = nextTarget;
    if ((_targetProgress - _smoothProgress).abs() < 0.002) {
      _smoothProgress = _targetProgress;
      if (_smoothProgressNotifier.value != _smoothProgress) {
        _smoothProgressNotifier.value = _smoothProgress;
      }
      if (_scrubTicker.isActive) {
        _lastScrubElapsed = null;
        _scrubTicker.stop();
      }
      return;
    }
    if (!_scrubTicker.isActive) {
      _lastScrubElapsed = null;
      _scrubTicker.start();
    }
  }

  void _scheduleSectionMeasure() {
    if (_measureScheduled) return;
    _measureScheduled = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _measureScheduled = false;
      if (!mounted) return;
      final measured = _measureSectionStartOffset();
      if (measured != null && measured != _sectionStartOffset) {
        setState(() {
          _sectionStartOffset = measured;
        });
      }
    });
  }

  ScrollProvider? _maybeScrollProvider(BuildContext context) {
    try {
      return Provider.of<ScrollProvider>(context);
    } on ProviderNotFoundException {
      return null;
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final nextPos = Scrollable.maybeOf(context)?.position;
    if (!identical(_scrollPosition, nextPos)) {
      _scrollPosition?.removeListener(_onParentScroll);
      _scrollPosition = nextPos;
      _scrollPosition?.addListener(_onParentScroll);
    }
    _scrollProvider = _maybeScrollProvider(context);
    _scheduleSectionMeasure();
  }

  void _onParentScroll() {
    if (!mounted) return;
    final scrolled = _computeScrolledIntoStage(_lastDiveDistance);
    _updateTargetProgress((scrolled / _lastDiveDistance).clamp(0.0, 1.0));
    setState(() {});
  }

  @override
  void dispose() {
    _scrollPosition?.removeListener(_onParentScroll);
    _scrubTicker.dispose();
    _smoothProgressNotifier.dispose();
    super.dispose();
  }

  double? _measureSectionStartOffset() {
    final ctx = _stageKey.currentContext;
    if (ctx == null || !ctx.mounted) return null;
    final ro = ctx.findRenderObject();
    if (ro is! RenderBox ||
        !ro.attached ||
        !ro.hasSize ||
        ro.owner?.rootNode == null ||
        (ro.owner?.debugDoingLayout ?? false)) {
      return null;
    }
    final viewport = RenderAbstractViewport.maybeOf(ro);
    if (viewport == null) return null;
    return viewport.getOffsetToReveal(ro, 0.0).offset;
  }

  double _computeScrolledIntoStage(double diveDistance) {
    final pos = _scrollPosition ??
        (_scrollProvider?.scrollController.hasClients == true
            ? _scrollProvider!.scrollController.position
            : null);
    final sectionStart = _sectionStartOffset ?? _measureSectionStartOffset();
    if (sectionStart != null) {
      _sectionStartOffset = sectionStart;
    } else {
      _scheduleSectionMeasure();
    }
    if (pos == null || !pos.hasPixels || sectionStart == null) {
      return 0.0;
    }
    return (pos.pixels - sectionStart).clamp(0.0, diveDistance);
  }

  void _animateToStageOffset(double localOffset) {
    final pos = _scrollPosition ??
        (_scrollProvider?.scrollController.hasClients == true
            ? _scrollProvider!.scrollController.position
            : null);
    final sectionStart = _sectionStartOffset ?? _measureSectionStartOffset();
    if (pos == null || sectionStart == null) return;
    final destination =
        (sectionStart + localOffset).clamp(0.0, pos.maxScrollExtent);
    pos.animateTo(
      destination,
      duration: const Duration(milliseconds: 1150),
      curve: Curves.easeInOutCubic,
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final screenSize = MediaQuery.of(context).size;

    final viewportHeight = screenSize.height.clamp(560.0, 960.0);
    final diveDistance = (viewportHeight * 1.15).clamp(580.0, 1020.0);
    _lastDiveDistance = diveDistance;
    final totalHeight = viewportHeight + diveDistance;

    final scrolledIntoStage = _computeScrolledIntoStage(diveDistance);
    final rawProgress = (scrolledIntoStage / diveDistance).clamp(0.0, 1.0);
    _updateTargetProgress(rawProgress);

    return SizedBox(
      key: _stageKey,
      width: double.infinity,
      height: totalHeight,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final width = constraints.maxWidth;
          final isMobile = width < 640;
          final isTablet = width >= 640 && width < 1040;

          return Stack(
            clipBehavior: Clip.hardEdge,
            children: [
              if (widget.worksAnchorKey != null)
                Positioned(
                  top: diveDistance,
                  left: 0,
                  right: 0,
                  height: 1,
                  child: SizedBox(key: widget.worksAnchorKey, height: 1),
                ),
              Positioned(
                top: scrolledIntoStage,
                left: 0,
                right: 0,
                height: viewportHeight,
                child: MouseRegion(
                  onHover: (event) {
                    if (width <= 0 || viewportHeight <= 0) return;
                    setState(() {
                      _pointer = Offset(
                        (event.localPosition.dx / width).clamp(0.0, 1.0),
                        (event.localPosition.dy / viewportHeight)
                            .clamp(0.0, 1.0),
                      );
                    });
                  },
                  onExit: (_) => setState(() {
                    _pointer = const Offset(0.5, 0.5);
                    _hoveredRingTile = null;
                    _hoveredArenaTile = null;
                  }),
                  child: ValueListenableBuilder<double>(
                    valueListenable: _smoothProgressNotifier,
                    builder: (context, smoothProgress, _) {
                      return _buildPortalScene(
                        context: context,
                        width: width,
                        height: viewportHeight,
                        isDark: isDark,
                        isMobile: isMobile,
                        isTablet: isTablet,
                        progress: smoothProgress,
                        diveDistance: diveDistance,
                      );
                    },
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildPortalScene({
    required BuildContext context,
    required double width,
    required double height,
    required bool isDark,
    required bool isMobile,
    required bool isTablet,
    required double progress,
    required double diveDistance,
  }) {
    final diveEase = Curves.easeInOutCubic.transform(progress);

    // Stage 1 (Orbital Ring Portal) scroll-driven zoom & spin ONLY when scrolling
    final ringZoom = 1.0 + math.pow(progress, 1.45) * 4.6;
    final ringOpacity =
        (1.0 - ((progress - 0.50) / 0.34).clamp(0.0, 1.0)).clamp(0.0, 1.0);
    final centerOpacity =
        (1.0 - (progress / 0.34).clamp(0.0, 1.0)).clamp(0.0, 1.0);
    final centerScale = 1.0 + progress * 0.65;

    // Stage 2 (4K Panoramic Arena) emergence parameters
    final arenaT = Curves.easeOutCubic
        .transform(((progress - 0.12) / 0.88).clamp(0.0, 1.0));
    final arenaScale = 0.38 + 0.62 * arenaT;
    final arenaOpacity = ((progress - 0.10) / 0.40).clamp(0.0, 1.0);

    // Mid-dive radial motion streak intensity (fades cleanly to 0 at progress = 1.0)
    final warpIntensity = math.sin(progress * math.pi).clamp(0.0, 1.0);

    final showRing = ringOpacity > 0.01;
    final showArena = arenaOpacity > 0.01;
    final ringInteractive = progress < 0.45;
    final arenaInteractive = progress >= 0.45;

    return Stack(
      fit: StackFit.expand,
      children: [
        // 1. Unified cosmic backdrop blending smoothly from Image 1 warm glow to Image 2 dome
        Positioned.fill(
          child: CustomPaint(
            painter: _PortalAtmospherePainter(
              isDark: isDark,
              diveProgress: diveEase,
              warpIntensity: warpIntensity,
              pointer: _pointer,
              time: progress * math.pi * 2.0,
            ),
          ),
        ),

        // 2. Stage 2: GPU-cached 4K Curved Panoramic Arena + Standing Center Cutout
        if (showArena)
          IgnorePointer(
            ignoring: !arenaInteractive,
            child: Opacity(
              opacity: arenaOpacity,
              child: Transform.scale(
                scale: arenaScale,
                alignment: Alignment.center,
                child: RepaintBoundary(
                  child: _PanoramicArenaView(
                    width: width,
                    height: height,
                    isDark: isDark,
                    isMobile: isMobile,
                    isTablet: isTablet,
                    hoveredTile: _hoveredArenaTile,
                    selectedProject: _selectedProject,
                    onHoverTile: (tile) =>
                        setState(() => _hoveredArenaTile = tile),
                    onSelectTile: (idx, projectIdx) {
                      setState(() => _selectedProject = projectIdx);
                      ProjectDetailModal.show(context, projectIdx);
                    },
                    onReplayPortal: () => _animateToStageOffset(0.0),
                    onExploreContact: () {
                      if (_scrollProvider != null) {
                        _scrollProvider!.jumpTo(2);
                      } else {
                        _animateToStageOffset(diveDistance + height * 0.6);
                      }
                    },
                  ),
                ),
              ),
            ),
          ),

        // 3. Stage 1: Stationary-at-rest Double Concentric Orbital Ring (spins ONLY when scrolling)
        if (showRing)
          IgnorePointer(
            ignoring: !ringInteractive,
            child: Opacity(
              opacity: ringOpacity,
              child: _OrbitalRingPortalView(
                width: width,
                height: height,
                isDark: isDark,
                isMobile: isMobile,
                isTablet: isTablet,
                scrollSpinProgress: progress,
                ringZoom: ringZoom,
                centerOpacity: centerOpacity,
                centerScale: centerScale,
                pointer: _pointer,
                hoveredTile: _hoveredRingTile,
                onHoverTile: (tile) => setState(() => _hoveredRingTile = tile),
                onTapTile: (projectIdx) {
                  setState(() => _selectedProject = projectIdx);
                  ProjectDetailModal.show(context, projectIdx);
                },
                onDiveInside: () => _animateToStageOffset(diveDistance),
              ),
            ),
          ),
      ],
    );
  }
}

class _OrbitalRingPortalView extends StatelessWidget {
  final double width;
  final double height;
  final bool isDark;
  final bool isMobile;
  final bool isTablet;
  final double scrollSpinProgress;
  final double ringZoom;
  final double centerOpacity;
  final double centerScale;
  final Offset pointer;
  final int? hoveredTile;
  final ValueChanged<int?> onHoverTile;
  final ValueChanged<int> onTapTile;
  final VoidCallback onDiveInside;

  const _OrbitalRingPortalView({
    required this.width,
    required this.height,
    required this.isDark,
    required this.isMobile,
    required this.isTablet,
    required this.scrollSpinProgress,
    required this.ringZoom,
    required this.centerOpacity,
    required this.centerScale,
    required this.pointer,
    required this.hoveredTile,
    required this.onHoverTile,
    required this.onTapTile,
    required this.onDiveInside,
  });

  @override
  Widget build(BuildContext context) {
    final topSafePadding = isMobile ? 74.0 : 88.0;
    final usableHeight = math.max(360.0, height - topSafePadding - 24.0);
    final ringDiameter = isMobile
        ? math.min(width * 0.92, usableHeight * 0.78)
        : isTablet
            ? math.min(width * 0.74, usableHeight * 0.84)
            : math.min(width * 0.56, usableHeight * 0.90);

    final tiltX = (pointer.dy - 0.5) * 0.14;
    final tiltY = (pointer.dx - 0.5) * -0.16;

    // Stationary when not scrolling; spins smoothly clockwise/counter-clockwise only on scroll!
    final outerRotation = -math.pi / 12 + scrollSpinProgress * 1.15;
    final innerRotation = 0.14 - scrollSpinProgress * 1.65;

    final radius = ringDiameter / 2;
    final outerInnerR = radius * 0.72;
    final outerOuterR = radius * 0.99;
    final innerInnerR = radius * 0.48;
    final innerOuterR = radius * 0.69;

    final hollowDiameter = innerInnerR * 1.92;

    return Padding(
      padding: EdgeInsets.only(top: topSafePadding, bottom: 16),
      child: Stack(
        alignment: Alignment.center,
        children: [
          // Flanking editorial side notes (matching Image #1 layout on desktop/wide tablet)
          if (width >= 960) ...[
            Positioned(
              left: width * 0.045,
              width: math.min(200.0, width * 0.155),
              child: Opacity(
                opacity: centerOpacity,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'ENTRY PORTAL · 01',
                      style: TextStyle(
                        fontSize: 10.5,
                        letterSpacing: 1.5,
                        fontWeight: FontWeight.w700,
                        color: emberColor,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Scroll down to fly inside the curved 4K projects showcase, or tap any tile.',
                      style: TextStyle(
                        fontSize: 12,
                        height: 1.5,
                        color: (isDark ? Colors.white : lightTextColor)
                            .withValues(alpha: 0.68),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Positioned(
              right: width * 0.045,
              width: math.min(200.0, width * 0.155),
              child: Opacity(
                opacity: centerOpacity,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'FEATURED BUILDS',
                      textAlign: TextAlign.right,
                      style: TextStyle(
                        fontSize: 10.5,
                        letterSpacing: 1.5,
                        fontWeight: FontWeight.w700,
                        color: primaryColor,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      protfolioSubHeading,
                      textAlign: TextAlign.right,
                      maxLines: 3,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 12,
                        height: 1.5,
                        color: (isDark ? Colors.white : lightTextColor)
                            .withValues(alpha: 0.68),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],

          // Zooming concentric double ring of curved wedge project tiles
          Transform(
            alignment: Alignment.center,
            transform: Matrix4.identity()
              ..setEntry(3, 2, 0.0011)
              ..rotateX(tiltX * (1.0 - (ringZoom - 1.0).clamp(0.0, 1.0)))
              ..rotateY(tiltY * (1.0 - (ringZoom - 1.0).clamp(0.0, 1.0)))
              ..scaleByDouble(ringZoom, ringZoom, 1.0, 1.0),
            child: SizedBox(
              width: ringDiameter,
              height: ringDiameter,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  CustomPaint(
                    size: Size.square(ringDiameter),
                    painter: _OrbitalHaloPainter(
                      isDark: isDark,
                      outerR: outerOuterR,
                      innerR: innerInnerR,
                    ),
                  ),

                  // Outer Ring: 12 curved wedge screens inside GPU-cached RepaintBoundary
                  Transform.rotate(
                    angle: outerRotation,
                    child: RepaintBoundary(
                      child: Stack(
                        children: List.generate(12, (i) {
                          const count = 12;
                          const angleStep = (2 * math.pi) / count;
                          final angle = i * angleStep;
                          const sweep = angleStep - 0.055;
                          final projectIdx = i % projectUtils.length;
                          final tileId = i;
                          return _RingWedgeTile(
                            diameter: ringDiameter,
                            innerRadius: outerInnerR,
                            outerRadius: outerOuterR,
                            startAngle: angle,
                            sweepAngle: sweep,
                            project: projectUtils[projectIdx],
                            isHovered: hoveredTile == tileId,
                            onHover: (hover) =>
                                onHoverTile(hover ? tileId : null),
                            onTap: () => onTapTile(projectIdx),
                          );
                        }),
                      ),
                    ),
                  ),

                  // Inner Ring: 10 counter-rotating curved wedge screens inside GPU-cached RepaintBoundary
                  Transform.rotate(
                    angle: innerRotation,
                    child: RepaintBoundary(
                      child: Stack(
                        children: List.generate(10, (i) {
                          const count = 10;
                          const angleStep = (2 * math.pi) / count;
                          final angle = i * angleStep;
                          const sweep = angleStep - 0.068;
                          final projectIdx = (i + 2) % projectUtils.length;
                          final tileId = 100 + i;
                          return _RingWedgeTile(
                            diameter: ringDiameter,
                            innerRadius: innerInnerR,
                            outerRadius: innerOuterR,
                            startAngle: angle,
                            sweepAngle: sweep,
                            project: projectUtils[projectIdx],
                            isHovered: hoveredTile == tileId,
                            onHover: (hover) =>
                                onHoverTile(hover ? tileId : null),
                            onTap: () => onTapTile(projectIdx),
                          );
                        }),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),

          // Center Portal Typography: "I'm Asif" + typing role animation + interactive actions
          Opacity(
            opacity: centerOpacity,
            child: Transform.scale(
              scale: centerScale,
              child: SizedBox(
                width: hollowDiameter,
                height: hollowDiameter,
                child: Center(
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: ConstrainedBox(
                      constraints: BoxConstraints(
                        maxWidth: math.max(250.0, hollowDiameter * 0.94),
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          ShaderMask(
                            shaderCallback: (bounds) => LinearGradient(
                              colors: isDark
                                  ? [
                                      Colors.white,
                                      const Color(0xFFE2E8F0),
                                      primaryColor.withValues(alpha: 0.92),
                                    ]
                                  : [
                                      const Color(0xFF1E1B4B),
                                      const Color(0xFF0F172A),
                                      const Color(0xFF0284C7),
                                    ],
                            ).createShader(bounds),
                            child: Text(
                              "I'm Asif",
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontSize: isMobile
                                    ? 24
                                    : isTablet
                                        ? 32
                                        : 42,
                                fontWeight: FontWeight.w800,
                                letterSpacing: -0.6,
                                height: 1.08,
                                color: Colors.white,
                              ),
                            ),
                          ),
                          const SizedBox(height: 6),
                          SizedBox(
                            height: isMobile ? 22 : 30,
                            child: Center(
                              child: DefaultTextStyle(
                                style: TextStyle(
                                  fontSize: isMobile
                                      ? 12.5
                                      : isTablet
                                          ? 15.5
                                          : 18,
                                  fontWeight: FontWeight.w500,
                                  color: isDark
                                      ? Colors.white.withValues(alpha: 0.86)
                                      : lightTextColor.withValues(alpha: 0.86),
                                ),
                                child: AnimatedTextKit(
                                  isRepeatingAnimation: true,
                                  repeatForever: true,
                                  pause: const Duration(milliseconds: 1100),
                                  animatedTexts: [
                                    TyperAnimatedText(
                                      animationtxt1.trim(),
                                      speed: const Duration(milliseconds: 52),
                                      textAlign: TextAlign.center,
                                    ),
                                    TyperAnimatedText(
                                      animationtxt2.trim(),
                                      speed: const Duration(milliseconds: 52),
                                      textAlign: TextAlign.center,
                                    ),
                                    TyperAnimatedText(
                                      animationtxt3.trim(),
                                      speed: const Duration(milliseconds: 52),
                                      textAlign: TextAlign.center,
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                          SizedBox(height: isMobile ? 10 : 16),
                          Wrap(
                            alignment: WrapAlignment.center,
                            spacing: 8,
                            runSpacing: 8,
                            children: [
                              _PortalPillButton(
                                icon: Icons.arrow_downward_rounded,
                                label: 'Dive Inside',
                                primary: true,
                                isDark: isDark,
                                compact: isMobile,
                                onTap: onDiveInside,
                              ),
                              _PortalPillButton(
                                icon: Icons.download_rounded,
                                label: 'Download CV',
                                primary: false,
                                isDark: isDark,
                                compact: isMobile,
                                onTap: () => openURL(resume),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),

          // Bottom scroll hint cue inside Stage 1
          if (height >= 540)
            Positioned(
              bottom: 14,
              child: Opacity(
                opacity: centerOpacity * 0.85,
                child: GestureDetector(
                  onTap: onDiveInside,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(20),
                      color: (isDark ? Colors.black : Colors.white)
                          .withValues(alpha: 0.35),
                      border: Border.all(
                        color: (isDark ? Colors.white : Colors.black)
                            .withValues(alpha: 0.14),
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.mouse_rounded,
                          size: 14,
                          color: primaryColor,
                        ),
                        const SizedBox(width: 6),
                        Text(
                          'Scroll to dive through the portal',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w500,
                            color: (isDark ? Colors.white : lightTextColor)
                                .withValues(alpha: 0.78),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _RingWedgeTile extends StatelessWidget {
  final double diameter;
  final double innerRadius;
  final double outerRadius;
  final double startAngle;
  final double sweepAngle;
  final ProjectUtils project;
  final bool isHovered;
  final ValueChanged<bool> onHover;
  final VoidCallback onTap;

  const _RingWedgeTile({
    required this.diameter,
    required this.innerRadius,
    required this.outerRadius,
    required this.startAngle,
    required this.sweepAngle,
    required this.project,
    required this.isHovered,
    required this.onHover,
    required this.onTap,
  });

  Path _buildWedgePath(Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final outerRect = Rect.fromCircle(center: center, radius: outerRadius);
    final innerRect = Rect.fromCircle(center: center, radius: innerRadius);
    return Path()
      ..arcTo(outerRect, startAngle, sweepAngle, false)
      ..arcTo(innerRect, startAngle + sweepAngle, -sweepAngle, false)
      ..close();
  }

  @override
  Widget build(BuildContext context) {
    final path = _buildWedgePath(Size.square(diameter));
    final midAngle = startAngle + sweepAngle / 2;
    final radialMid = (innerRadius + outerRadius) / 2;
    final thickness = outerRadius - innerRadius;
    final boxW = math.max(thickness * 2.6, outerRadius * sweepAngle * 1.25) + 18;
    final boxH = thickness * 1.38 + 18;
    final centerCoord = diameter / 2;

    return Positioned.fill(
      child: _PathHitClip(
        path: path,
        child: MouseRegion(
          cursor: SystemMouseCursors.click,
          onEnter: (_) => onHover(true),
          onExit: (_) => onHover(false),
          child: GestureDetector(
            onTap: onTap,
            child: AnimatedScale(
              scale: isHovered ? 1.04 : 1.0,
              duration: const Duration(milliseconds: 180),
              curve: Curves.easeOutCubic,
              child: CustomPaint(
                foregroundPainter: _WedgeRimPainter(
                  path: path,
                  accent: project.accentColor,
                  isHovered: isHovered,
                ),
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    Transform.rotate(
                      angle: midAngle + math.pi / 2,
                      alignment: Alignment.center,
                      child: Stack(
                        clipBehavior: Clip.none,
                        children: [
                          Positioned(
                            left: centerCoord - boxW / 2,
                            top: centerCoord - radialMid - boxH / 2,
                            width: boxW,
                            height: boxH,
                            child: Image.asset(
                              project.banners,
                              fit: BoxFit.cover,
                              filterQuality: FilterQuality.high,
                            ),
                          ),
                        ],
                      ),
                    ),
                    DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: RadialGradient(
                          center: Alignment(
                            math.cos(midAngle) * 0.65,
                            math.sin(midAngle) * 0.65,
                          ),
                          radius: 0.72,
                          colors: [
                            project.accentColor.withValues(
                              alpha: isHovered ? 0.34 : 0.10,
                            ),
                            Colors.black.withValues(
                              alpha: isHovered ? 0.08 : 0.24,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _PathHitClip extends SingleChildRenderObjectWidget {
  final Path path;

  const _PathHitClip({required this.path, required super.child});

  @override
  RenderObject createRenderObject(BuildContext context) {
    return _RenderPathHitClip(path: path);
  }

  @override
  void updateRenderObject(
    BuildContext context,
    covariant _RenderPathHitClip renderObject,
  ) {
    renderObject.path = path;
  }
}

class _RenderPathHitClip extends RenderProxyBox {
  Path _path;

  _RenderPathHitClip({required Path path}) : _path = path;

  set path(Path value) {
    _path = value;
    markNeedsPaint();
  }

  @override
  bool hitTest(BoxHitTestResult result, {required Offset position}) {
    if (!_path.contains(position)) return false;
    return super.hitTest(result, position: position);
  }

  @override
  void paint(PaintingContext context, Offset offset) {
    context.pushClipPath(
      needsCompositing,
      offset,
      Offset.zero & size,
      _path,
      super.paint,
    );
  }
}

class _WedgeRimPainter extends CustomPainter {
  final Path path;
  final Color accent;
  final bool isHovered;

  const _WedgeRimPainter({
    required this.path,
    required this.accent,
    required this.isHovered,
  });

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawPath(
      path,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = isHovered ? 2.4 : 1.1
        ..color = isHovered ? accent : Colors.white.withValues(alpha: 0.36),
    );
  }

  @override
  bool shouldRepaint(covariant _WedgeRimPainter oldDelegate) {
    return oldDelegate.isHovered != isHovered || oldDelegate.accent != accent;
  }
}

class _PanoramicArenaView extends StatelessWidget {
  final double width;
  final double height;
  final bool isDark;
  final bool isMobile;
  final bool isTablet;
  final int? hoveredTile;
  final int selectedProject;
  final void Function(int? tileId) onHoverTile;
  final void Function(int tileId, int projectIndex) onSelectTile;
  final VoidCallback onReplayPortal;
  final VoidCallback onExploreContact;

  const _PanoramicArenaView({
    required this.width,
    required this.height,
    required this.isDark,
    required this.isMobile,
    required this.isTablet,
    required this.hoveredTile,
    required this.selectedProject,
    required this.onHoverTile,
    required this.onSelectTile,
    required this.onReplayPortal,
    required this.onExploreContact,
  });

  @override
  Widget build(BuildContext context) {
    final topPad = isMobile ? 64.0 : 82.0;
    final crestY = height * 0.77;
    final stageTop = topPad;
    final wallHeight = math.max(300.0, (height * 0.72) - stageTop);
    final stageCenterX = width / 2;

    final cardW = isMobile
        ? (width * 0.25).clamp(84.0, 124.0)
        : isTablet
            ? (width * 0.205).clamp(150.0, 200.0)
            : (width * 0.185).clamp(180.0, 260.0);
    final cardH = cardW * 0.58;

    // Stationary 3x5 curved cylindrical theater wall matching reference #2 (zero movement)
    final rowYs = <double>[
      stageTop + wallHeight * 0.10,
      stageTop + wallHeight * 0.42,
      stageTop + wallHeight * 0.75,
    ];

    final slots = <({
      int id,
      int projectIdx,
      double theta,
      int rowIdx,
      String badge,
    })>[
      for (int rowIdx = 0; rowIdx < 3; rowIdx++)
        for (int col = -2; col <= 2; col++)
          (
            id: rowIdx * 10 + (col + 2),
            projectIdx: (rowIdx * 2 + (col + 2)) % projectUtils.length,
            theta: col * 0.445,
            rowIdx: rowIdx,
            badge:
                '4K · 0${((rowIdx * 2 + (col + 2)) % projectUtils.length) + 1}',
          ),
    ];

    final renderNodes = <({double depth, Widget widget})>[];
    final radiusX = width * (isMobile ? 0.49 : 0.475);

    for (final slot in slots) {
      final theta = slot.theta;
      final sinT = math.sin(theta);
      final cosT = math.cos(theta);

      final isHovered = hoveredTile == slot.id;
      final project = projectUtils[slot.projectIdx];

      final x = stageCenterX + sinT * radiusX;
      final curveScale = 0.88 + (1.0 - cosT) * 0.34;
      final rowBend = (slot.rowIdx - 1) * (1.0 - cosT) * (wallHeight * 0.08);
      final y = rowYs[slot.rowIdx] + rowBend;

      final rotateY = theta * 0.64;
      final rotateX = -(slot.rowIdx - 1) * 0.08;
      final depth = (1.0 - cosT) + (isHovered ? 2.0 : 0.0);

      renderNodes.add((
        depth: depth,
        widget: Positioned(
          left: x - cardW / 2,
          top: y - cardH / 2,
          width: cardW,
          height: cardH,
          child: Transform(
            alignment: Alignment.center,
            transform: Matrix4.identity()
              ..setEntry(3, 2, 0.0010)
              ..rotateY(rotateY)
              ..rotateX(rotateX)
              ..scaleByDouble(curveScale, curveScale, 1.0, 1.0),
            child: _CrispPanoramicScreenCard(
              project: project,
              badge: slot.badge,
              isHighlighted: isHovered,
              onHover: (hovering) => onHoverTile(hovering ? slot.id : null),
              onTap: () => onSelectTile(slot.id, slot.projectIdx),
            ),
          ),
        ),
      ));
    }

    renderNodes.sort((a, b) => a.depth.compareTo(b.depth));

    final personHeight = (height * 0.42).clamp(200.0, 390.0);
    final personWidth = personHeight * (298.0 / 912.0);
    // Ground Asif's front & back sneakers squarely onto the rocky plateau terrace
    final personTop = crestY - personHeight + 24.0;
    final moundWidth = math.min(width * 0.60, 560.0);
    final moundTop = crestY - 22.0;
    final moundHeight = math.max(110.0, height - moundTop + 4.0);

    return Stack(
      fit: StackFit.expand,
      children: [
        // 1. Stationary curved panoramic 3-row wall of 4K screens
        ...renderNodes.map((n) => n.widget),

        // 2. Sculpted terracotta earth / rock mound rising at bottom-center (like Image #2)
        Positioned(
          left: stageCenterX - moundWidth / 2,
          top: moundTop,
          width: moundWidth,
          height: moundHeight,
          child: IgnorePointer(
            child: CustomPaint(
              painter: _RockyMoundPainter(isDark: isDark),
            ),
          ),
        ),

        // 3. Soft warm sunlight glow behind the standing center figure
        Positioned(
          left: stageCenterX - personWidth * 1.4,
          top: personTop - personHeight * 0.10,
          width: personWidth * 2.8,
          height: personHeight * 1.15,
          child: IgnorePointer(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: RadialGradient(
                  colors: [
                    Colors.white.withValues(alpha: isDark ? 0.24 : 0.30),
                    emberColor.withValues(alpha: isDark ? 0.22 : 0.14),
                    Colors.transparent,
                  ],
                  stops: const [0.0, 0.42, 1.0],
                ),
              ),
            ),
          ),
        ),

        // 4. Realistic ground contact shadows directly under BOTH of Asif's sneakers
        Positioned(
          left: stageCenterX - personWidth * 0.45,
          top: crestY + 2,
          width: personWidth * 0.52,
          height: 14,
          child: IgnorePointer(
            child: DecoratedBox(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(100),
                gradient: RadialGradient(
                  colors: [
                    Colors.black.withValues(alpha: 0.55),
                    Colors.black.withValues(alpha: 0.16),
                    Colors.transparent,
                  ],
                ),
              ),
            ),
          ),
        ),
        Positioned(
          left: stageCenterX - personWidth * 0.04,
          top: crestY + 13,
          width: personWidth * 0.46,
          height: 14,
          child: IgnorePointer(
            child: DecoratedBox(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(100),
                gradient: RadialGradient(
                  colors: [
                    Colors.black.withValues(alpha: 0.62),
                    Colors.black.withValues(alpha: 0.18),
                    Colors.transparent,
                  ],
                ),
              ),
            ),
          ),
        ),

        // 5. Asif's full-body cutout standing grounded right on top of the rocky mound
        Positioned(
          left: stageCenterX - personWidth / 2,
          top: personTop,
          width: personWidth,
          height: personHeight,
          child: IgnorePointer(
            child: Image.asset(
              StaticImage.standing,
              fit: BoxFit.contain,
              alignment: Alignment.bottomCenter,
              filterQuality: FilterQuality.high,
            ),
          ),
        ),

        // 6. Subtle bottom corner navigation pills (leaving center mound completely clear)
        Positioned(
          left: 16,
          bottom: 14,
          child: _PortalPillButton(
            icon: Icons.arrow_upward_rounded,
            label: 'Exit Ring',
            primary: false,
            isDark: isDark,
            compact: true,
            onTap: onReplayPortal,
          ),
        ),
        Positioned(
          right: 16,
          bottom: 14,
          child: Wrap(
            spacing: 8,
            runSpacing: 6,
            children: [
              _PortalPillButton(
                icon: Icons.open_in_new_rounded,
                label: 'See More',
                primary: false,
                isDark: isDark,
                compact: true,
                onTap: () => openURL(gitHub),
              ),
              _PortalPillButton(
                icon: Icons.keyboard_double_arrow_down_rounded,
                label: isMobile ? 'Services' : 'Services & More',
                primary: true,
                isDark: isDark,
                compact: true,
                onTap: onExploreContact,
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _RockyMoundPainter extends CustomPainter {
  final bool isDark;

  const _RockyMoundPainter({required this.isDark});

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    final w = size.width;
    final h = size.height;

    final basePath = Path()
      ..moveTo(0, h)
      ..lineTo(w * 0.05, h * 0.80)
      ..lineTo(w * 0.14, h * 0.58)
      ..lineTo(w * 0.23, h * 0.30)
      ..lineTo(w * 0.31, h * 0.08)
      ..quadraticBezierTo(w * 0.50, h * 0.01, w * 0.69, h * 0.08)
      ..lineTo(w * 0.78, h * 0.30)
      ..lineTo(w * 0.88, h * 0.58)
      ..lineTo(w * 0.95, h * 0.80)
      ..lineTo(w, h)
      ..close();

    final rect = Offset.zero & size;
    canvas.drawPath(
      basePath,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: isDark
              ? [
                  const Color(0xFFE38B62),
                  const Color(0xFFB55431),
                  const Color(0xFF7B2E19),
                  const Color(0xFF3E150B),
                ]
              : [
                  const Color(0xFFF3B38E),
                  const Color(0xFFD67B52),
                  const Color(0xFF9F4727),
                  const Color(0xFF6A2B17),
                ],
          stops: const [0.0, 0.25, 0.62, 1.0],
        ).createShader(rect),
    );

    // Sculpted sandstone ridge highlights & wide top standing terrace
    final highlightRidge = Path()
      ..moveTo(w * 0.24, h * 0.32)
      ..lineTo(w * 0.32, h * 0.09)
      ..quadraticBezierTo(w * 0.50, h * 0.02, w * 0.68, h * 0.09)
      ..lineTo(w * 0.62, h * 0.24)
      ..lineTo(w * 0.38, h * 0.23)
      ..close();

    canvas.drawPath(
      highlightRidge,
      Paint()
        ..color = (isDark ? const Color(0xFFF6AD82) : const Color(0xFFFFD4B8))
            .withValues(alpha: 0.46),
    );

    final rightShadowFacet = Path()
      ..moveTo(w * 0.58, h * 0.24)
      ..lineTo(w * 0.66, h * 0.15)
      ..lineTo(w * 0.86, h * 0.60)
      ..lineTo(w * 0.99, h)
      ..lineTo(w * 0.56, h)
      ..lineTo(w * 0.63, h * 0.56)
      ..close();

    canvas.drawPath(
      rightShadowFacet,
      Paint()
        ..color = const Color(0xFF2B0D06).withValues(alpha: 0.32),
    );

    final leftSlopeCrag = Path()
      ..moveTo(w * 0.15, h * 0.63)
      ..lineTo(w * 0.32, h * 0.40)
      ..lineTo(w * 0.40, h * 0.72)
      ..lineTo(w * 0.22, h)
      ..lineTo(w * 0.02, h)
      ..close();

    canvas.drawPath(
      leftSlopeCrag,
      Paint()
        ..color = const Color(0xFF3E140B).withValues(alpha: 0.26),
    );
  }

  @override
  bool shouldRepaint(covariant _RockyMoundPainter oldDelegate) {
    return oldDelegate.isDark != isDark;
  }
}

class _CrispPanoramicScreenCard extends StatelessWidget {
  final ProjectUtils project;
  final String badge;
  final bool isHighlighted;
  final ValueChanged<bool> onHover;
  final VoidCallback onTap;

  const _CrispPanoramicScreenCard({
    required this.project,
    required this.badge,
    required this.isHighlighted,
    required this.onHover,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => onHover(true),
      onExit: (_) => onHover(false),
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: isHighlighted
                  ? project.accentColor
                  : Colors.white.withValues(alpha: 0.34),
              width: isHighlighted ? 2.2 : 1.2,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.45),
                blurRadius: 20,
                offset: const Offset(0, 10),
              ),
              if (isHighlighted)
                BoxShadow(
                  color: project.accentColor.withValues(alpha: 0.55),
                  blurRadius: 28,
                  spreadRadius: 1,
                ),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(12.5),
            child: Stack(
              fit: StackFit.expand,
              children: [
                Image.asset(
                  project.banners,
                  fit: BoxFit.cover,
                  filterQuality: FilterQuality.high,
                ),
                DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        Colors.black.withValues(alpha: 0.12),
                        Colors.transparent,
                        Colors.black.withValues(alpha: 0.86),
                      ],
                      stops: const [0.0, 0.52, 1.0],
                    ),
                  ),
                ),
                Positioned(
                  top: 8,
                  left: 10,
                  right: 10,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Flexible(
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 7,
                            vertical: 2.5,
                          ),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(8),
                            color: Colors.black.withValues(alpha: 0.62),
                            border: Border.all(
                              color: Colors.white.withValues(alpha: 0.2),
                            ),
                          ),
                          child: Text(
                            badge,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 8.5,
                              letterSpacing: 0.9,
                              fontWeight: FontWeight.w700,
                              color: project.accentColor,
                            ),
                          ),
                        ),
                      ),
                      if (isHighlighted) ...[
                        const SizedBox(width: 4),
                        Icon(
                          Icons.open_in_full_rounded,
                          size: 14,
                          color: Colors.white.withValues(alpha: 0.92),
                        ),
                      ],
                    ],
                  ),
                ),
                Positioned(
                  left: 10,
                  right: 10,
                  bottom: 8,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        project.titles,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                          letterSpacing: 0.2,
                        ),
                      ),
                      Text(
                        project.subtitle,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 9.5,
                          color: Colors.white.withValues(alpha: 0.78),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _PortalPillButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool primary;
  final bool isDark;
  final bool compact;
  final VoidCallback onTap;

  const _PortalPillButton({
    required this.icon,
    required this.label,
    required this.primary,
    required this.isDark,
    required this.compact,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          padding: EdgeInsets.symmetric(
            horizontal: compact ? 11 : 14,
            vertical: compact ? 6 : 8,
          ),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(24),
            gradient: primary ? emberCyanGradient : null,
            color: primary
                ? null
                : (isDark ? Colors.white : Colors.black)
                    .withValues(alpha: 0.10),
            border: primary
                ? null
                : Border.all(
                    color: (isDark ? Colors.white : Colors.black)
                        .withValues(alpha: 0.24),
                  ),
            boxShadow: primary
                ? [
                    BoxShadow(
                      color: emberColor.withValues(alpha: 0.35),
                      blurRadius: 16,
                      offset: const Offset(0, 4),
                    ),
                  ]
                : null,
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                icon,
                size: compact ? 13 : 15,
                color: primary
                    ? Colors.white
                    : (isDark ? Colors.white : lightTextColor),
              ),
              const SizedBox(width: 5),
              Flexible(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: compact ? 11 : 12,
                    fontWeight: FontWeight.w700,
                    color: primary
                        ? Colors.white
                        : (isDark ? Colors.white : lightTextColor),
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

class _OrbitalHaloPainter extends CustomPainter {
  final bool isDark;
  final double outerR;
  final double innerR;

  const _OrbitalHaloPainter({
    required this.isDark,
    required this.outerR,
    required this.innerR,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    final center = Offset(size.width / 2, size.height / 2);

    canvas.drawCircle(
      center,
      (outerR + innerR) / 2,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = outerR - innerR
        ..color = emberColor.withValues(alpha: isDark ? 0.08 : 0.06),
    );

    canvas.drawCircle(
      center,
      innerR,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.4
        ..color = primaryColor.withValues(alpha: isDark ? 0.35 : 0.28),
    );
  }

  @override
  bool shouldRepaint(covariant _OrbitalHaloPainter oldDelegate) {
    return oldDelegate.isDark != isDark ||
        oldDelegate.outerR != outerR ||
        oldDelegate.innerR != innerR;
  }
}

class _PortalAtmospherePainter extends CustomPainter {
  final bool isDark;
  final double diveProgress;
  final double warpIntensity;
  final Offset pointer;
  final double time;

  const _PortalAtmospherePainter({
    required this.isDark,
    required this.diveProgress,
    required this.warpIntensity,
    required this.pointer,
    required this.time,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    final rect = Offset.zero & size;
    final center = Offset(
      size.width * 0.5 + (pointer.dx - 0.5) * 28,
      size.height * 0.52 + (pointer.dy - 0.5) * 20,
    );

    final studioEdge = Color.lerp(
      isDark ? const Color(0xFF0A080C) : const Color(0xFFF3F5FB),
      isDark ? const Color(0xFF2B110A) : const Color(0xFFF9EFE6),
      diveProgress,
    )!;
    final glowMid = Color.lerp(
      isDark ? const Color(0xFF4B2518) : const Color(0xFFFFE5D0),
      isDark ? const Color(0xFFBD5327) : const Color(0xFFFFCFAA),
      diveProgress,
    )!;
    final glowCore = Color.lerp(
      isDark ? const Color(0xFF743B27) : const Color(0xFFFFF0E0),
      isDark ? const Color(0xFFEA7D43) : const Color(0xFFFFE6CE),
      diveProgress,
    )!;

    canvas.drawRect(
      rect,
      Paint()
        ..shader = RadialGradient(
          center: Alignment(
            (center.dx / size.width - 0.5) * 2,
            (center.dy / size.height - 0.5) * 2,
          ),
          radius: 0.92 + diveProgress * 0.25,
          colors: [glowCore, glowMid, studioEdge],
          stops: const [0.0, 0.45, 1.0],
        ).createShader(rect),
    );

    if (diveProgress > 0.15) {
      final floorAlpha = ((diveProgress - 0.15) / 0.65).clamp(0.0, 1.0);
      final floorRect = Rect.fromLTWH(
        -size.width * 0.1,
        size.height * 0.68,
        size.width * 1.2,
        size.height * 0.52,
      );
      canvas.drawOval(
        floorRect,
        Paint()
          ..shader = RadialGradient(
            center: const Alignment(0, -0.35),
            radius: 0.9,
            colors: [
              (isDark ? const Color(0xFFDF7442) : const Color(0xFFF7C9A4))
                  .withValues(alpha: 0.42 * floorAlpha),
              (isDark ? const Color(0xFF240F0A) : const Color(0xFFDEC3AF))
                  .withValues(alpha: 0.88 * floorAlpha),
            ],
          ).createShader(floorRect),
      );
    }

    if (warpIntensity > 0.02) {
      final streakPaint = Paint()..strokeCap = StrokeCap.round;
      final maxR = size.longestSide * 0.8;
      for (int i = 0; i < 28; i++) {
        final angle = (i / 28) * 2 * math.pi + time * 0.06;
        final innerR = maxR * (0.14 + (i % 3) * 0.06);
        final outerR = innerR + maxR * (0.24 + (i % 4) * 0.08) * warpIntensity;
        streakPaint
          ..strokeWidth = 1.1 + (i % 3) * 0.7
          ..color = (i.isEven ? Colors.white : primaryColor)
              .withValues(alpha: warpIntensity * 0.28);
        canvas.drawLine(
          center + Offset(math.cos(angle) * innerR, math.sin(angle) * innerR),
          center + Offset(math.cos(angle) * outerR, math.sin(angle) * outerR),
          streakPaint,
        );
      }
    }
  }

  @override
  bool shouldRepaint(covariant _PortalAtmospherePainter oldDelegate) {
    return oldDelegate.isDark != isDark ||
        oldDelegate.diveProgress != diveProgress ||
        oldDelegate.warpIntensity != warpIntensity ||
        oldDelegate.pointer != pointer ||
        oldDelegate.time != time;
  }
}
