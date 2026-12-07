part of '../main_section.dart';

class _Body extends StatelessWidget {
  const _Body();

  @override
  Widget build(BuildContext context) {
    final scrollProvider = Provider.of<ScrollProvider>(context, listen: false);

    return SingleChildScrollView(
      controller: scrollProvider.scrollController,
      physics: const BouncingScrollPhysics(),
      child: Column(
        children: [
          KeyedSubtree(
            key: scrollProvider.sectionKeys[0],
            child: HomePage(
              worksAnchorKey: scrollProvider.sectionKeys[1],
            ),
          ),
          KeyedSubtree(
            key: scrollProvider.sectionKeys[2],
            child: const Services(),
          ),
          KeyedSubtree(
            key: scrollProvider.sectionKeys[3],
            child: const Contact(),
          ),
          const Footer(),
        ],
      ),
    );
  }
}
