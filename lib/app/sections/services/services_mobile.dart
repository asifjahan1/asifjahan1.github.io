part of 'services.dart';

class ServiceMobile extends StatelessWidget {
  const ServiceMobile({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 16, bottom: 24),
      child: Column(
        children: [
          const CustomSectionHeading(text: '\nWhat Flutter can do?'),
          const SizedBox(height: 10),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 8.w),
            child: CustomSectionSubHeading(text: servicesSubHeading),
          ),
          const SizedBox(height: 20),
          CarouselSlider.builder(
            itemCount: servicesUtils.length,
            itemBuilder: (BuildContext context, int itemIndex, int realIndex) =>
                Padding(
              padding: const EdgeInsets.symmetric(vertical: 6),
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: _ServiceCard(
                  service: servicesUtils[itemIndex],
                  index: itemIndex,
                ),
              ),
            ),
            options: CarouselOptions(
              viewportFraction: Responsive.isTablet(context) ? 0.56 : 0.78,
              height: 330,
              autoPlay: true,
              autoPlayInterval: const Duration(seconds: 5),
              enlargeCenterPage: true,
              autoPlayCurve: Curves.fastOutSlowIn,
              autoPlayAnimationDuration: const Duration(milliseconds: 800),
              enableInfiniteScroll: false,
            ),
          )
        ],
      ),
    );
  }
}
