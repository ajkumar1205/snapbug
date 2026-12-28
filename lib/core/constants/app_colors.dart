import 'package:flutter/material.dart';

class AppColors {
  AppColors._();

  // Brand palette
  static const Color primary = Color(0xFFFFB020);
  static const Color primaryDark = Color(0xFFD98E04);
  static const Color secondary = Color(0xFF38BDF8);
  static const Color accentCoral = Color(0xFFFF5C5C);
  static const Color accentLime = Color(0xFF4ADE80);
  static const Color accentViolet = Color(0xFFA78BFA);

  // Dark theme surfaces
  static const Color darkBg = Color(0xFF0D111A);
  static const Color darkSurface = Color(0xFF151B28);
  static const Color darkSurfaceElevated = Color(0xFF1E2636);
  static const Color darkBorder = Color(0xFF283247);
  static const Color darkTextPrimary = Color(0xFFF3F6FC);
  static const Color darkTextSecondary = Color(0xFF9AA7C0);

  // Light theme surfaces
  static const Color lightBg = Color(0xFFF4F6FA);
  static const Color lightSurface = Color(0xFFFFFFFF);
  static const Color lightSurfaceElevated = Color(0xFFEBEFF6);
  static const Color lightBorder = Color(0xFFD6DEEC);
  static const Color lightTextPrimary = Color(0xFF121826);
  static const Color lightTextSecondary = Color(0xFF5A6780);

  // Severity colors
  static const Color severityLow = Color(0xFF38BDF8);
  static const Color severityMedium = Color(0xFFFFB020);
  static const Color severityHigh = Color(0xFFFF7A45);
  static const Color severityCritical = Color(0xFFEF4444);

  // Annotation swatches
  static const List<Color> annotationPalette = [
    Color(0xFFFF4D4F),
    Color(0xFFFFB020),
    Color(0xFF22D3EE),
    Color(0xFF4ADE80),
    Color(0xFFFFFFFF),
  ];

  // Collection accent swatches
  static const List<Color> collectionPalette = [
    Color(0xFFFFB020),
    Color(0xFF38BDF8),
    Color(0xFF4ADE80),
    Color(0xFFA78BFA),
    Color(0xFFFF5C5C),
    Color(0xFF2DD4BF),
  ];
}
