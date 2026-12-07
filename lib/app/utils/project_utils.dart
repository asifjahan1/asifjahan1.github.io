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
    banners: 'assets/imgs/proj_ju_bus.png',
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
    banners: 'assets/imgs/proj_news_reader.png',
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
  // ProjectUtils(
  //   banners: 'assets/imgs/proj_custom_navbar.png',
  //   icons: 'assets/imgs/flutter.png',
  //   titles: 'Custom Bottom Navigation Bar',
  //   subtitle: 'Motion-Driven Navigation Component',
  //   category: 'UI KIT · MOTION',
  //   accentColor: const Color(0xFFFE53BB),
  //   description:
  //       'This is a just Fully function Custom Bottom Navigation Bar by using flutter, source code is also available, check below.',
  //   links: 'https://github.com/asifjahan1/custom_bottom_navbar',
  //   techStack: ['Flutter', 'CustomPainter', 'Implicit Animations', 'UI Kit'],
  //   highlights: [
  //     'Fluid animated active-tab morphing and micro-interactions',
  //     'Drop-in reusable navigation bar widget for Flutter apps',
  //     'Customizable icons, badges, and gradient highlights',
  //   ],
  // ),
  ProjectUtils(
    banners: 'assets/imgs/proj_weather_app.png',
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
  ProjectUtils(
    banners: 'assets/imgs/proj_flightos.png',
    icons: 'assets/imgs/flutter.png',
    titles: 'FlightOS',
    subtitle: 'USA Airbase & Live Airspace Radar',
    category: 'AVIONICS · RADAR',
    accentColor: const Color(0xFF00E5FF),
    description:
        'Real-time aviation radar platform displaying U.S. Airbases nationwide alongside live aircraft flying overhead at the user\'s location with altitude, latitude/longitude, and flight telemetry.',
    links: 'https://github.com/asifjahan1/FlightOS',
    techStack: [
      'Flutter',
      'Live Radar',
      'ADS-B Telemetry',
      'Geolocation',
      'USA Airbases',
    ],
    highlights: [
      'Maps U.S. Airbases nationwide with live radar sector overlays',
      'Tracks aircraft currently flying over the user\'s real-time location',
      'Displays live altitude, latitude/longitude, heading, and flight data',
    ],
  ),
  ProjectUtils(
    banners: 'assets/imgs/proj_skynav.png',
    icons: 'assets/imgs/flutter.png',
    titles: 'SkyNav',
    subtitle: 'Offline-First Desktop EFB & Navigation',
    category: 'DESKTOP · EFB',
    accentColor: const Color(0xFF38BDF8),
    description:
        'Professional offline-first Electronic Flight Bag (EFB) and Aviation Navigation Platform for Linux, Windows, and macOS inspired by Garmin Pilot and ForeFlight—built with Clean Architecture (BLoC, GetIt & Injectable, Drift SQLite, and Dio).',
    links: 'https://github.com/asifjahan1',
    techStack: [
      'Flutter Desktop',
      'BLoC & GetIt',
      'Drift SQLite',
      'OpenSky ADS-B',
      'Dio & METAR/TAF',
    ],
    highlights: [
      'IP geolocation + Drift SQLite AirportDao spawns ownship at nearest airport within 60 miles',
      'Live OpenSkyTrafficService ADS-B stream renders real overhead traffic & METAR/TAF weather',
      'Offline flutter_map engine, TAWS airspace/terrain proximity alerts & window_manager kiosk support',
    ],
  ),
  ProjectUtils(
    banners: 'assets/imgs/proj_omnicam.png',
    icons: 'assets/imgs/flutter.png',
    titles: 'OmniCam',
    subtitle: 'Real-Time RTSP Server & Live Camera',
    category: 'MOBILE · STREAMING',
    accentColor: const Color(0xFFFE53BB),
    description:
        'Real-time Flutter RTSP server that turns your Android device into a hardware-accelerated H.264/H.265 broadcaster over local Wi-Fi—with hidden private sandbox recording and instant "Recent Lives" playback via flutter_vlc_player.',
    links: 'https://github.com/asifjahan1/OmniCam',
    techStack: [
      'Flutter & GetX',
      'Kotlin Camera2',
      'RootEncoder RTSP',
      'flutter_vlc_player',
      'H.264 / H.265',
    ],
    highlights: [
      'Broadcasts live Camera2 feeds over local RTSP (e.g. rtsp://192.168.x.x:8080/live) via RootEncoder',
      'Hidden native recording stores past lives in a private sandbox (flutter_secure_storage) without cluttering the gallery',
      'Real-time "Recent Lives" playback via flutter_vlc_player with resolution, bitrate, FPS & dual-camera controls',
    ],
  ),
  ProjectUtils(
    banners: 'assets/imgs/proj_gps_spoof_share.png',
    icons: 'assets/imgs/flutter.png',
    titles: 'GPS Spoof Share',
    subtitle: 'Android Mock GPS to iOS via BLE',
    category: 'NATIVE · BLE',
    accentColor: const Color(0xFF22D3EE),
    description:
        'Cross-platform Flutter app pairing native Kotlin and Swift over Bluetooth Low Energy (BLE)—spoofing Android system GPS via LocationManager.addTestProvider and streaming mock coordinates live to an iOS central map tracker.',
    links: 'https://github.com/asifjahan1/gps_spoof_share',
    techStack: [
      'Flutter & GetX',
      'Kotlin + Swift',
      'BLE Peripheral/Central',
      'Google Maps',
      'Firebase Auth',
    ],
    highlights: [
      'Android BLE Peripheral (SpoofService.kt) injects mock coordinates via LocationManager.addTestProvider',
      'iOS BLE Central (CBCentralManager in AppDelegate.swift) syncs coordinates via MethodChannel native_bridge',
      'Live Google Maps tracking UI gated with Firebase Anonymous Authentication',
    ],
  ),
  ProjectUtils(
    banners: 'assets/imgs/proj_room_scanner.png',
    icons: 'assets/imgs/flutter.png',
    titles: 'Room Scanner 3D',
    subtitle: 'Non-LiDAR NPU Spatial Measurement Engine',
    category: '3D VISION · EDGE AI',
    accentColor: const Color(0xFF818CF8),
    description:
        'Device-free spatial measurement engine capturing DIN 18202-compliant 3D point clouds and planar geometry on standard RGB + IMU smartphones—delegating monocular depth ML to the device NPU via C++/Rust FFI while keeping the Flutter UI locked at 60Hz.',
    links: 'https://github.com/asifjahan1/Room-Scanner3D',
    techStack: [
      'Flutter 60Hz UI',
      'C++ / Rust FFI',
      'NPU Monocular Depth',
      'SLAM & Point Cloud',
      'DIN 18202 · VOB/C',
    ],
    highlights: [
      'Hardware-agnostic 4-layer pipeline: AR/IMU ingestion, NPU depth maps, SLAM 3D assembly & voxel planar cleanup',
      'Bypasses hardware LiDAR via Neural Engine / Hexagon DSP depth inference decoupled from the 60Hz Flutter thread',
      'OBJ/PLY geometry exports validated through a Tri-State VOB/C human-in-the-loop billing & compliance workflow',
    ],
  ),
];
