import 'package:flutter/material.dart';

/// Premium Futuristic Admin Design System
/// High-end, polished interface with glassmorphism and neon accents
class AdminDesignSystem {
  // ========== PREMIUM COLOR PALETTE ==========
  
  // Light Mode - Clean & Professional
  static const Color lightBackground = Color(0xFFFAFBFC);
  static const Color lightSurface = Color(0xFFFFFFFF);
  static const Color lightSurfaceElevated = Color(0xFFFFFFFF);
  static const Color lightBorder = Color(0xFFE2E8F0);
  static const Color lightBorderSecondary = Color(0xFFCBD5E1);
  
  static const Color lightTextPrimary = Color(0xFF0F172A);
  static const Color lightTextSecondary = Color(0xFF475569);
  static const Color lightTextTertiary = Color(0xFF64748B);
  static const Color lightTextMuted = Color(0xFF94A3B8);
  
  // Dark Mode - Futuristic Dark Theme
  static const Color darkBackground = Color(0xFF0A0E27);
  static const Color darkSurface = Color(0xFF1A1F3A);
  static const Color darkSurfaceElevated = Color(0xFF252B47);
  static const Color darkBorder = Color(0xFF2D3555);
  static const Color darkBorderSecondary = Color(0xFF3A4266);
  
  static const Color darkTextPrimary = Color(0xFFF8FAFC);
  static const Color darkTextSecondary = Color(0xFFCBD5E1);
  static const Color darkTextTertiary = Color(0xFF94A3B8);
  static const Color darkTextMuted = Color(0xFF64748B);
  
  // Neon Accent Colors - Futuristic
  static const Color neonBlue = Color(0xFF00D4FF);
  static const Color neonBlueDark = Color(0xFF0099CC);
  static const Color neonPurple = Color(0xFF8B5CF6);
  static const Color neonPurpleDark = Color(0xFF6D28D9);
  static const Color neonGreen = Color(0xFF10B981);
  static const Color neonGreenDark = Color(0xFF059669);
  static const Color neonPink = Color(0xFFEC4899);
  
  // Admin Accent Colors
  static const Color adminPrimary = Color(0xFF2563EB);
  static const Color adminPrimaryDark = Color(0xFF1D4ED8);
  static const Color adminPrimaryLight = Color(0xFF3B82F6);
  
  // Status Colors
  static const Color success = Color(0xFF10B981);
  static const Color successDark = Color(0xFF059669);
  static const Color warning = Color(0xFFF59E0B);
  static const Color error = Color(0xFFEF4444);
  static const Color info = Color(0xFF3B82F6);
  
  // ========== PREMIUM GRADIENTS ==========
  static LinearGradient adminGradient({AlignmentGeometry? begin, AlignmentGeometry? end}) {
    return LinearGradient(
      colors: [adminPrimary, adminPrimaryDark, neonPurple],
      begin: begin ?? Alignment.topLeft,
      end: end ?? Alignment.bottomRight,
      stops: const [0.0, 0.5, 1.0],
    );
  }
  
  static LinearGradient neonBlueGradient({AlignmentGeometry? begin, AlignmentGeometry? end}) {
    return LinearGradient(
      colors: [neonBlue, neonBlueDark],
      begin: begin ?? Alignment.topLeft,
      end: end ?? Alignment.bottomRight,
    );
  }
  
  static LinearGradient neonPurpleGradient({AlignmentGeometry? begin, AlignmentGeometry? end}) {
    return LinearGradient(
      colors: [neonPurple, neonPurpleDark],
      begin: begin ?? Alignment.topLeft,
      end: end ?? Alignment.bottomRight,
    );
  }
  
  static LinearGradient neonGreenGradient({AlignmentGeometry? begin, AlignmentGeometry? end}) {
    return LinearGradient(
      colors: [neonGreen, neonGreenDark],
      begin: begin ?? Alignment.topLeft,
      end: end ?? Alignment.bottomRight,
    );
  }
  
  static LinearGradient glassGradient(bool isDark) {
    return LinearGradient(
      colors: isDark
        ? [
            darkSurface.withValues(alpha: 0.8),
            darkSurfaceElevated.withValues(alpha: 0.6),
          ]
        : [
            lightSurface.withValues(alpha: 0.9),
            lightSurface.withValues(alpha: 0.7),
          ],
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
    );
  }
  
  // ========== SPACING SYSTEM ==========
  static const double spacingXS = 4.0;
  static const double spacingSM = 8.0;
  static const double spacingMD = 12.0;
  static const double spacingLG = 16.0;
  static const double spacingXL = 20.0;
  static const double spacing2XL = 24.0;
  static const double spacing3XL = 32.0;
  
  // ========== BORDER RADIUS ==========
  static const double radiusSM = 8.0;
  static const double radiusMD = 12.0;
  static const double radiusLG = 16.0;
  static const double radiusXL = 18.0;
  static const double radius2XL = 22.0;
  static const double radiusPill = 999.0;
  
  // ========== PREMIUM SHADOWS ==========
  static List<BoxShadow> getShadow(bool isDark) => [
    BoxShadow(
      color: isDark 
        ? Colors.black.withValues(alpha: 0.3)
        : Colors.black.withValues(alpha: 0.05),
      blurRadius: isDark ? 12 : 8,
      offset: const Offset(0, 2),
      spreadRadius: 0,
    ),
  ];
  
  static List<BoxShadow> getShadowElevated(bool isDark) => [
    BoxShadow(
      color: isDark 
        ? Colors.black.withValues(alpha: 0.4)
        : Colors.black.withValues(alpha: 0.08),
      blurRadius: isDark ? 16 : 12,
      offset: const Offset(0, 4),
      spreadRadius: -2,
    ),
  ];
  
  // Neon glow shadow for dark mode
  static List<BoxShadow> getNeonGlow(Color color, bool isDark) {
    if (!isDark) return getShadowElevated(isDark);
    return [
      BoxShadow(
        color: color.withValues(alpha: 0.1),
        blurRadius: 10,
        spreadRadius: -2,
        offset: const Offset(0, 0),
      ),
      BoxShadow(
        color: color.withValues(alpha: 0.02),
        blurRadius: 15,
        spreadRadius: -4,
        offset: const Offset(0, 0),
      ),
      ...getShadowElevated(isDark),
    ];
  }
  
  // Inner glow for dark mode
  static List<BoxShadow> getInnerGlow(Color color, bool isDark) {
    if (!isDark) return [];
    return [
      BoxShadow(
        color: color.withValues(alpha: 0.1),
        blurRadius: 15,
        spreadRadius: -5,
        offset: const Offset(0, 0),
      ),
    ];
  }
  
  // ========== GLASSMORPHISM CARD DECORATION ==========
  static BoxDecoration getGlassCardDecoration(bool isDark, {double? borderRadius, bool elevated = false, Color? glowColor}) {
    return BoxDecoration(
      gradient: glassGradient(isDark),
      borderRadius: BorderRadius.circular(borderRadius ?? radiusXL),
      border: Border.all(
        color: glowColor != null && isDark
          ? glowColor.withValues(alpha: 0.3)
          : (isDark ? darkBorder : lightBorder),
        width: glowColor != null && isDark ? 1.5 : 1,
      ),
      boxShadow: glowColor != null && isDark
        ? getNeonGlow(glowColor, isDark)
        : (elevated ? getShadowElevated(isDark) : getShadow(isDark)),
    );
  }
  
  // Standard card decoration
  static BoxDecoration getCardDecoration(bool isDark, {double? borderRadius, bool elevated = false}) {
    return BoxDecoration(
      color: isDark ? darkSurface : lightSurface,
      borderRadius: BorderRadius.circular(borderRadius ?? radiusLG),
      border: Border.all(
        color: isDark ? darkBorder : lightBorder,
        width: 1,
      ),
      boxShadow: elevated ? getShadowElevated(isDark) : getShadow(isDark),
    );
  }
  
  // ========== TYPOGRAPHY ==========
  static TextStyle getHeading1(bool isDark) => TextStyle(
    fontSize: 28,
    fontWeight: FontWeight.w700,
    letterSpacing: -0.5,
    color: isDark ? darkTextPrimary : lightTextPrimary,
  );
  
  static TextStyle getHeading2(bool isDark) => TextStyle(
    fontSize: 22,
    fontWeight: FontWeight.w600,
    letterSpacing: -0.3,
    color: isDark ? darkTextPrimary : lightTextPrimary,
  );
  
  static TextStyle getHeading3(bool isDark) => TextStyle(
    fontSize: 18,
    fontWeight: FontWeight.w600,
    letterSpacing: -0.2,
    color: isDark ? darkTextPrimary : lightTextPrimary,
  );
  
  static TextStyle getBodyLarge(bool isDark) => TextStyle(
    fontSize: 16,
    fontWeight: FontWeight.w400,
    color: isDark ? darkTextSecondary : lightTextSecondary,
  );
  
  static TextStyle getBodyMedium(bool isDark) => TextStyle(
    fontSize: 14,
    fontWeight: FontWeight.w400,
    color: isDark ? darkTextSecondary : lightTextSecondary,
  );
  
  static TextStyle getBodySmall(bool isDark) => TextStyle(
    fontSize: 12,
    fontWeight: FontWeight.w400,
    color: isDark ? darkTextTertiary : lightTextTertiary,
  );
  
  static TextStyle getLabel(bool isDark) => TextStyle(
    fontSize: 11,
    fontWeight: FontWeight.w600,
    letterSpacing: 0.5,
    color: isDark ? darkTextTertiary : lightTextTertiary,
  );
}
