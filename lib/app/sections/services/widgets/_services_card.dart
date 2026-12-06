part of '../services.dart';

class _ServiceCard extends StatelessWidget {
  final ServicesUtils service;
  final int index;

  const _ServiceCard({required this.service, this.index = 0});

  static const List<Color> _accents = [
    primaryColor,
    emberColor,
    secondaryColor,
    Color(0xFF60A5FA),
  ];

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final accent = _accents[index % _accents.length];
    final cardWidth = Responsive.isDesktop(context)
        ? 275.0
        : Responsive.isTablet(context)
            ? 340.0
            : 270.0;

    return SizedBox(
      width: cardWidth,
      child: HoloTiltCard(
        borderRadius: 20,
        glowColor: accent,
        builder: (context, isHover) {
          return AnimatedContainer(
            duration: const Duration(milliseconds: 240),
            padding: const EdgeInsets.all(22),
            decoration: BoxDecoration(
              gradient: isHover
                  ? LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        accent.withValues(alpha: isDark ? 0.24 : 0.16),
                        isDark
                            ? const Color(0xFF15172B)
                            : const Color(0xFFF3F6FF),
                      ],
                    )
                  : theme.serviceCard,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: isHover
                    ? accent.withValues(alpha: 0.7)
                    : (isDark ? Colors.white : Colors.black)
                        .withValues(alpha: 0.10),
                width: 1.3,
              ),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      '0${index + 1}',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 1.2,
                        color: accent,
                      ),
                    ),
                    AnimatedContainer(
                      duration: const Duration(milliseconds: 220),
                      width: 8,
                      height: 8,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: isHover
                            ? accent
                            : theme.textColor.withValues(alpha: 0.25),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                AnimatedScale(
                  scale: isHover ? 1.08 : 1.0,
                  duration: const Duration(milliseconds: 220),
                  child: Container(
                    width: 86,
                    height: 86,
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: RadialGradient(
                        colors: [
                          accent.withValues(alpha: isHover ? 0.30 : 0.14),
                          Colors.transparent,
                        ],
                      ),
                      border: Border.all(
                        color: accent.withValues(alpha: isHover ? 0.6 : 0.25),
                      ),
                    ),
                    child: SvgPicture.asset(
                      service.icon,
                      fit: BoxFit.contain,
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  service.name,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 16.5,
                    fontWeight: FontWeight.w700,
                    color: theme.textColor,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  service.description,
                  textAlign: TextAlign.center,
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: theme.textColor.withValues(alpha: 0.72),
                    fontWeight: FontWeight.w400,
                    height: 1.45,
                    fontSize: 13,
                  ),
                ),
                const SizedBox(height: 16),
                Wrap(
                  alignment: WrapAlignment.center,
                  spacing: 6,
                  runSpacing: 6,
                  children: service.tool
                      .map(
                        (tool) => Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(14),
                            color: accent.withValues(alpha: 0.12),
                            border: Border.all(
                              color: accent.withValues(alpha: 0.35),
                            ),
                          ),
                          child: Text(
                            tool,
                            style: TextStyle(
                              fontSize: 11.5,
                              fontWeight: FontWeight.w600,
                              color: theme.textColor,
                            ),
                          ),
                        ),
                      )
                      .toList(),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
