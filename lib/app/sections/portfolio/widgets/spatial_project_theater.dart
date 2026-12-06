import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:portfolio_website/app/sections/portfolio/widgets/project_detail_modal.dart';
import 'package:portfolio_website/app/utils/project_utils.dart';
import 'package:portfolio_website/app/widgets/fluted_glass_overlay.dart';
import 'package:portfolio_website/changes/img.dart';
import 'package:portfolio_website/core/color/colors.dart';
import 'package:portfolio_website/core/configs/configs.dart';
import 'package:portfolio_website/core/providers/scroll_provider.dart';
import 'package:provider/provider.dart';

enum TheaterMode { panoramicStage, orbitalRing }

class _ScreenNode {
  final int projectIndex;
  final String badge;
  final double tierOffset;
  final double baseAngle;

  const _ScreenNode({
    required this.projectIndex,
    required this.badge,
    required this.tierOffset,
    required this.baseAngle,
  });
}

class SpatialProjectTheater extends StatefulWidget {
  const SpatialProjectTheater({super.key});

  @override
  State<SpatialProjectTheater> createState() => _SpatialProjectTheaterState();
}

class _SpatialProjectTheaterState extends State<SpatialProjectTheater>
    with SingleTickerProviderStateMixin {
  late final AnimationController _orbitController;
  TheaterMode _mode = TheaterMode.panoramicStage;
  double _manualRotation = 0.0;
  int _selectedNodeIndex = 0;
  int? _hoveredNodeIndex;
  Offset _pointer = const Offset(0.5, 0.5);
  bool _isDragging = false;

  // 8 spatial screens surrounding Asif in the center (2 curated angles per project)
  static final List<_ScreenNode> _nodes = List.generate(8, (i) {
    final projectIndex = i % projectUtils.length;
    final isUpper = i.isEven;
    return _ScreenNode(
      projectIndex: projectIndex,
      badge: i < 4 ? 'LIVE BUILD' : 'UI & CODE',
      tierOffset: isUpper ? -0.58 : 0.55,
      baseAngle: (i / 8) * 2 * math.pi,
    );
  });

  @override
  void initState() {
    super.initState();
    _orbitController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 28),
    )..repeat();
  }

  @override
  void dispose() {
    _orbitController.dispose();
    super.dispose();
  }

  void _focusProject(int projectIndex) {
    setState(() {
      _selectedNodeIndex = projectIndex;
      // Rotate stage smoothly toward the selected node
      final targetAngle = -_nodes[projectIndex].baseAngle;
      _manualRotation = targetAngle;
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
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final viewportHeight = MediaQuery.of(context).size.height;
    final scrollProvider = _maybeScrollProvider(context);
    final scrollVis =
        scrollProvider?.sectionVisibility(2, viewportHeight) ?? 1.0;
    final scrollDrift = (scrollProvider?.scrollOffset ?? 0.0) * 0.0018;

    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        final isCompact = width < 640;
        final isTablet = width >= 640 && width < 1024;
        final stageHeight = isCompact
            ? 460.0
            : isTablet
                ? 540.0
                : 620.0;

        final activeNode = _nodes[_hoveredNodeIndex ?? _selectedNodeIndex];
        final activeProject = projectUtils[activeNode.projectIndex];

        return Column(
          children: [
            // Mode Switcher & Interactive Hint Bar
            Wrap(
              alignment: WrapAlignment.center,
              spacing: 10,
              runSpacing: 8,
              children: [
                _ModeChip(
                  icon: Icons.view_in_ar_rounded,
                  label: '3D Panoramic Stage',
                  selected: _mode == TheaterMode.panoramicStage,
                  onTap: () =>
                      setState(() => _mode = TheaterMode.panoramicStage),
                ),
                _ModeChip(
                  icon: Icons.motion_photos_on_rounded,
                  label: 'Orbital Ring View',
                  selected: _mode == TheaterMode.orbitalRing,
                  onTap: () => setState(() => _mode = TheaterMode.orbitalRing),
                ),
              ],
            ),
            const SizedBox(height: 18),

            // 3D Stage Container
            MouseRegion(
              onHover: (event) {
                if (width <= 0) return;
                setState(() {
                  _pointer = Offset(
                    (event.localPosition.dx / width).clamp(0.0, 1.0),
                    (event.localPosition.dy / stageHeight).clamp(0.0, 1.0),
                  );
                });
              },
              onExit: (_) => setState(() {
                _pointer = const Offset(0.5, 0.5);
                _hoveredNodeIndex = null;
              }),
              child: GestureDetector(
                onHorizontalDragStart: (_) =>
                    setState(() => _isDragging = true),
                onHorizontalDragUpdate: (details) {
                  setState(() {
                    _manualRotation += details.delta.dx * 0.007;
                  });
                },
                onHorizontalDragEnd: (_) => setState(() => _isDragging = false),
                child: Container(
                  width: double.infinity,
                  height: stageHeight,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(28),
                    gradient: RadialGradient(
                      center: const Alignment(0, 0.12),
                      radius: 0.95,
                      colors: isDark
                          ? [
                              emberColor.withValues(alpha: 0.18),
                              const Color(0xFF141226).withValues(alpha: 0.90),
                              const Color(0xFF060711).withValues(alpha: 0.96),
                            ]
                          : [
                              emberColor.withValues(alpha: 0.14),
                              const Color(0xFFE7ECF8).withValues(alpha: 0.92),
                              const Color(0xFFF6F7FB).withValues(alpha: 0.98),
                            ],
                      stops: const [0.0, 0.52, 1.0],
                    ),
                    border: Border.all(
                      color: (isDark ? Colors.white : Colors.black)
                          .withValues(alpha: 0.11),
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: activeProject.accentColor
                            .withValues(alpha: isDark ? 0.18 : 0.12),
                        blurRadius: 38,
                        offset: const Offset(0, 16),
                      ),
                    ],
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(28),
                    child: RepaintBoundary(
                      child: AnimatedBuilder(
                        animation: _orbitController,
                        builder: (context, _) {
                          final autoSpin =
                              (_hoveredNodeIndex == null && !_isDragging)
                                  ? _orbitController.value * 2 * math.pi
                                  : _orbitController.value * 2 * math.pi * 0.3;
                          final totalRotation =
                              autoSpin + _manualRotation + scrollDrift;

                          // Scroll-linked unfold factor (0.55 -> 1.0 as section scrolls in)
                          final unfold =
                              0.68 + 0.32 * Curves.easeOut.transform(scrollVis);

                          return _buildStageLayers(
                            context: context,
                            width: width,
                            height: stageHeight,
                            rotation: totalRotation,
                            unfold: unfold,
                            isDark: isDark,
                            isCompact: isCompact,
                            activeProject: activeProject,
                          );
                        },
                      ),
                    ),
                  ),
                ),
              ),
            ),

            const SizedBox(height: 18),

            // Active Spotlight Bar + Project Quick Selector Pills
            _BottomTheaterDock(
              activeProject: activeProject,
              selectedIndex: _selectedNodeIndex % projectUtils.length,
              onSelect: (index) => _focusProject(index),
              onInspect: () =>
                  ProjectDetailModal.show(context, activeNode.projectIndex),
            ),
          ],
        );
      },
    );
  }

  Widget _buildStageLayers({
    required BuildContext context,
    required double width,
    required double height,
    required double rotation,
    required double unfold,
    required bool isDark,
    required bool isCompact,
    required ProjectUtils activeProject,
  }) {
    final centerX = width / 2;
    final centerY =
        _mode == TheaterMode.panoramicStage ? height * 0.50 : height * 0.50;

    final tiltX = (_pointer.dy - 0.5) * 0.16;
    final tiltY = (_pointer.dx - 0.5) * 0.18;

    final cardW = isCompact
        ? (width * 0.36).clamp(112.0, 150.0)
        : (width * 0.21).clamp(165.0, 235.0);
    final cardH = cardW * 0.66;

    final rx = _mode == TheaterMode.panoramicStage
        ? (width * (isCompact ? 0.36 : 0.38)) * unfold
        : (width * (isCompact ? 0.34 : 0.31)) * unfold;
    final ry = _mode == TheaterMode.panoramicStage
        ? height * 0.11
        : height * 0.33 * unfold;

    final portraitSize = isCompact ? 116.0 : 162.0;

    // Compute 3D projection for each node
    final projected =
        <({int index, double x, double y, double z, double angle})>[];
    for (int i = 0; i < _nodes.length; i++) {
      final node = _nodes[i];
      final angle = node.baseAngle + rotation;
      final cosA = math.cos(angle);
      final sinA = math.sin(angle);

      if (_mode == TheaterMode.panoramicStage) {
        // Horizontal 3D cylinder wrap with upper & lower panoramic rows around center portrait
        final x = sinA * rx + (_pointer.dx - 0.5) * 20;
        final z = cosA; // -1 (back) to +1 (front)
        final tierY = node.tierOffset * (height * 0.24) * (0.85 + 0.15 * z);
        final y = tierY + (-cosA * ry * 0.45) + (_pointer.dy - 0.5) * 14;
        projected.add((index: i, x: x, y: y, z: z, angle: angle));
      } else {
        // Screenshot 2 inspired: tilted 360° Orbital Ring around the center portrait
        final x = math.cos(angle) * rx + (_pointer.dx - 0.5) * 16;
        final y = math.sin(angle) * ry + (_pointer.dy - 0.5) * 16;
        final z = math.sin(angle) * 0.75; // subtle depth tilt
        projected.add((index: i, x: x, y: y, z: z, angle: angle));
      }
    }

    // Build render list with explicit depth for true back-to-front painter's order
    final renderEntries = <({double depth, Widget widget})>[];

    // Find hovered/selected screen position for tether beam
    Offset? targetScreenOffset;
    final focusIdx = _hoveredNodeIndex ?? _selectedNodeIndex;
    for (final p in projected) {
      if (p.index == focusIdx) {
        targetScreenOffset = Offset(centerX + p.x, centerY + p.y);
      }
    }

    // Center Portrait Pedestal (at z = 0.05 so back screens pass behind Asif!)
    renderEntries.add((
      depth: 0.05,
      widget: Positioned(
        left: centerX - portraitSize * 0.85,
        top: centerY - portraitSize * 0.78,
        width: portraitSize * 1.7,
        height: portraitSize * 1.75,
        child: _CenterPortraitPedestal(
          size: portraitSize,
          isDark: isDark,
          accentColor: activeProject.accentColor,
          mode: _mode,
          tiltX: tiltX,
          tiltY: tiltY,
        ),
      ),
    ));

    // Surrounding Project Screens
    for (final item in projected) {
      final node = _nodes[item.index];
      final project = projectUtils[node.projectIndex];
      final isHovered = _hoveredNodeIndex == item.index;
      final isSelected = _selectedNodeIndex == item.index;

      // Scale & opacity based on Z depth
      final depthNorm = (item.z + 1) / 2; // 0 (back) -> 1 (front)
      final scale = (0.64 + depthNorm * 0.42) * (isHovered ? 1.12 : 1.0);
      final opacity = (0.45 + depthNorm * 0.55).clamp(0.4, 1.0);

      final rotY = _mode == TheaterMode.panoramicStage
          ? -math.sin(item.angle) * 0.55
          : (math.cos(item.angle) * 0.25);
      final rotX = _mode == TheaterMode.panoramicStage
          ? -node.tierOffset * 0.14
          : -math.sin(item.angle) * 0.18;

      renderEntries.add((
        depth: item.z + (isHovered ? 2.5 : 0.0),
        widget: Positioned(
          left: centerX + item.x - cardW / 2,
          top: centerY + item.y - cardH / 2,
          width: cardW,
          height: cardH,
          child: Opacity(
            opacity: isHovered ? 1.0 : opacity,
            child: Transform(
              alignment: Alignment.center,
              transform: Matrix4.identity()
                ..setEntry(3, 2, 0.0014)
                ..rotateY(rotY + tiltY * 0.4)
                ..rotateX(rotX + tiltX * 0.4)
                ..scaleByDouble(scale, scale, 1.0, 1.0),
              child: _SpatialProjectScreen(
                project: project,
                badge: node.badge,
                isHighlighted: isHovered || isSelected,
                onHover: (hovering) {
                  setState(() {
                    _hoveredNodeIndex = hovering ? item.index : null;
                  });
                },
                onTap: () {
                  setState(() => _selectedNodeIndex = item.index);
                  ProjectDetailModal.show(context, node.projectIndex);
                },
              ),
            ),
          ),
        ),
      ));
    }

    renderEntries.sort((a, b) => a.depth.compareTo(b.depth));

    return Stack(
      children: [
        // Stage atmospheric horizon floor & orbital guidelines
        Positioned.fill(
          child: CustomPaint(
            painter: _StageBackdropPainter(
              mode: _mode,
              isDark: isDark,
              rotation: rotation,
              accentColor: activeProject.accentColor,
              center: Offset(centerX, centerY),
              targetOffset: targetScreenOffset,
            ),
          ),
        ),

        // Sorted 3D screens + Center Portrait
        ...renderEntries.map((e) => e.widget),

        // Top Stage Telemetry Overlay
        Positioned(
          top: 14,
          left: 16,
          right: 16,
          child: Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 8,
            runSpacing: 6,
            children: [
              _StageTag(
                icon: Icons.touch_app_rounded,
                text: isCompact
                    ? 'Swipe · Tap any screen'
                    : 'Drag to orbit · Click any screen to inspect',
                isDark: isDark,
              ),
              if (!isCompact)
                _StageTag(
                  icon: Icons.layers_rounded,
                  text: '${_nodes.length} SPATIAL SCREENS',
                  isDark: isDark,
                ),
            ],
          ),
        ),
      ],
    );
  }
}

class _CenterPortraitPedestal extends StatelessWidget {
  final double size;
  final bool isDark;
  final Color accentColor;
  final TheaterMode mode;
  final double tiltX;
  final double tiltY;

  const _CenterPortraitPedestal({
    required this.size,
    required this.isDark,
    required this.accentColor,
    required this.mode,
    required this.tiltX,
    required this.tiltY,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Transform(
          alignment: Alignment.center,
          transform: Matrix4.identity()
            ..setEntry(3, 2, 0.0012)
            ..rotateX(tiltX * 0.5)
            ..rotateY(tiltY * 0.5),
          child: Container(
            width: size,
            height: size,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [emberColor, accentColor, secondaryColor],
              ),
              boxShadow: [
                BoxShadow(
                  color: accentColor.withValues(alpha: 0.45),
                  blurRadius: 36,
                  spreadRadius: 3,
                ),
                BoxShadow(
                  color: emberColor.withValues(alpha: 0.35),
                  blurRadius: 48,
                  offset: const Offset(0, 14),
                ),
              ],
            ),
            padding: const EdgeInsets.all(4),
            child: ClipOval(
              child: Stack(
                fit: StackFit.expand,
                children: [
                  Container(color: const Color(0xFF0A0D18)),
                  Image.asset(
                    StaticImage.profile,
                    fit: BoxFit.cover,
                    alignment: Alignment.topCenter,
                  ),
                  DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: RadialGradient(
                        radius: 0.92,
                        colors: [
                          Colors.transparent,
                          Colors.transparent,
                          const Color(0xFF060711).withValues(alpha: 0.65),
                        ],
                        stops: const [0.0, 0.68, 1.0],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(height: 10),
        // Glowing architectural pedestal plate / label
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            color: (isDark ? const Color(0xFF0B0E1C) : Colors.white)
                .withValues(alpha: 0.88),
            border: Border.all(
              color: accentColor.withValues(alpha: 0.55),
            ),
            boxShadow: [
              BoxShadow(
                color: accentColor.withValues(alpha: 0.3),
                blurRadius: 16,
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'MD. ASIF JAHAN',
                style: TextStyle(
                  fontSize: size < 130 ? 10 : 11.5,
                  letterSpacing: 1.4,
                  fontWeight: FontWeight.w700,
                  color: isDark ? Colors.white : lightTextColor,
                ),
              ),
              Text(
                mode == TheaterMode.orbitalRing
                    ? 'Flutter & Web Architect'
                    : 'Center Stage · Pick a Screen',
                style: TextStyle(
                  fontSize: size < 130 ? 9 : 10,
                  color: accentColor,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _SpatialProjectScreen extends StatelessWidget {
  final ProjectUtils project;
  final String badge;
  final bool isHighlighted;
  final ValueChanged<bool> onHover;
  final VoidCallback onTap;

  const _SpatialProjectScreen({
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
          duration: const Duration(milliseconds: 220),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: isHighlighted
                  ? project.accentColor
                  : Colors.white.withValues(alpha: 0.24),
              width: isHighlighted ? 2.0 : 1.1,
            ),
            boxShadow: [
              BoxShadow(
                color: project.accentColor
                    .withValues(alpha: isHighlighted ? 0.55 : 0.18),
                blurRadius: isHighlighted ? 26 : 12,
                spreadRadius: isHighlighted ? 2 : 0,
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(13),
            child: Stack(
              fit: StackFit.expand,
              children: [
                Image.asset(
                  project.banners,
                  fit: BoxFit.cover,
                ),
                // Fluted glass accent strip on side edge
                Positioned(
                  top: 0,
                  bottom: 0,
                  right: 0,
                  width: 34,
                  child: FlutedGlassOverlay(
                    ribCount: 6,
                    intensity: 0.2,
                    child: const SizedBox.expand(),
                  ),
                ),
                // Cinematic bottom gradient & screen HUD
                DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        Colors.black.withValues(alpha: 0.25),
                        Colors.transparent,
                        Colors.black.withValues(alpha: 0.88),
                      ],
                      stops: const [0.0, 0.38, 1.0],
                    ),
                  ),
                ),
                Positioned(
                  top: 7,
                  left: 8,
                  right: 8,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          _dot(emberColor),
                          const SizedBox(width: 4),
                          _dot(project.accentColor),
                        ],
                      ),
                      const SizedBox(width: 4),
                      Flexible(
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 6,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(6),
                            color: Colors.black.withValues(alpha: 0.6),
                          ),
                          child: Text(
                            badge,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 8.5,
                              letterSpacing: 0.8,
                              fontWeight: FontWeight.w700,
                              color: project.accentColor,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                Positioned(
                  left: 9,
                  right: 9,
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
                          color: Colors.white,
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      Text(
                        project.category,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: Colors.white.withValues(alpha: 0.72),
                          fontSize: 9.5,
                          fontWeight: FontWeight.w500,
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

  Widget _dot(Color color) => Container(
        width: 6,
        height: 6,
        decoration: BoxDecoration(shape: BoxShape.circle, color: color),
      );
}

class _StageBackdropPainter extends CustomPainter {
  final TheaterMode mode;
  final bool isDark;
  final double rotation;
  final Color accentColor;
  final Offset center;
  final Offset? targetOffset;

  const _StageBackdropPainter({
    required this.mode,
    required this.isDark,
    required this.rotation,
    required this.accentColor,
    required this.center,
    required this.targetOffset,
  });

  @override
  void paint(Canvas canvas, Size size) {
    // 1. Mars/Ember-inspired glowing stage horizon floor in panoramic mode
    if (mode == TheaterMode.panoramicStage) {
      final floorRect = Rect.fromLTWH(
        0,
        size.height * 0.66,
        size.width,
        size.height * 0.34,
      );
      canvas.drawRect(
        floorRect,
        Paint()
          ..shader = LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Colors.transparent,
              emberColor.withValues(alpha: isDark ? 0.16 : 0.08),
              emberColor.withValues(alpha: isDark ? 0.30 : 0.16),
            ],
          ).createShader(floorRect),
      );

      // Perspective radial floor rings under Asif
      for (int i = 1; i <= 3; i++) {
        final w = size.width * (0.24 + i * 0.18);
        final h = w * 0.22;
        final ovalRect = Rect.fromCenter(
          center: Offset(center.dx, center.dy + size.height * 0.21),
          width: w,
          height: h,
        );
        canvas.drawOval(
          ovalRect,
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1.2
            ..color = accentColor.withValues(alpha: 0.24 / i),
        );
      }
    } else {
      // Orbital Ring circular guides (Screenshot 2)
      final maxR = math.min(size.width, size.height) * 0.41;
      for (final factor in [0.52, 0.78, 0.98]) {
        canvas.drawCircle(
          center,
          maxR * factor,
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1.1
            ..color = accentColor.withValues(alpha: 0.16),
        );
      }
    }

    // 2. Holographic tether beam connecting Center Portrait to active screen
    if (targetOffset != null) {
      final path = Path()
        ..moveTo(center.dx, center.dy)
        ..quadraticBezierTo(
          (center.dx + targetOffset!.dx) / 2,
          center.dy - 40,
          targetOffset!.dx,
          targetOffset!.dy,
        );

      canvas.drawPath(
        path,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.0
          ..shader = LinearGradient(
            colors: [
              emberColor.withValues(alpha: 0.7),
              accentColor.withValues(alpha: 0.9),
            ],
          ).createShader(Rect.fromPoints(center, targetOffset!)),
      );
    }
  }

  @override
  bool shouldRepaint(covariant _StageBackdropPainter oldDelegate) {
    return oldDelegate.mode != mode ||
        oldDelegate.isDark != isDark ||
        oldDelegate.rotation != rotation ||
        oldDelegate.accentColor != accentColor ||
        oldDelegate.targetOffset != targetOffset;
  }
}

class _ModeChip extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _ModeChip({
    required this.icon,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 220),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(24),
            gradient: selected ? emberCyanGradient : null,
            color: selected
                ? null
                : (isDark ? Colors.white : Colors.black)
                    .withValues(alpha: 0.06),
            border: Border.all(
              color: selected
                  ? primaryColor
                  : (isDark ? Colors.white : Colors.black)
                      .withValues(alpha: 0.14),
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                icon,
                size: 16,
                color: selected
                    ? Colors.white
                    : (isDark ? Colors.white70 : lightTextColor),
              ),
              const SizedBox(width: 7),
              Text(
                label,
                style: TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w600,
                  color: selected
                      ? Colors.white
                      : (isDark ? Colors.white70 : lightTextColor),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _StageTag extends StatelessWidget {
  final IconData icon;
  final String text;
  final bool isDark;

  const _StageTag({
    required this.icon,
    required this.text,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(18),
        color: (isDark ? Colors.black : Colors.white).withValues(alpha: 0.45),
        border: Border.all(
          color: (isDark ? Colors.white : Colors.black).withValues(alpha: 0.14),
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            icon,
            size: 13,
            color: isDark ? primaryColor : const Color(0xFF0F766E),
          ),
          const SizedBox(width: 6),
          Text(
            text,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w500,
              color: (isDark ? Colors.white : lightTextColor)
                  .withValues(alpha: 0.85),
            ),
          ),
        ],
      ),
    );
  }
}

class _BottomTheaterDock extends StatelessWidget {
  final ProjectUtils activeProject;
  final int selectedIndex;
  final ValueChanged<int> onSelect;
  final VoidCallback onInspect;

  const _BottomTheaterDock({
    required this.activeProject,
    required this.selectedIndex,
    required this.onSelect,
    required this.onInspect,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        color: (isDark ? const Color(0xFF0D1020) : Colors.white)
            .withValues(alpha: isDark ? 0.78 : 0.90),
        border: Border.all(
          color: activeProject.accentColor.withValues(alpha: 0.35),
        ),
      ),
      child: Column(
        children: [
          Wrap(
            alignment: WrapAlignment.center,
            spacing: 8,
            runSpacing: 8,
            children: List.generate(projectUtils.length, (i) {
              final p = projectUtils[i];
              final isSelected = i == selectedIndex;
              return ChoiceChip(
                selected: isSelected,
                label: Text(
                  p.titles,
                  style: TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w600,
                    color: isSelected ? Colors.black : theme.textColor,
                  ),
                ),
                selectedColor: p.accentColor,
                backgroundColor: (isDark ? Colors.white : Colors.black)
                    .withValues(alpha: 0.06),
                side: BorderSide(
                  color: isSelected
                      ? p.accentColor
                      : (isDark ? Colors.white : Colors.black)
                          .withValues(alpha: 0.14),
                ),
                onSelected: (_) => onSelect(i),
              );
            }),
          ),
          const SizedBox(height: 12),
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 12,
            runSpacing: 8,
            children: [
              Text(
                '${activeProject.titles} — ${activeProject.subtitle}',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 13.5,
                  fontWeight: FontWeight.w500,
                  color: theme.textColor.withValues(alpha: 0.85),
                ),
              ),
              ElevatedButton.icon(
                onPressed: onInspect,
                style: ElevatedButton.styleFrom(
                  backgroundColor: activeProject.accentColor,
                  foregroundColor: Colors.black,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                icon: const Icon(Icons.open_in_full_rounded, size: 16),
                label: const Text(
                  'Inspect Project',
                  style: TextStyle(fontWeight: FontWeight.w700),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
