import 'package:flutter/material.dart';

/// Application color palette designed for high contrast and modern aesthetics.
class AppColors {
  // Dark theme palette (default for operator dashboard)
  static const Color darkBackground = Color(0xFF0F172A); // Slate 900
  static const Color darkSurface = Color(0xFF1E293B);    // Slate 800
  static const Color darkSurfaceSubtle = Color(0xFF334155); // Slate 700
  static const Color darkBorder = Color(0xFF475569);     // Slate 600
  
  static const Color textPrimaryDark = Color(0xFFF8FAFC);   // Slate 50
  static const Color textSecondaryDark = Color(0xFF94A3B8); // Slate 400
  static const Color textMutedDark = Color(0xFF64748B);     // Slate 500

  // Light theme palette
  static const Color lightBackground = Color(0xFFF8FAFC);
  static const Color lightSurface = Color(0xFFFFFFFF);
  static const Color lightBorder = Color(0xFFE2E8F0);
  static const Color textPrimaryLight = Color(0xFF0F172A);
  static const Color textSecondaryLight = Color(0xFF475569);

  // Brand / Primary
  static const Color primary = Color(0xFF2563EB); // Royal Blue
  static const Color primaryHover = Color(0xFF1D4ED8);
  static const Color primaryLight = Color(0xFF60A5FA);

  // Status & Timing alerts
  static const Color success = Color(0xFF10B981); // Emerald 500
  static const Color warning = Color(0xFFF59E0B); // Amber 500
  static const Color critical = Color(0xFFEF4444); // Red 500
  static const Color info = Color(0xFF06B6D4);    // Cyan 500
  
  // Congregation Display Themes
  static const Color congregationDarkBg = Color(0xFF000000); // Pure deep black for projector contrast
  static const Color congregationDarkText = Color(0xFFFFFFFF); // Pure white

  static const Color congregationLightBg = Color(0xFFFFFFFF);
  static const Color congregationLightText = Color(0xFF0A0A0A);
}
