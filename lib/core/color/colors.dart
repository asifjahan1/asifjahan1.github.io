import 'package:flutter/material.dart';

const primaryColor = Color(0xFF09FBD3);
const secondaryColor = Color(0xFFFE53BB);
const emberColor = Color(0xFFFF8A3D);
const violetGlowColor = Color(0xFF7C3AED);

const textColor = Color(0xFF2B2B2B);
const lightgrayColor = Color(0x44948282);
const whiteColor = Color(0xFFFFFFFF);
const blackColor = Color(0xFF2B2B2B);

Color lightBackgroundColor = const Color(0xFFF6F7FB);
Color lightTextColor = const Color(0xFF27242D);

Color darkBackgroundColor = const Color(0xFF050711);
Color darkTextColor = const Color(0xFFF3F2FF);

const pinkpurple = LinearGradient(
  begin: Alignment.centerLeft,
  end: Alignment.centerRight,
  colors: [Color(0XFFaa367c), Color(0XFF4a2fbd)],
);

const emberCyanGradient = LinearGradient(
  begin: Alignment.topLeft,
  end: Alignment.bottomRight,
  colors: [Color(0xFFFF8A3D), Color(0xFFFE53BB), Color(0xFF09FBD3)],
);

const grayBack = LinearGradient(
  begin: Alignment.topLeft,
  end: Alignment.bottomRight,
  colors: [Color(0XFF1D1E2C), Color(0XFF0C0D18)],
);

const grayWhite = LinearGradient(
  begin: Alignment.topLeft,
  end: Alignment.bottomRight,
  colors: [Color(0xFFFFFFFF), Color(0xFFEEF1F9)],
);

const buttonGradi = LinearGradient(
  begin: Alignment.topLeft,
  end: Alignment.bottomRight,
  colors: [Color(0XFF09FBD3), Color(0XFF33BBCF), Color(0xFF6366F1)],
);

const contactGradi = LinearGradient(
  begin: Alignment.topLeft,
  end: Alignment.bottomRight,
  colors: [Color(0XFF181A28), Color(0XFF0A0B14)],
);

BoxShadow primaryColorShadow = BoxShadow(
  color: primaryColor.withAlpha(110),
  blurRadius: 20.0,
  spreadRadius: 1.0,
  offset: const Offset(0.0, 4.0),
);

BoxShadow emberColorShadow = BoxShadow(
  color: emberColor.withAlpha(100),
  blurRadius: 22.0,
  spreadRadius: 1.0,
  offset: const Offset(0.0, 4.0),
);

BoxShadow blackColorShadow = BoxShadow(
  color: Colors.black.withAlpha(110),
  blurRadius: 16.0,
  offset: const Offset(0.0, 6.0),
);
