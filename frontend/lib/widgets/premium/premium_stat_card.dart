import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../design/premium_design_system.dart';

/// Premium glassmorphic stat card with gradient icon and large number
class PremiumStatCard extends StatelessWidget {
  final String title;
  final String value;
  final IconData icon;
  final List<Color> gradientColors;
  final int animationDelay;

  const PremiumStatCard({
    super.key,
    required this.title,
    required this.value,
    required this.icon,
    this.gradientColors = const [
      PremiumDesignSystem.accentPrimary,
      PremiumDesignSystem.accentSecondary,
    ],
    this.animationDelay = 0,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final primaryColor = gradientColors[0];
    
    return Container(
      padding: const EdgeInsets.all(PremiumDesignSystem.spacingXL),
      decoration: PremiumDesignSystem.getCardDecoration(
        isDark,
        borderRadius: PremiumDesignSystem.radiusXL,
        elevated: true,
      ).copyWith(
        boxShadow: [
          ...PremiumDesignSystem.getShadowMedium(isDark),
          BoxShadow(
            color: primaryColor.withValues(alpha: isDark ? 0.15 : 0.08),
            blurRadius: 16,
            offset: const Offset(0, 4),
          ),
        ],
      ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Icon Container
              Container(
            width: 52,
            height: 52,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: gradientColors,
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
              borderRadius: BorderRadius.circular(PremiumDesignSystem.radiusMD),
              boxShadow: PremiumDesignSystem.getShadowGlow(primaryColor, isDark),
                ),
                child: Icon(
                  icon,
                  color: Colors.white,
              size: 26,
                ),
              ),
          const SizedBox(height: PremiumDesignSystem.spacingXL),
              // Value
              Text(
                value,
            style: PremiumDesignSystem.getHeading1(isDark).copyWith(
              fontSize: 32,
              fontWeight: FontWeight.w700,
              letterSpacing: -1.5,
              height: 1.1,
                ),
              ),
          const SizedBox(height: PremiumDesignSystem.spacingXS),
              // Label
              Text(
                title,
            style: PremiumDesignSystem.getLabel(isDark).copyWith(
              fontSize: 12,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
      ),
    ).animate()
        .fadeIn(delay: (animationDelay * 100).ms, duration: 500.ms)
        .slideY(begin: 0.15, end: 0, delay: (animationDelay * 100).ms, curve: Curves.easeOutCubic);
  }
}

