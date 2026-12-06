part of 'services.dart';

class ServiceDesktop extends StatefulWidget {
  const ServiceDesktop({super.key});

  @override
  ServiceDesktopState createState() => ServiceDesktopState();
}

class ServiceDesktopState extends State<ServiceDesktop> {
  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;

    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: size.width > 1240 ? size.width * 0.08 : size.width * 0.05,
      ).copyWith(top: 32, bottom: 56),
      child: Column(
        children: [
          const CustomSectionHeading(text: '\nWhat I can do?'),
          const SizedBox(height: 10),
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 720),
            child: CustomSectionSubHeading(text: servicesSubHeading),
          ),
          SizedBox(height: 2.5.w),
          Wrap(
            spacing: 24,
            runSpacing: 24,
            alignment: WrapAlignment.center,
            crossAxisAlignment: WrapCrossAlignment.start,
            children: servicesUtils
                .asMap()
                .entries
                .map(
                  (e) => EntranceFader(
                    offset: const Offset(0, 28),
                    delay: Duration(milliseconds: 100 * e.key),
                    duration: const Duration(milliseconds: 500),
                    child: _ServiceCard(service: e.value, index: e.key),
                  ),
                )
                .toList(),
          ),
        ],
      ),
    );
  }
}
