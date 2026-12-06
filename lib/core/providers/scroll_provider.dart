import 'package:flutter/material.dart';

class ScrollProvider extends ChangeNotifier {
  final ScrollController scrollController = ScrollController();
  final List<GlobalKey> sectionKeys = List.generate(4, (_) => GlobalKey());
  final scrollDuration = const Duration(milliseconds: 900);

  double _scrollOffset = 0.0;
  double _maxScrollExtent = 1.0;
  int _activeIndex = 0;

  double get scrollOffset => _scrollOffset;
  double get scrollProgress =>
      _maxScrollExtent <= 0 ? 0.0 : (_scrollOffset / _maxScrollExtent).clamp(0.0, 1.0);
  int get activeIndex => _activeIndex;

  ScrollProvider() {
    scrollController.addListener(_onScroll);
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
      final ctx = sectionKeys[i].currentContext;
      if (ctx == null) continue;
      final box = ctx.findRenderObject() as RenderBox?;
      if (box == null || !box.hasSize) continue;
      final top = box.localToGlobal(Offset.zero).dy;
      if (top <= 240) {
        current = i;
      }
    }
    _activeIndex = current;
  }

  /// Computes normalized visibility progress (0.0 -> 1.0) of a section in the viewport.
  double sectionVisibility(int index, double viewportHeight) {
    if (index < 0 || index >= sectionKeys.length) return 0.0;
    final ctx = sectionKeys[index].currentContext;
    if (ctx == null) return 0.0;
    final box = ctx.findRenderObject() as RenderBox?;
    if (box == null || !box.hasSize) return 0.0;
    final top = box.localToGlobal(Offset.zero).dy;
    final height = box.size.height;
    final total = viewportHeight + height;
    if (total <= 0) return 0.0;
    return ((viewportHeight - top) / total).clamp(0.0, 1.0);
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
    if (ctx == null) return;
    Scrollable.ensureVisible(
      ctx,
      duration: scrollDuration,
      curve: Curves.easeInOutCubic,
      alignment: 0.08,
    );
  }

  @override
  void dispose() {
    scrollController.removeListener(_onScroll);
    scrollController.dispose();
    super.dispose();
  }
}
