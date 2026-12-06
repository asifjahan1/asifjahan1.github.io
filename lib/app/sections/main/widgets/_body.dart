part of '../main_section.dart';

class _Body extends StatelessWidget {
  const _Body();

  @override
  Widget build(BuildContext context) {
    final scrollProvider = Provider.of<ScrollProvider>(context, listen: false);
    final sectionCount = scrollProvider.sectionKeys.length;

    return SingleChildScrollView(
      controller: scrollProvider.scrollController,
      physics: const BouncingScrollPhysics(),
      child: Column(
        children: List.generate(BodyUtils.views.length, (index) {
          final child = BodyUtils.views[index];
          if (index < sectionCount) {
            return KeyedSubtree(
              key: scrollProvider.sectionKeys[index],
              child: child,
            );
          }
          return child;
        }),
      ),
    );
  }
}
