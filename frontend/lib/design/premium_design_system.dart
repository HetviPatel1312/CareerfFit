import 'package:flutter/material.dart';

/// Premium Design System - Professional & Sophisticated
/// Supports both Light and Dark modes with enterprise-grade aesthetics
class PremiumDesignSystem {
  // ========== LIGHT MODE COLORS ==========
  static const Color lightBackgroundPrimary = Color(0xFFFAFBFC);
  static const Color lightBackgroundSecondary = Color(0xFFF5F7FA);
  static const Color lightBackgroundTertiary = Color(0xFFEFF2F5);
  static const Color lightSurface = Color(0xFFFFFFFF);
  static const Color lightSurfaceElevated = Color(0xFFFFFFFF);
  
  static const Color lightTextPrimary = Color(0xFF0F172A);
  static const Color lightTextSecondary = Color(0xFF475569);
  static const Color lightTextTertiary = Color(0xFF64748B);
  static const Color lightTextMuted = Color(0xFF94A3B8);
  
  static const Color lightBorderPrimary = Color(0xFFE2E8F0);
  static const Color lightBorderSecondary = Color(0xFFCBD5E1);
  static const Color lightBorderAccent = Color(0xFF6366F1);
  
  // ========== DARK MODE COLORS ==========
  static const Color darkBackgroundPrimary = Color(0xFF0F172A);
  static const Color darkBackgroundSecondary = Color(0xFF1E293B);
  static const Color darkBackgroundTertiary = Color(0xFF334155);
  static const Color darkSurface = Color(0xFF1E293B);
  static const Color darkSurfaceElevated = Color(0xFF334155);
  
  static const Color darkTextPrimary = Color(0xFFF8FAFC);
  static const Color darkTextSecondary = Color(0xFFCBD5E1);
  static const Color darkTextTertiary = Color(0xFF94A3B8);
  static const Color darkTextMuted = Color(0xFF64748B);
  
  static const Color darkBorderPrimary = Color(0xFF334155);
  static const Color darkBorderSecondary = Color(0xFF475569);
  static const Color darkBorderAccent = Color(0xFF6366F1);
  
  // ========== ACCENT COLORS (Universal) ==========
  static const Color accentPrimary = Color(0xFF6366F1); // Indigo
  static const Color accentSecondary = Color(0xFF4F46E5); // Indigo Dark
  static const Color accentTertiary = Color(0xFF818CF8); // Indigo Light
  
  static const Color accentBlue = Color(0xFF3B82F6);
  static const Color accentBlueDark = Color(0xFF2563EB);
  
  static const Color accentEmerald = Color(0xFF10B981);
  static const Color accentEmeraldDark = Color(0xFF059669);
  
  static const Color accentAmber = Color(0xFFF59E0B);
  static const Color accentRed = Color(0xFFEF4444);
  
  // ========== PROFESSIONAL GRADIENTS ==========
  static LinearGradient gradientIndigo({AlignmentGeometry? begin, AlignmentGeometry? end}) {
    return LinearGradient(
      colors: [accentPrimary, accentSecondary],
      begin: begin ?? Alignment.topLeft,
      end: end ?? Alignment.bottomRight,
    );
  }
  
  static LinearGradient gradientBlue({AlignmentGeometry? begin, AlignmentGeometry? end}) {
    return LinearGradient(
      colors: [accentBlue, accentBlueDark],
      begin: begin ?? Alignment.topLeft,
      end: end ?? Alignment.bottomRight,
    );
  }
  
  static LinearGradient gradientEmerald({AlignmentGeometry? begin, AlignmentGeometry? end}) {
    return LinearGradient(
      colors: [accentEmerald, accentEmeraldDark],
      begin: begin ?? Alignment.topLeft,
      end: end ?? Alignment.bottomRight,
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
  static const double spacing4XL = 40.0;
  static const double spacing5XL = 48.0;
  static const double spacing6XL = 64.0;
  
  // ========== BORDER RADIUS ==========
  static const double radiusXS = 6.0;
  static const double radiusSM = 8.0;
  static const double radiusMD = 12.0;
  static const double radiusLG = 16.0;
  static const double radiusXL = 20.0;
  static const double radius2XL = 24.0;
  static const double radius3XL = 32.0;
  static const double radiusPill = 999.0;
  
  // ========== SHADOWS (Premium) ==========
  static List<BoxShadow> getShadowSoft(bool isDark) => [
    BoxShadow(
      color: isDark 
        ? Colors.black.withValues(alpha: 0.4)
        : Colors.black.withValues(alpha: 0.04),
      blurRadius: isDark ? 16 : 8,
      offset: const Offset(0, 4),
      spreadRadius: 0,
    ),
  ];
  
  static List<BoxShadow> getShadowMedium(bool isDark) => [
    BoxShadow(
      color: isDark 
        ? Colors.black.withValues(alpha: 0.5)
        : Colors.black.withValues(alpha: 0.06),
      blurRadius: isDark ? 24 : 12,
      offset: const Offset(0, 8),
      spreadRadius: -2,
    ),
  ];
  
  static List<BoxShadow> getShadowLarge(bool isDark) => [
    BoxShadow(
      color: isDark 
        ? Colors.black.withValues(alpha: 0.6)
        : Colors.black.withValues(alpha: 0.08),
      blurRadius: isDark ? 32 : 16,
      offset: const Offset(0, 12),
      spreadRadius: -4,
    ),
  ];
  
  static List<BoxShadow> getShadowGlow(Color color, bool isDark) => [
    BoxShadow(
      color: color.withValues(alpha: isDark ? 0.3 : 0.2),
      blurRadius: 20,
      offset: const Offset(0, 8),
      spreadRadius: 0,
    ),
    BoxShadow(
      color: color.withValues(alpha: isDark ? 0.15 : 0.1),
      blurRadius: 40,
      offset: const Offset(0, 16),
      spreadRadius: -4,
    ),
  ];
  
  // ========== CARD DECORATION ==========
  static BoxDecoration getCardDecoration(bool isDark, {Color? color, double? borderRadius, bool elevated = false}) {
    return BoxDecoration(
      color: color ?? (isDark ? darkSurface : lightSurface),
      borderRadius: BorderRadius.circular(borderRadius ?? radiusLG),
      border: Border.all(
        color: isDark 
          ? darkBorderPrimary.withValues(alpha: 0.5)
          : lightBorderPrimary,
        width: 1,
      ),
      boxShadow: elevated 
        ? getShadowMedium(isDark)
        : getShadowSoft(isDark),
    );
  }
  
  // ========== GLASSMORPHISM ==========
  static BoxDecoration getGlassDecoration(bool isDark, {double? borderRadius, double opacity = 0.8}) {
    return BoxDecoration(
      color: (isDark ? darkSurface : lightSurface).withValues(alpha: opacity),
      borderRadius: BorderRadius.circular(borderRadius ?? radiusLG),
      border: Border.all(
        color: (isDark ? darkBorderPrimary : lightBorderPrimary).withValues(alpha: 0.3),
        width: 1,
      ),
      boxShadow: getShadowSoft(isDark),
    );
  }
  
  // ========== TYPOGRAPHY ==========
  static TextStyle getHeading1(bool isDark) => TextStyle(
    fontSize: 32,
    fontWeight: FontWeight.w700,
    letterSpacing: -1.0,
    height: 1.2,
    color: isDark ? darkTextPrimary : lightTextPrimary,
  );
  
  static TextStyle getHeading2(bool isDark) => TextStyle(
    fontSize: 24,
    fontWeight: FontWeight.w700,
    letterSpacing: -0.5,
    height: 1.3,
    color: isDark ? darkTextPrimary : lightTextPrimary,
  );
  
  static TextStyle getHeading3(bool isDark) => TextStyle(
    fontSize: 20,
    fontWeight: FontWeight.w600,
    letterSpacing: -0.3,
    height: 1.4,
    color: isDark ? darkTextPrimary : lightTextPrimary,
  );
  
  static TextStyle getBodyLarge(bool isDark) => TextStyle(
    fontSize: 16,
    fontWeight: FontWeight.w400,
    letterSpacing: 0,
    height: 1.5,
    color: isDark ? darkTextSecondary : lightTextSecondary,
  );
  
  static TextStyle getBodyMedium(bool isDark) => TextStyle(
    fontSize: 14,
    fontWeight: FontWeight.w400,
    letterSpacing: 0,
    height: 1.5,
    color: isDark ? darkTextSecondary : lightTextSecondary,
  );
  
  static TextStyle getBodySmall(bool isDark) => TextStyle(
    fontSize: 12,
    fontWeight: FontWeight.w400,
    letterSpacing: 0.2,
    height: 1.5,
    color: isDark ? darkTextTertiary : lightTextTertiary,
  );
  
  static TextStyle getLabel(bool isDark) => TextStyle(
    fontSize: 11,
    fontWeight: FontWeight.w600,
    letterSpacing: 0.5,
    height: 1.4,
    color: isDark ? darkTextTertiary : lightTextTertiary,
  );
  
  // ========== BUTTON STYLES ==========
  static ButtonStyle getPrimaryButtonStyle(bool isDark) {
    return ElevatedButton.styleFrom(
      backgroundColor: accentPrimary,
      foregroundColor: Colors.white,
      elevation: 0,
      padding: const EdgeInsets.symmetric(horizontal: spacing2XL, vertical: spacingLG),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(radiusMD),
      ),
      shadowColor: accentPrimary.withValues(alpha: 0.3),
    );
  }
  
  static ButtonStyle getSecondaryButtonStyle(bool isDark) {
    return OutlinedButton.styleFrom(
      foregroundColor: isDark ? darkTextPrimary : lightTextPrimary,
      side: BorderSide(
        color: isDark ? darkBorderSecondary : lightBorderSecondary,
        width: 1.5,
      ),
      padding: const EdgeInsets.symmetric(horizontal: spacing2XL, vertical: spacingLG),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(radiusMD),
      ),
    );
  }
}

