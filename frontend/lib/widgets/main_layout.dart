import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import '../design/premium_design_system.dart';

class MainLayout extends StatelessWidget {
  final Widget child;
  final String currentPath;

  const MainLayout({
    super.key,
    required this.child,
    required this.currentPath,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bgColor = isDark 
      ? PremiumDesignSystem.darkBackgroundPrimary 
      : PremiumDesignSystem.lightBackgroundPrimary;
    
    return Scaffold(
      backgroundColor: bgColor,
      body: SafeArea(
        child: Column(
          children: [
            // Global Header
            _buildGlobalHeader(context),
            // Main Content
            Expanded(child: child),
          ],
        ),
      ),
      bottomNavigationBar: _buildBottomNav(context),
    );
  }

  Widget _buildGlobalHeader(BuildContext context) {
    return Consumer<AuthProvider>(
      builder: (context, authProvider, _) {
        final user = authProvider.user;
        final username = user?.fullName ?? 'User';
        
        return Container(
          padding: const EdgeInsets.symmetric(
            horizontal: PremiumDesignSystem.spacingLG,
            vertical: PremiumDesignSystem.spacingXL,
          ),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                PremiumDesignSystem.accentPrimary, // Indigo
                PremiumDesignSystem.accentSecondary, // Indigo Dark
                const Color(0xFF8B5CF6), // Purple
              ],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: const BorderRadius.only(
              bottomLeft: Radius.circular(PremiumDesignSystem.radius2XL),
              bottomRight: Radius.circular(PremiumDesignSystem.radius2XL),
            ),
            boxShadow: PremiumDesignSystem.getShadowLarge(
              Theme.of(context).brightness == Brightness.dark,
            ),
          ),
          child: Row(
            children: [
              // Left: Logo + Greeting
              Container(
                width: 40,
                height: 40,
                padding: const EdgeInsets.all(2),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(10),
                   child: Image.asset('assets/images/logo.png', fit: BoxFit.cover, errorBuilder: (_,__,___) => const Icon(Icons.flash_on, color: Color(0xFF6366F1), size: 24)),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'Welcome back,',
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.white.withValues(alpha: 0.8),
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    Text(
                      username,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              
              // Right: Avatar + Logout
              GestureDetector(
                onTap: () => context.go('/profile'),
                child: Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.white.withValues(alpha: 0.15),
                    border: Border.all(
                      color: Colors.white.withValues(alpha: 0.3),
                      width: 1.5,
                    ),
                  ),
                  child: const Icon(
                    Icons.person_rounded,
                    size: 22,
                    color: Colors.white,
                  ),
                ),
              ),
              const SizedBox(width: PremiumDesignSystem.spacingMD),
              IconButton(
                onPressed: () {
                  showDialog(
                    context: context,
                    builder: (context) {
                      final isDark = Theme.of(context).brightness == Brightness.dark;
                      return AlertDialog(
                        backgroundColor: isDark 
                          ? PremiumDesignSystem.darkSurface 
                          : PremiumDesignSystem.lightSurface,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(PremiumDesignSystem.radiusLG),
                        ),
                        title: Text(
                          'Logout',
                          style: PremiumDesignSystem.getHeading3(isDark),
                        ),
                        content: Text(
                          'Are you sure you want to log out?',
                          style: PremiumDesignSystem.getBodyMedium(isDark),
                        ),
                        actions: [
                          TextButton(
                            onPressed: () => Navigator.of(context).pop(),
                            child: Text(
                              'Cancel',
                              style: PremiumDesignSystem.getBodyMedium(isDark).copyWith(
                                color: PremiumDesignSystem.lightTextTertiary,
                              ),
                            ),
                          ),
                          TextButton(
                            onPressed: () {
                              Navigator.of(context).pop();
                              authProvider.logout();
                              context.go('/splash');
                            },
                            child: const Text(
                              'Logout',
                              style: TextStyle(
                                color: PremiumDesignSystem.accentRed,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      );
                    },
                  );
                },
                icon: const Icon(Icons.logout_rounded, size: 22, color: Colors.white),
                style: IconButton.styleFrom(
                  backgroundColor: Colors.white.withValues(alpha: 0.15),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(PremiumDesignSystem.radiusMD),
                  ),
                  padding: const EdgeInsets.all(PremiumDesignSystem.spacingMD),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildBottomNav(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    
    int currentIndex = 0;
    if (currentPath.startsWith('/careers')) {
      currentIndex = 1;
    } else if (currentPath.startsWith('/saved-careers')) {
      currentIndex = 2;
    } else if (currentPath.startsWith('/profile')) {
      currentIndex = 3;
    }

    return Container(
      decoration: BoxDecoration(
        color: isDark 
          ? PremiumDesignSystem.darkSurface 
          : PremiumDesignSystem.lightSurface,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: isDark ? 0.3 : 0.1),
            blurRadius: 10,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: Container(
          constraints: const BoxConstraints(minHeight: 60, maxHeight: 70),
          padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 6),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              _buildNavItem(
                context,
                icon: Icons.home_outlined,
                selectedIcon: Icons.home,
                label: 'Home',
                isSelected: currentIndex == 0,
                onTap: () => context.go('/dashboard'),
                isDark: isDark,
              ),
              _buildNavItem(
                context,
                icon: Icons.work_outline,
                selectedIcon: Icons.work,
                label: 'Careers',
                isSelected: currentIndex == 1,
                onTap: () => context.go('/careers'),
                isDark: isDark,
              ),
              _buildNavItem(
                context,
                icon: Icons.bookmark_border,
                selectedIcon: Icons.bookmark,
                label: 'Saved',
                isSelected: currentIndex == 2,
                onTap: () => context.go('/saved-careers'),
                isDark: isDark,
              ),
              _buildNavItem(
                context,
                icon: Icons.person_outline,
                selectedIcon: Icons.person,
                label: 'Profile',
                isSelected: currentIndex == 3,
                onTap: () => context.go('/profile'),
                isDark: isDark,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildNavItem(
    BuildContext context, {
    required IconData icon,
    required IconData selectedIcon,
    required String label,
    required bool isSelected,
    required VoidCallback onTap,
    required bool isDark,
  }) {
    return Expanded(
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(PremiumDesignSystem.radiusMD),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  isSelected ? selectedIcon : icon,
                  color: isSelected
                    ? PremiumDesignSystem.accentPrimary
                    : (isDark 
                        ? PremiumDesignSystem.darkTextTertiary 
                        : PremiumDesignSystem.lightTextTertiary),
                  size: 22,
                ),
                const SizedBox(height: 2),
                Flexible(
                  child: Text(
                    label,
                    style: PremiumDesignSystem.getBodySmall(isDark).copyWith(
                      fontSize: 10,
                      fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
                      color: isSelected
                        ? PremiumDesignSystem.accentPrimary
                        : (isDark 
                            ? PremiumDesignSystem.darkTextTertiary 
                            : PremiumDesignSystem.lightTextTertiary),
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.center,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
