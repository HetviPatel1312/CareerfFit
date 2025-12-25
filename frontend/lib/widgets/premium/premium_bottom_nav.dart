import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../design/premium_design_tokens.dart';

/// Premium floating curved bottom navigation bar
class PremiumBottomNav extends StatelessWidget {
  final String currentPath;

  const PremiumBottomNav({
    super.key,
    required this.currentPath,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.all(PremiumDesignTokens.spacingLG),
      height: 72,
      decoration: BoxDecoration(
        color: PremiumDesignTokens.glassPrimary.withValues(alpha: 0.7),
        borderRadius: BorderRadius.circular(PremiumDesignTokens.radius2XL),
        border: Border.all(
          color: PremiumDesignTokens.borderAccent.withValues(alpha: 0.2),
          width: 1.5,
        ),
        boxShadow: [
          ...PremiumDesignTokens.shadowMedium,
          BoxShadow(
            color: PremiumDesignTokens.accentPrimary.withValues(alpha: 0.1),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(PremiumDesignTokens.radius2XL),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _NavItem(
                icon: Icons.home_rounded,
                label: 'Home',
                isActive: currentPath == '/dashboard',
                onTap: () => context.go('/dashboard'),
              ),
              _NavItem(
                icon: Icons.explore_rounded,
                label: 'Explore',
                isActive: currentPath == '/recommendations',
                onTap: () => context.go('/recommendations'),
              ),
              _NavItem(
                icon: Icons.bookmark_rounded,
                label: 'Saved',
                isActive: currentPath == '/saved-careers',
                onTap: () => context.go('/saved-careers'),
              ),
              _NavItem(
                icon: Icons.person_rounded,
                label: 'Profile',
                isActive: currentPath == '/profile',
                onTap: () => context.go('/profile'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool isActive;
  final VoidCallback onTap;

  const _NavItem({
    required this.icon,
    required this.label,
    required this.isActive,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        curve: Curves.easeOutCubic,
        padding: const EdgeInsets.symmetric(
          horizontal: PremiumDesignTokens.spacingMD,
          vertical: PremiumDesignTokens.spacingSM,
        ),
        decoration: BoxDecoration(
          gradient: isActive ? PremiumDesignTokens.gradientPrimary() : null,
          borderRadius: BorderRadius.circular(PremiumDesignTokens.radiusLG),
          boxShadow: isActive
              ? [
                  BoxShadow(
                    color: PremiumDesignTokens.accentPrimary.withValues(alpha: 0.3),
                    blurRadius: 12,
                    offset: const Offset(0, 4),
                  ),
                ]
              : null,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              color: isActive ? Colors.white : PremiumDesignTokens.textSecondary,
              size: 24,
            ),
            const SizedBox(height: 4),
            Text(
              label,
              style: TextStyle(
                fontSize: 11,
                fontWeight: isActive ? FontWeight.w600 : FontWeight.w500,
                color: isActive ? Colors.white : PremiumDesignTokens.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

