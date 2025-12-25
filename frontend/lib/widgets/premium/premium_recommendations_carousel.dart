import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../design/premium_design_system.dart';
import '../../models/career_recommendation.dart';

/// Premium horizontally scrollable recommendations carousel
class PremiumRecommendationsCarousel extends StatelessWidget {
  final List<CareerRecommendation> recommendations;
  final VoidCallback? onViewAll;

  const PremiumRecommendationsCarousel({
    super.key,
    required this.recommendations,
    this.onViewAll,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: PremiumDesignSystem.spacingLG),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Container(
                    width: 3,
                    height: 20,
                    decoration: BoxDecoration(
                      gradient: PremiumDesignSystem.gradientIndigo(),
                      borderRadius: BorderRadius.circular(PremiumDesignSystem.radiusPill),
                    ),
                  ),
                  const SizedBox(width: PremiumDesignSystem.spacingMD),
                  Text(
                    'Recommended for You',
                    style: PremiumDesignSystem.getHeading3(isDark),
                  ),
                ],
              ),
              if (onViewAll != null)
                GestureDetector(
                  onTap: onViewAll,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: PremiumDesignSystem.spacingMD,
                      vertical: PremiumDesignSystem.spacingXS,
                    ),
                    decoration: BoxDecoration(
                      gradient: PremiumDesignSystem.gradientIndigo(),
                      borderRadius: BorderRadius.circular(PremiumDesignSystem.radiusPill),
                    ),
                    child: Text(
                      'View All',
                      style: PremiumDesignSystem.getBodySmall(false).copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.w600,
                        fontSize: 11,
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: PremiumDesignSystem.spacingLG),
        if (recommendations.isEmpty)
          _buildEmptyState(context, isDark)
        else
          SizedBox(
            height: 300,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: PremiumDesignSystem.spacingLG),
              itemCount: recommendations.length,
              itemBuilder: (context, index) {
                return Padding(
                  padding: EdgeInsets.only(
                    right: index < recommendations.length - 1
                        ? PremiumDesignSystem.spacingLG
                        : 0,
                  ),
                  child: _RecommendationCard(
                    recommendation: recommendations[index],
                    index: index,
                    isDark: isDark,
                  ),
                );
              },
            ),
          ),
      ],
    ).animate().fadeIn(delay: 500.ms, duration: 600.ms);
  }

  Widget _buildEmptyState(BuildContext context, bool isDark) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: PremiumDesignSystem.spacingLG),
      padding: const EdgeInsets.all(PremiumDesignSystem.spacing3XL),
      decoration: PremiumDesignSystem.getCardDecoration(
        isDark,
        borderRadius: PremiumDesignSystem.radius2XL,
        elevated: true,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 80,
            height: 80,
            decoration: BoxDecoration(
              gradient: PremiumDesignSystem.gradientIndigo(),
              shape: BoxShape.circle,
              boxShadow: PremiumDesignSystem.getShadowGlow(
                PremiumDesignSystem.accentPrimary,
                isDark,
              ),
            ),
            child: const Icon(
              Icons.star_rounded,
              color: Colors.white,
              size: 40,
            ),
          ),
          const SizedBox(height: PremiumDesignSystem.spacingXL),
          Text(
            'Start Your Journey',
            style: PremiumDesignSystem.getHeading2(isDark),
          ),
          const SizedBox(height: PremiumDesignSystem.spacingSM),
          Text(
            'Take the questionnaire to get personalized career recommendations',
            style: PremiumDesignSystem.getBodyMedium(isDark),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: PremiumDesignSystem.spacingXL),
          ElevatedButton(
            onPressed: () => context.go('/questionnaire'),
            style: ElevatedButton.styleFrom(
              backgroundColor: PremiumDesignSystem.accentPrimary,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(
                horizontal: PremiumDesignSystem.spacing2XL,
                vertical: PremiumDesignSystem.spacingMD,
              ),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(PremiumDesignSystem.radiusMD),
              ),
            ),
            child: Text(
              'Get Started',
              style: PremiumDesignSystem.getBodyMedium(false).copyWith(
                color: Colors.white,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _RecommendationCard extends StatelessWidget {
  final CareerRecommendation recommendation;
  final int index;
  final bool isDark;

  const _RecommendationCard({
    required this.recommendation,
    required this.index,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 300,
        decoration: PremiumDesignSystem.getCardDecoration(
        isDark,
        borderRadius: PremiumDesignSystem.radius2XL,
        elevated: true,
      ).copyWith(
        color: isDark
          ? PremiumDesignSystem.darkSurface
          : PremiumDesignSystem.lightSurface,
        border: Border.all(
          color: PremiumDesignSystem.accentPrimary.withValues(alpha: isDark ? 0.3 : 0.2),
          width: 1,
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(PremiumDesignSystem.spacingXL),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    gradient: PremiumDesignSystem.gradientIndigo(),
                    borderRadius: BorderRadius.circular(PremiumDesignSystem.radiusMD),
                  ),
                  child: const Icon(
                    Icons.star_rounded,
                    color: Colors.white,
                    size: 20,
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: PremiumDesignSystem.spacingMD,
                    vertical: PremiumDesignSystem.spacingXS,
                  ),
                  decoration: BoxDecoration(
                    color: PremiumDesignSystem.accentEmerald.withValues(alpha: isDark ? 0.2 : 0.15),
                    borderRadius: BorderRadius.circular(PremiumDesignSystem.radiusPill),
                    border: Border.all(
                      color: PremiumDesignSystem.accentEmerald.withValues(alpha: 0.4),
                    ),
                  ),
                  child: Text(
                    '${recommendation.matchScore}% Match',
                    style: PremiumDesignSystem.getBodySmall(false).copyWith(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: PremiumDesignSystem.accentEmerald,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: PremiumDesignSystem.spacingXL),
            Text(
              recommendation.title,
              style: PremiumDesignSystem.getHeading3(isDark).copyWith(
                fontSize: 18,
                fontWeight: FontWeight.w700,
              ),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: PremiumDesignSystem.spacingSM),
            Text(
              recommendation.description,
              style: PremiumDesignSystem.getBodyMedium(isDark).copyWith(
                fontSize: 13,
                height: 1.4,
              ),
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: PremiumDesignSystem.spacingLG),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () => context.go('/recommendations'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: PremiumDesignSystem.accentPrimary,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(
                    vertical: PremiumDesignSystem.spacingMD,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(PremiumDesignSystem.radiusMD),
                  ),
                  elevation: 0,
                ),
                child: Text(
                  'Explore',
                  style: PremiumDesignSystem.getBodyMedium(false).copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    ).animate()
        .fadeIn(delay: (index * 100).ms, duration: 600.ms)
        .slideX(begin: 0.3, end: 0, delay: (index * 100).ms);
  }
}

