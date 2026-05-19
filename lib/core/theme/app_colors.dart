import 'package:flutter/material.dart';

/// Premium color palette for CivicLens
class AppColors {
  AppColors._();

  // ─── Primary Brand Colors ───────────────────────────────────
  static const Color primary = Color(0xFF6C5CE7);
  static const Color primaryLight = Color(0xFF9B8FFF);
  static const Color primaryDark = Color(0xFF4834D4);

  // ─── Accent Colors ─────────────────────────────────────────
  static const Color accent = Color(0xFF00D2D3);
  static const Color accentLight = Color(0xFF54E5E5);
  static const Color accentDark = Color(0xFF009F9F);

  // ─── Gradient Colors ───────────────────────────────────────
  static const Color gradientStart = Color(0xFF6C5CE7);
  static const Color gradientMiddle = Color(0xFF8E7CF8);
  static const Color gradientEnd = Color(0xFF00D2D3);

  // ─── Semantic Colors ───────────────────────────────────────
  static const Color verified = Color(0xFF00B894);
  static const Color fake = Color(0xFFFF6B6B);
  static const Color warning = Color(0xFFFFA726);
  static const Color info = Color(0xFF74B9FF);
  static const Color neutral = Color(0xFF636E72);

  // ─── Trust Score Colors ────────────────────────────────────
  static const Color trustHigh = Color(0xFF00B894);
  static const Color trustMedium = Color(0xFFFFA726);
  static const Color trustLow = Color(0xFFFF6B6B);

  // ─── Light Theme Colors ────────────────────────────────────
  static const Color lightBackground = Color(0xFFF8F9FE);
  static const Color lightSurface = Color(0xFFFFFFFF);
  static const Color lightCard = Color(0xFFFFFFFF);
  static const Color lightText = Color(0xFF1A1A2E);
  static const Color lightTextSecondary = Color(0xFF636E72);
  static const Color lightDivider = Color(0xFFE8E8F0);
  static const Color lightShimmerBase = Color(0xFFE0E0E8);
  static const Color lightShimmerHighlight = Color(0xFFF5F5FA);

  // ─── Dark Theme Colors ─────────────────────────────────────
  static const Color darkBackground = Color(0xFF0A0A1A);
  static const Color darkSurface = Color(0xFF16162A);
  static const Color darkCard = Color(0xFF1E1E38);
  static const Color darkText = Color(0xFFF0F0F8);
  static const Color darkTextSecondary = Color(0xFFB2B2C8);
  static const Color darkDivider = Color(0xFF2A2A48);
  static const Color darkShimmerBase = Color(0xFF1E1E38);
  static const Color darkShimmerHighlight = Color(0xFF2A2A48);

  // ─── Party Colors ──────────────────────────────────────────
  static const Map<String, Color> partyColors = {
    'BJP': Color(0xFFFF9933),
    'INC': Color(0xFF19AAED),
    'AAP': Color(0xFF0066B3),
    'TMC': Color(0xFF008000),
    'DMK': Color(0xFFFF0000),
    'SP': Color(0xFFFF0000),
    'BSP': Color(0xFF0000FF),
    'NCP': Color(0xFF004080),
    'Shiv Sena': Color(0xFFFF6600),
    'JD(U)': Color(0xFF006400),
    'RJD': Color(0xFF006400),
    'TDP': Color(0xFFFFFF00),
    'YSR Congress': Color(0xFF1E90FF),
    'BRS': Color(0xFFFF69B4),
    'BJD': Color(0xFF008000),
    'CPI(M)': Color(0xFFCC0000),
    'CPI': Color(0xFFCC0000),
    'Independent': Color(0xFF808080),
  };

  // ─── Gradients ─────────────────────────────────────────────
  static const LinearGradient primaryGradient = LinearGradient(
    colors: [gradientStart, gradientEnd],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient cardGradient = LinearGradient(
    colors: [Color(0xFF6C5CE7), Color(0xFF8E7CF8)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient darkCardGradient = LinearGradient(
    colors: [Color(0xFF1E1E38), Color(0xFF2A2A48)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient verifiedGradient = LinearGradient(
    colors: [Color(0xFF00B894), Color(0xFF55EFC4)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient fakeGradient = LinearGradient(
    colors: [Color(0xFFFF6B6B), Color(0xFFFF8E8E)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  /// Get the trust score color based on a score (0-100)
  static Color getTrustScoreColor(double score) {
    if (score >= 70) return trustHigh;
    if (score >= 40) return trustMedium;
    return trustLow;
  }

  /// Get the party color by party name
  static Color getPartyColor(String party) {
    return partyColors[party] ?? neutral;
  }
}
