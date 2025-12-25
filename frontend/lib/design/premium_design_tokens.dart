import 'package:flutter/material.dart';

/// Premium Design System Tokens for CareerFit
/// Neo-brutalist + Glassmorphism + Luxury Fintech Style
class PremiumDesignTokens {
  // ========== COLORS ==========
  
  // Background Colors
  static const Color backgroundPrimary = Color(0xFF0D0F1A);
  static const Color backgroundSecondary = Color(0xFF0E1020);
  static const Color backgroundTertiary = Color(0xFF141628);
  
  // Glass Colors
  static const Color glassPrimary = Color(0xFF1A1D2E);
  static const Color glassSecondary = Color(0xFF1E2132);
  static const Color glassTertiary = Color(0xFF252838);
  
  // Accent Gradients
  static const List<Color> gradientPurple = [
    Color(0xFF8B5CF6), // Purple
    Color(0xFF6366F1), // Indigo
    Color(0xFF7C3AED), // Violet
  ];
  
  static const List<Color> gradientBlue = [
    Color(0xFF3B82F6), // Blue
    Color(0xFF2563EB), // Blue Dark
    Color(0xFF1D4ED8), // Blue Deeper
  ];
  
  static const List<Color> gradientViolet = [
    Color(0xFFA855F7), // Violet
    Color(0xFF9333EA), // Violet Dark
    Color(0xFF7C3AED), // Purple
  ];
  
  static const List<Color> gradientPink = [
    Color(0xFFEC4899), // Pink
    Color(0xFFDB2777), // Pink Dark
    Color(0xFFBE185D), // Pink Deeper
  ];
  
  // Primary Accent
  static const Color accentPrimary = Color(0xFF8B5CF6);
  static const Color accentSecondary = Color(0xFF6366F1);
  static const Color accentTertiary = Color(0xFF7C3AED);
  
  // Text Colors
  static const Color textPrimary = Color(0xFFFFFFFF);
  static const Color textSecondary = Color(0xFFB4B8C5);
  static const Color textTertiary = Color(0xFF8B8F9A);
  static const Color textMuted = Color(0xFF6B7280);
  
  // Status Colors
  static const Color success = Color(0xFF10B981);
  static const Color warning = Color(0xFFF59E0B);
  static const Color error = Color(0xFFEF4444);
  static const Color info = Color(0xFF3B82F6);
  
  // Border Colors
  static const Color borderPrimary = Color(0xFF2D3142);
  static const Color borderSecondary = Color(0xFF3A3F52);
  static const Color borderAccent = Color(0xFF8B5CF6);
  
  // ========== SPACING ==========
  static const double spacingXS = 4.0;
  static const double spacingSM = 8.0;
  static const double spacingMD = 12.0;
  static const double spacingLG = 16.0;
  static const double spacingXL = 20.0;
  static const double spacing2XL = 24.0;
  static const double spacing3XL = 32.0;
  static const double spacing4XL = 40.0;
  static const double spacing5XL = 48.0;
  
  // ========== BORDER RADIUS ==========
  static const double radiusSM = 12.0;
  static const double radiusMD = 16.0;
  static const double radiusLG = 20.0;
  static const double radiusXL = 24.0;
  static const double radius2XL = 28.0;
  static const double radiusPill = 999.0;
  
  // ========== SHADOWS ==========
  static List<BoxShadow> shadowSoft = [
    BoxShadow(
      color: Colors.black.withValues(alpha: 0.2),
      blurRadius: 20,
      offset: const Offset(0, 8),
      spreadRadius: 0,
    ),
  ];
  
  static List<BoxShadow> shadowMedium = [
    BoxShadow(
      color: Colors.black.withValues(alpha: 0.3),
      blurRadius: 30,
      offset: const Offset(0, 12),
      spreadRadius: -4,
    ),
  ];
  
  static List<BoxShadow> shadowHard = [
    BoxShadow(
      color: Colors.black.withValues(alpha: 0.4),
      blurRadius: 40,
      offset: const Offset(0, 16),
      spreadRadius: -8,
    ),
  ];
  
  static List<BoxShadow> shadowGlow(Color color) => [
    BoxShadow(
      color: color.withValues(alpha: 0.3),
      blurRadius: 24,
      offset: const Offset(0, 8),
      spreadRadius: 0,
    ),
    BoxShadow(
      color: color.withValues(alpha: 0.1),
      blurRadius: 40,
      offset: const Offset(0, 16),
      spreadRadius: -4,
    ),
  ];
  
  // ========== GLASSMORPHISM ==========
  static BoxDecoration glassDecoration({
    Color? color,
    double? borderRadius,
    Color? borderColor,
    double borderWidth = 1.0,
    List<BoxShadow>? shadows,
  }) {
    return BoxDecoration(
      color: (color ?? glassPrimary).withValues(alpha: 0.6),
      borderRadius: BorderRadius.circular(borderRadius ?? radiusLG),
      border: Border.all(
        color: (borderColor ?? borderPrimary).withValues(alpha: 0.3),
        width: borderWidth,
      ),
      boxShadow: shadows ?? shadowSoft,
    );
  }
  
  // ========== GRADIENTS ==========
  static LinearGradient gradientPrimary({AlignmentGeometry? begin, AlignmentGeometry? end}) {
    return LinearGradient(
      colors: gradientPurple,
      begin: begin ?? Alignment.topLeft,
      end: end ?? Alignment.bottomRight,
    );
  }
  
  static LinearGradient gradientSecondary({AlignmentGeometry? begin, AlignmentGeometry? end}) {
    return LinearGradient(
      colors: gradientBlue,
      begin: begin ?? Alignment.topLeft,
      end: end ?? Alignment.bottomRight,
    );
  }
  
  static LinearGradient gradientAccent({AlignmentGeometry? begin, AlignmentGeometry? end}) {
    return LinearGradient(
      colors: gradientViolet,
      begin: begin ?? Alignment.topLeft,
      end: end ?? Alignment.bottomRight,
    );
  }
  
  // ========== TYPOGRAPHY ==========
  static TextStyle heading1 = const TextStyle(
    fontSize: 32,
    fontWeight: FontWeight.bold,
    letterSpacing: -0.5,
    height: 1.2,
  );
  
  static TextStyle heading2 = const TextStyle(
    fontSize: 24,
    fontWeight: FontWeight.bold,
    letterSpacing: -0.3,
    height: 1.3,
  );
  
  static TextStyle heading3 = const TextStyle(
    fontSize: 20,
    fontWeight: FontWeight.w600,
    letterSpacing: -0.2,
    height: 1.4,
  );
  
  static TextStyle bodyLarge = const TextStyle(
    fontSize: 16,
    fontWeight: FontWeight.w500,
    letterSpacing: 0,
    height: 1.5,
  );
  
  static TextStyle bodyMedium = const TextStyle(
    fontSize: 14,
    fontWeight: FontWeight.w400,
    letterSpacing: 0,
    height: 1.5,
  );
  
  static TextStyle bodySmall = const TextStyle(
    fontSize: 12,
    fontWeight: FontWeight.w400,
    letterSpacing: 0.2,
    height: 1.5,
  );
  
  static TextStyle label = const TextStyle(
    fontSize: 11,
    fontWeight: FontWeight.w600,
    letterSpacing: 0.5,
    height: 1.4,
  );
}

