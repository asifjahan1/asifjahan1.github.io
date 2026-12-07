import 'package:flutter/material.dart';

class ScrollProvider extends ChangeNotifier {
  final ScrollController scrollController = ScrollController();
  final List<GlobalKey> sectionKeys = List.generate(4, (_) => GlobalKey());
  final scrollDuration = const Duration(milliseconds: 900);

  double _scrollOffset = 0.0;
  double _maxScrollExtent = 1.0;
  int _activeIndex = 0;
  final Map<int, double> _sectionVisibilityCache = <int, double>{};

  double get scrollOffset => _scrollOffset;
  double get scrollProgress => _maxScrollExtent <= 0
      ? 0.0
      : (_scrollOffset / _maxScrollExtent).clamp(0.0, 1.0);
  int get activeIndex => _activeIndex;

  ScrollProvider() {
    scrollController.addListener(_onScroll);
  }

  RenderBox? _attachedSectionBox(int index) {
    if (index < 0 || index >= sectionKeys.length) return null;
    final ctx = sectionKeys[index].currentContext;
    if (ctx == null || !ctx.mounted) return null;
    final renderObject = ctx.findRenderObject();
    if (renderObject is! RenderBox ||
        !renderObject.attached ||
        !renderObject.hasSize ||
        renderObject.owner?.rootNode == null) {
      return null;
    }
    return renderObject;
  }

  void _onScroll() {
    if (!scrollController.hasClients) return;
    _scrollOffset = scrollController.offset;
    _maxScrollExtent = scrollController.position.maxScrollExtent;
    _updateActiveSection();
    notifyListeners();
  }

  void _updateActiveSection() {
    int current = 0;
    for (int i = 0; i < sectionKeys.length; i++) {
      final box = _attachedSectionBox(i);
      if (box == null ||
          box.debugNeedsLayout ||
          (box.owner?.debugDoingLayout ?? false)) {
        continue;
      }
      final top = box.localToGlobal(Offset.zero).dy;
      if (top <= 240) {
        current = i;
      }
    }
    _activeIndex = current;
  }

  /// Computes normalized visibility progress (0.0 -> 1.0) of a section in the viewport.
  double sectionVisibility(int index, double viewportHeight) {
    final box = _attachedSectionBox(index);
    if (box == null ||
        box.debugNeedsLayout ||
        (box.owner?.debugDoingLayout ?? false)) {
      return _sectionVisibilityCache[index] ?? 0.0;
    }
    final top = box.localToGlobal(Offset.zero).dy;
    final height = box.size.height;
    final total = viewportHeight + height;
    if (total <= 0) return 0.0;
    final visibility = ((viewportHeight - top) / total).clamp(0.0, 1.0);
    _sectionVisibilityCache[index] = visibility;
    return visibility;
  }

  void jumpTo(int index) {
    if (index == 0) {
      if (!scrollController.hasClients) return;
      scrollController.animateTo(
        0,
        duration: scrollDuration,
        curve: Curves.easeInOutCubic,
      );
      return;
    }
    if (index < 0 || index >= sectionKeys.length) return;
    final ctx = sectionKeys[index].currentContext;
    if (ctx == null || !ctx.mounted) return;
    Scrollable.ensureVisible(
      ctx,
      duration: scrollDuration,
      curve: Curves.easeInOutCubic,
      alignment: index == 1 ? 0.0 : 0.08,
    );
  }

  @override
  void dispose() {
    scrollController.removeListener(_onScroll);
    scrollController.dispose();
    super.dispose();
  }
}
