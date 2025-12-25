import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../../design/admin_design_system.dart';
import 'admin/admin_header.dart';
import '../../providers/auth_provider.dart';

class AdminMainLayout extends StatelessWidget {
  final Widget child;
  final String currentPath;

  const AdminMainLayout({
    super.key,
    required this.child,
    required this.currentPath,
  });

  @override
  Widget build(BuildContext context) {
    return Consumer<AuthProvider>(
      builder: (context, authProvider, _) {
        // Strict ADMIN role check - redirect if not authenticated or not ADMIN
        if (!authProvider.isAuthenticated || authProvider.user?.role != 'ADMIN') {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (authProvider.isAuthenticated) {
              // User is logged in but not ADMIN, redirect to splash
              context.go('/splash');
            } else {
              // Not logged in, redirect to admin login
              context.go('/admin-login');
            }
          });
          
          return Scaffold(
            backgroundColor: Theme.of(context).brightness == Brightness.dark
              ? AdminDesignSystem.darkBackground
              : AdminDesignSystem.lightBackground,
            body: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.block,
                    size: 64,
                    color: Colors.red,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Access Denied',
                    style: Theme.of(context).textTheme.headlineSmall,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Only ADMIN role users can access this portal.',
                    style: Theme.of(context).textTheme.bodyMedium,
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 24),
                  CircularProgressIndicator(),
                ],
              ),
            ),
          );
        }
        
        final isDark = Theme.of(context).brightness == Brightness.dark;
        final bgColor = isDark 
          ? AdminDesignSystem.darkBackground 
          : AdminDesignSystem.lightBackground;
        
        return Scaffold(
          backgroundColor: bgColor,
          body: SafeArea(
            bottom: false, // Let bottom nav handle its own safe area
            child: Column(
              children: [
                // Global Header - Fixed 88px
                AdminHeader(currentPath: currentPath),
                // Main Content with Background Blur Effect
                Expanded(
                  child: ClipRRect(
                    borderRadius: const BorderRadius.only(
                      topLeft: Radius.circular(AdminDesignSystem.radius2XL),
                      topRight: Radius.circular(AdminDesignSystem.radius2XL),
                    ),
                    child: Container(
                      decoration: BoxDecoration(
                        gradient: isDark
                          ? LinearGradient(
                              colors: [
                                AdminDesignSystem.darkBackground,
                                AdminDesignSystem.darkSurface.withValues(alpha: 0.8),
                                AdminDesignSystem.darkBackground,
                              ],
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                              stops: const [0.0, 0.5, 1.0],
                            )
                          : LinearGradient(
                              colors: [
                                AdminDesignSystem.lightBackground,
                                Colors.white.withValues(alpha: 0.9),
                                AdminDesignSystem.lightBackground,
                              ],
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                              stops: const [0.0, 0.5, 1.0],
                            ),
                      ),
                      child: child,
                    ),
                  ),
                ),
              ],
            ),
          ),
          bottomNavigationBar: _buildBottomNav(context),
        );
      },
    );
  }

  Widget _buildBottomNav(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    
    int currentIndex = 0;
    if (currentPath == '/admin-dashboard' || currentPath == '/admin') {
      currentIndex = 0;
    } else if (currentPath.startsWith('/admin/users')) {
      currentIndex = 1;
    } else if (currentPath.startsWith('/admin/careers')) {
      currentIndex = 2;
    } else if (currentPath.startsWith('/admin/profile')) {
      currentIndex = 3;
    }

    return Container(
      decoration: BoxDecoration(
        color: isDark ? AdminDesignSystem.darkSurface : Colors.white,
        border: Border(
          top: BorderSide(
            color: isDark ? AdminDesignSystem.darkBorder : AdminDesignSystem.lightBorder,
            width: 1,
          ),
        ),
      ),
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: 64,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              _buildNavItem(
                context,
                icon: Icons.dashboard_outlined,
                selectedIcon: Icons.dashboard_rounded,
                label: 'Dashboard',
                isSelected: currentIndex == 0,
                onTap: () => context.go('/admin-dashboard'),
                isDark: isDark,
              ),
              _buildNavItem(
                context,
                icon: Icons.people_outline,
                selectedIcon: Icons.people_rounded,
                label: 'Users',
                isSelected: currentIndex == 1,
                onTap: () => context.go('/admin/users'),
                isDark: isDark,
              ),
              _buildNavItem(
                context,
                icon: Icons.work_outline,
                selectedIcon: Icons.work_rounded,
                label: 'Careers',
                isSelected: currentIndex == 2,
                onTap: () => context.go('/admin/careers'),
                isDark: isDark,
              ),
              _buildNavItem(
                context,
                icon: Icons.person_outline,
                selectedIcon: Icons.person_rounded,
                label: 'Profile',
                isSelected: currentIndex == 3,
                onTap: () => context.go('/admin/profile'),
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
    final color = isSelected 
      ? (isDark ? AdminDesignSystem.neonBlue : AdminDesignSystem.adminPrimary)
      : (isDark ? AdminDesignSystem.darkTextTertiary : AdminDesignSystem.lightTextTertiary);

    return Expanded(
      child: InkWell(
        onTap: onTap,
        child: Container(
          decoration: isSelected 
            ? BoxDecoration(
                border: Border(
                  top: BorderSide(
                    color: isDark ? AdminDesignSystem.neonBlue : AdminDesignSystem.adminPrimary,
                    width: 3,
                  ),
                ),
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    (isDark ? AdminDesignSystem.neonBlue : AdminDesignSystem.adminPrimary).withValues(alpha: 0.1),
                    Colors.transparent,
                  ],
                  stops: const [0.0, 0.4],
                ),
              )
            : null,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                isSelected ? selectedIcon : icon,
                color: color,
                size: 26,
              ),
              const SizedBox(height: 4),
              Text(
                label,
                style: TextStyle(
                  fontSize: 11, // Slightly larger font for readability
                  fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
                  color: color,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
