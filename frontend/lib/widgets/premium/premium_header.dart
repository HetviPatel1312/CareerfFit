import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:career_pathway/utils/app_fonts.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../../design/premium_design_system.dart';

/// Premium floating glass header with logo, greeting, and action icons
class PremiumHeader extends StatelessWidget {
  final VoidCallback? onNotificationTap;
  final VoidCallback? onProfileTap;
  final VoidCallback? onSettingsTap;

  const PremiumHeader({
    super.key,
    this.onNotificationTap,
    this.onProfileTap,
    this.onSettingsTap,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    
    return Consumer<AuthProvider>(
      builder: (context, authProvider, _) {
        final user = authProvider.user;
        final username = user?.fullName ?? 'User';
        final firstName = user?.firstName ?? 'User';
        
        return Container(
          margin: const EdgeInsets.all(PremiumDesignSystem.spacingLG),
          padding: const EdgeInsets.symmetric(
            horizontal: PremiumDesignSystem.spacingXL,
            vertical: PremiumDesignSystem.spacingLG,
          ),
          decoration: PremiumDesignSystem.getGlassDecoration(
            isDark,
            borderRadius: PremiumDesignSystem.radiusXL,
            opacity: 0.85,
          ).copyWith(
            border: Border.all(
              color: PremiumDesignSystem.accentPrimary.withValues(alpha: isDark ? 0.3 : 0.2),
              width: 1,
            ),
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(PremiumDesignSystem.radiusXL),
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
              child: Row(
                children: [
                  // Left: Logo + Greeting
                  _buildLogoSection(context, isDark),
                  const SizedBox(width: PremiumDesignSystem.spacingMD),
                  Expanded(
                    child: _buildGreetingSection(username, firstName, isDark),
                  ),
                  const SizedBox(width: PremiumDesignSystem.spacingSM),
                  // Right: Action Icons
                  _buildActionIcons(context, isDark),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildLogoSection(BuildContext context, bool isDark) {
    return Container(
      width: 48,
      height: 48,
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        gradient: PremiumDesignSystem.gradientIndigo(),
        borderRadius: BorderRadius.circular(PremiumDesignSystem.radiusMD),
        boxShadow: PremiumDesignSystem.getShadowGlow(
          PremiumDesignSystem.accentPrimary,
          isDark,
        ),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(PremiumDesignSystem.radiusSM),
        child: Image.asset(
          'assets/images/logo.png',
          fit: BoxFit.cover,
          errorBuilder: (_, __, ___) => const Icon(
            Icons.trending_up_rounded,
            color: Colors.white,
            size: 24,
          ),
        ),
      ),
    );
  }

  Widget _buildGreetingSection(String username, String firstName, bool isDark) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text(
          'Welcome back,',
          style: PremiumDesignSystem.getBodySmall(isDark).copyWith(
            fontWeight: FontWeight.w500,
            color: isDark 
              ? PremiumDesignSystem.darkTextTertiary 
              : PremiumDesignSystem.lightTextTertiary,
          ),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        const SizedBox(height: 2),
        Text(
          firstName,
          style: PremiumDesignSystem.getHeading3(isDark).copyWith(
            fontWeight: FontWeight.w700,
            fontSize: 18, // Slightly smaller to prevent overflow
          ),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
      ],
    );
  }

  Widget _buildActionIcons(BuildContext context, bool isDark) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        _buildIconButton(
          icon: Icons.notifications_outlined,
          onTap: onNotificationTap ?? () {},
          hasBadge: true,
          isDark: isDark,
        ),
        const SizedBox(width: PremiumDesignSystem.spacingSM),
        _buildIconButton(
          icon: Icons.settings_outlined,
          onTap: onSettingsTap ?? () {},
          isDark: isDark,
        ),
        const SizedBox(width: PremiumDesignSystem.spacingSM),
        _buildProfileAvatar(context, isDark),
      ],
    );
  }

  Widget _buildIconButton({
    required IconData icon,
    required VoidCallback onTap,
    required bool isDark,
    bool hasBadge = false,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 44,
        height: 44,
        decoration: BoxDecoration(
          color: (isDark 
            ? PremiumDesignSystem.darkSurfaceElevated 
            : PremiumDesignSystem.lightSurface).withValues(alpha: 0.6),
          borderRadius: BorderRadius.circular(PremiumDesignSystem.radiusMD),
          border: Border.all(
            color: (isDark 
              ? PremiumDesignSystem.darkBorderPrimary 
              : PremiumDesignSystem.lightBorderPrimary).withValues(alpha: 0.3),
            width: 1,
          ),
        ),
        child: Stack(
          children: [
            Center(
              child: Icon(
                icon,
                color: isDark 
                  ? PremiumDesignSystem.darkTextPrimary 
                  : PremiumDesignSystem.lightTextPrimary,
                size: 20,
              ),
            ),
            if (hasBadge)
              Positioned(
                right: 8,
                top: 8,
                child: Container(
                  width: 8,
                  height: 8,
                  decoration: BoxDecoration(
                    color: PremiumDesignSystem.accentRed,
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: PremiumDesignSystem.accentRed.withValues(alpha: 0.6),
                        blurRadius: 4,
                        spreadRadius: 1,
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildProfileAvatar(BuildContext context, bool isDark) {
    return Consumer<AuthProvider>(
      builder: (context, authProvider, _) {
        final user = authProvider.user;
        String initials = 'U';
        if (user != null) {
          final firstName = user.firstName;
          if (firstName.isNotEmpty) {
            initials = firstName.substring(0, 1).toUpperCase();
          }
        }
        
        return GestureDetector(
          onTap: onProfileTap ?? () {},
          child: Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              gradient: PremiumDesignSystem.gradientIndigo(),
              shape: BoxShape.circle,
              border: Border.all(
                color: PremiumDesignSystem.accentPrimary.withValues(alpha: 0.4),
                width: 2,
              ),
              boxShadow: PremiumDesignSystem.getShadowGlow(
                PremiumDesignSystem.accentPrimary,
                isDark,
              ),
            ),
            child: user?.profileImage != null
                ? ClipOval(
                    child: Image.network(
                      user!.profileImage!,
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) => _buildInitialsAvatar(initials),
                    ),
                  )
                : _buildInitialsAvatar(initials),
          ),
        );
      },
    );
  }

  Widget _buildInitialsAvatar(String initials) {
    return Center(
      child: Text(
        initials,
        style: AppFonts.outfit(
          fontSize: 16,
          fontWeight: FontWeight.bold,
          color: Colors.white,
        ),
      ),
    );
  }
}

