import 'package:flutter/material.dart';

class ProjectUtils {
  final String banners;
  final String icons;
  final String titles;
  final String subtitle;
  final String description;
  final String links;
  final String category;
  final Color accentColor;
  final List<String> techStack;
  final List<String> highlights;

  ProjectUtils({
    required this.banners,
    required this.icons,
    required this.titles,
    required this.subtitle,
    required this.description,
    required this.links,
    required this.category,
    required this.accentColor,
    required this.techStack,
    required this.highlights,
  });
}

List<ProjectUtils> projectUtils = [
  ProjectUtils(
    banners: 'assets/imgs/02.png',
    icons: 'assets/imgs/flutter.png',
    titles: 'JU Bus Route Tracer',
    subtitle: 'Real-Time Campus Transit Companion',
    category: 'MOBILE · MAPS',
    accentColor: const Color(0xFF09FBD3),
    description:
        'This is Fully functional Jahangirnagar University Bus Route Tracer App by using flutter, source code is also available, check below.',
    links: 'https://github.com/asifjahan1/JU-Bus-Route-Tracer',
    techStack: ['Flutter', 'Dart', 'Route Mapping', 'Android / iOS'],
    highlights: [
      'Interactive university bus route & stop discovery',
      'Clean schedule lookup built for daily campus commuters',
      'Responsive Flutter mobile UI with fast navigation',
    ],
  ),
  ProjectUtils(
    banners: 'assets/imgs/1.png',
    icons: 'assets/imgs/flutter.png',
    titles: 'Flutter News Reader',
    subtitle: 'Curated Editorial Feed & Reader',
    category: 'MOBILE · API',
    accentColor: const Color(0xFFFF8A3D),
    description:
        'This is a News Reader App Design using Flutter, file is also available, check below.',
    links: 'https://github.com/asifjahan1/Flutter-News-Reader',
    techStack: ['Flutter', 'REST API', 'Clean UI', 'State Management'],
    highlights: [
      'Modern editorial card typography and category browsing',
      'Smooth article detail transitions and image caching',
      'Modular Flutter architecture with reusable widgets',
    ],
  ),
  ProjectUtils(
    banners: 'assets/imgs/03.png',
    icons: 'assets/imgs/flutter.png',
    titles: 'Custom Bottom Navigation Bar',
    subtitle: 'Motion-Driven Navigation Component',
    category: 'UI KIT · MOTION',
    accentColor: const Color(0xFFFE53BB),
    description:
        'This is a just Fully function Custom Bottom Navigation Bar by using flutter, source code is also available, check below.',
    links: 'https://github.com/asifjahan1/custom_bottom_navbar',
    techStack: ['Flutter', 'CustomPainter', 'Implicit Animations', 'UI Kit'],
    highlights: [
      'Fluid animated active-tab morphing and micro-interactions',
      'Drop-in reusable navigation bar widget for Flutter apps',
      'Customizable icons, badges, and gradient highlights',
    ],
  ),
  ProjectUtils(
    banners: 'assets/imgs/04.png',
    icons: 'assets/imgs/flutter.png',
    titles: 'Weather Application',
    subtitle: 'Atmospheric Live Forecast Experience',
    category: 'MOBILE · WEATHER',
    accentColor: const Color(0xFF60A5FA),
    description:
        'This is Weather App by using flutter, source code is also available, check below.',
    links: 'https://github.com/asifjahan1/Weather-App',
    techStack: ['Flutter', 'Weather API', 'Async Streams', 'Adaptive UI'],
    highlights: [
      'Real-time temperature, humidity, and forecast cards',
      'Condition-aware visual indicators and clean metrics',
      'Fast city lookup with responsive layout scaling',
    ],
  ),
];
