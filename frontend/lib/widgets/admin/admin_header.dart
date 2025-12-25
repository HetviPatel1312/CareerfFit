// ignore_for_file: deprecated_member_use, unused_field, unused_element

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../../providers/theme_provider.dart';
import '../../design/admin_design_system.dart';

/// Premium Admin Header - Fixed 88px height, full-width, professional layout
class AdminHeader extends StatefulWidget {
  final String currentPath;
  
  const AdminHeader({super.key, required this.currentPath});

  @override
  State<AdminHeader> createState() => _AdminHeaderState();
}

class _AdminHeaderState extends State<AdminHeader> with SingleTickerProviderStateMixin {
  final TextEditingController _searchController = TextEditingController();
  final bool _isSearchHovered = false;
  final bool _isNotificationsHovered = false;
  bool _isThemeHovered = false;
  bool _isProfileHovered = false;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      height: 88, // Fixed height: 88px
      padding: const EdgeInsets.symmetric(
        horizontal: AdminDesignSystem.spacingMD, // Reduced padding
        vertical: AdminDesignSystem.spacingLG,
      ),
      decoration: BoxDecoration(
        gradient: isDark
          ? LinearGradient(
              colors: [
                const Color(0xFF0A0E27), // Deep blue
                const Color(0xFF1A1F3A), // Purple transition
                const Color(0xFF252B47), // Dark purple
              ],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            )
          : LinearGradient(
              colors: [
                Colors.white.withValues(alpha: 0.98),
                const Color(0xFFF8F9FA).withValues(alpha: 0.95),
              ],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
        border: Border(
          bottom: BorderSide(
            color: isDark
              ? AdminDesignSystem.neonBlue.withValues(alpha: 0.4)
              : AdminDesignSystem.lightBorder,
            width: 1.5,
          ),
        ),
        boxShadow: isDark
          ? AdminDesignSystem.getShadowElevated(isDark)
          : AdminDesignSystem.getShadowElevated(isDark),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          // Left Section: Logo + Title
          _buildLogo(),
          const SizedBox(width: AdminDesignSystem.spacingXL), // 20px spacing
          
          // App Name - Dynamic based on current path
          Expanded(
            child: Text(
              _getHeaderTitle(),
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w600,
                color: isDark
                  ? Colors.white
                  : AdminDesignSystem.lightTextPrimary,
                letterSpacing: -0.3,
                height: 1.0,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          
          const SizedBox(width: AdminDesignSystem.spacingMD),
          
          // Right Section: Icons aligned to the right
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              _buildThemeToggle(),
              const SizedBox(width: AdminDesignSystem.spacingMD),
              _buildProfileMenu(),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildLogo() {
    return Container(
      width: 48,
      height: 48,
      padding: const EdgeInsets.all(2),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.1),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(10),
        child: Image.asset(
          'assets/images/logo.png',
          fit: BoxFit.cover,
          errorBuilder: (_, __, ___) => const Icon(
            Icons.flash_on,
            color: Color(0xFF2563EB),
            size: 28,
          ),
        ),
      ),
    );
  }

  Widget _buildThemeToggle() {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final size = 44.0;
    final iconSize = 24.0;
    
    return Consumer<ThemeProvider>(
      builder: (context, themeProvider, _) {
        return MouseRegion(
          onEnter: (_) => setState(() => _isThemeHovered = true),
          onExit: (_) => setState(() => _isThemeHovered = false),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            curve: Curves.easeInOut,
            transform: Matrix4.identity()
              ..translate(0.0, _isThemeHovered ? -2.0 : 0.0),
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                onTap: () => themeProvider.toggleTheme(),
                borderRadius: BorderRadius.circular(AdminDesignSystem.radiusMD),
                child: Container(
                  width: size,
                  height: size,
                  decoration: BoxDecoration(
                    color: isDark
                      ? AdminDesignSystem.darkSurfaceElevated.withValues(alpha: _isThemeHovered ? 0.5 : 0.4)
                      : Colors.white.withValues(alpha: _isThemeHovered ? 0.8 : 0.6),
                    borderRadius: BorderRadius.circular(AdminDesignSystem.radiusMD),
                    border: Border.all(
                      color: isDark
                        ? AdminDesignSystem.neonBlue.withValues(alpha: _isThemeHovered ? 0.6 : 0.3)
                        : AdminDesignSystem.lightBorder,
                      width: 1,
                    ),
                    boxShadow: _isThemeHovered && isDark
                      ? [
                          BoxShadow(
                            color: AdminDesignSystem.neonBlue.withValues(alpha: 0.4),
                            blurRadius: 12,
                            spreadRadius: -2,
                            offset: const Offset(0, 2),
                          ),
                        ]
                      : _isThemeHovered
                        ? [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.1),
                              blurRadius: 8,
                              offset: const Offset(0, 2),
                            ),
                          ]
                        : null,
                  ),
                  child: Icon(
                    themeProvider.isDarkMode 
                      ? Icons.light_mode_rounded 
                      : Icons.dark_mode_rounded,
                    color: isDark 
                      ? AdminDesignSystem.darkTextPrimary
                      : AdminDesignSystem.lightTextPrimary,
                    size: iconSize,
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildProfileMenu({bool compact = false}) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final avatarRadius = 18.0; // Larger avatar
    final fontSize = 16.0;   // Larger font
    
    return Consumer<AuthProvider>(
      builder: (context, authProvider, _) {
        final user = authProvider.user;
        final userName = user?.fullName ?? 'Admin';
        final initials = _getInitials(userName);

        return MouseRegion(
          onEnter: (_) => setState(() => _isProfileHovered = true),
          onExit: (_) => setState(() => _isProfileHovered = false),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            child: PopupMenuButton<String>(
              offset: const Offset(0, 50),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(AdminDesignSystem.radiusLG),
              ),
              color: isDark 
                ? AdminDesignSystem.darkSurface 
                : AdminDesignSystem.lightSurface,
              child: Container(
                padding: EdgeInsets.all(compact ? 2 : 4),
                decoration: BoxDecoration(
                  color: isDark
                    ? AdminDesignSystem.darkSurfaceElevated.withValues(alpha: _isProfileHovered ? 0.5 : 0.4)
                    : Colors.white.withValues(alpha: _isProfileHovered ? 0.8 : 0.6),
                  borderRadius: BorderRadius.circular(AdminDesignSystem.radiusMD),
                  border: Border.all(
                    color: isDark
                      ? AdminDesignSystem.neonBlue.withValues(alpha: _isProfileHovered ? 0.6 : 0.3)
                      : AdminDesignSystem.lightBorder,
                    width: 1,
                  ),
                  boxShadow: _isProfileHovered && isDark
                    ? [
                        BoxShadow(
                          color: AdminDesignSystem.neonBlue.withValues(alpha: 0.4),
                          blurRadius: 12,
                          spreadRadius: -2,
                          offset: const Offset(0, 2),
                        ),
                      ]
                    : _isProfileHovered
                      ? [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.1),
                            blurRadius: 8,
                            offset: const Offset(0, 2),
                          ),
                        ]
                      : null,
                ),
                child: CircleAvatar(
                  radius: avatarRadius,
                  backgroundColor: isDark
                    ? AdminDesignSystem.neonBlue
                    : AdminDesignSystem.adminPrimary,
                  child: Text(
                    initials,
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: fontSize,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
              itemBuilder: (context) => [
                PopupMenuItem(
                  value: 'account',
                  child: Row(
                    children: [
                      Icon(
                        Icons.account_circle_outlined,
                        size: 20,
                        color: isDark ? AdminDesignSystem.neonBlue : AdminDesignSystem.adminPrimary,
                      ),
                      const SizedBox(width: AdminDesignSystem.spacingMD),
                      Text(
                        'Account',
                        style: AdminDesignSystem.getBodyMedium(isDark),
                      ),
                    ],
                  ),
                ),
                const PopupMenuDivider(),
                PopupMenuItem(
                  value: 'logout',
                  child: Row(
                    children: [
                      Icon(
                        Icons.logout_rounded,
                        size: 20,
                        color: AdminDesignSystem.error,
                      ),
                      const SizedBox(width: AdminDesignSystem.spacingMD),
                      Text(
                        'Logout',
                        style: AdminDesignSystem.getBodyMedium(isDark).copyWith(
                          color: AdminDesignSystem.error,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
              onSelected: (value) {
                switch (value) {
                  case 'account':
                    _showAccountDialog(context);
                    break;
                  case 'logout':
                    _showLogoutDialog(context);
                    break;
                }
              },
            ),
          ),
        );
      },
    );
  }

  String _getInitials(String name) {
    final parts = name.trim().split(' ');
    if (parts.length >= 2) {
      return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
    } else if (parts.isNotEmpty) {
      return parts[0][0].toUpperCase();
    }
    return 'A';
  }

  String _getHeaderTitle() {
    if (widget.currentPath == '/admin-dashboard' || widget.currentPath == '/admin') {
      return 'Admin';
    } else if (widget.currentPath.startsWith('/admin/users')) {
      return 'User Management';
    } else if (widget.currentPath.startsWith('/admin/careers')) {
      return 'Career Management';
    } else if (widget.currentPath.startsWith('/admin/profile')) {
      return 'Profile';
    }
    return 'Admin';
  }

  void _showSearchDialog(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: isDark 
          ? AdminDesignSystem.darkSurface 
          : AdminDesignSystem.lightSurface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AdminDesignSystem.radiusLG),
        ),
        title: Text(
          'Search',
          style: AdminDesignSystem.getHeading2(isDark),
        ),
        content: SizedBox(
          width: 400,
          child: TextField(
            controller: _searchController,
            autofocus: true,
            style: TextStyle(
              color: isDark 
                ? AdminDesignSystem.darkTextPrimary 
                : AdminDesignSystem.lightTextPrimary,
            ),
            decoration: InputDecoration(
              hintText: 'Search users, careers...',
              hintStyle: TextStyle(
                color: isDark 
                  ? AdminDesignSystem.darkTextMuted 
                  : AdminDesignSystem.lightTextMuted,
              ),
              prefixIcon: Icon(
                Icons.search_rounded,
                color: isDark ? AdminDesignSystem.neonBlue : AdminDesignSystem.adminPrimary,
              ),
              suffixIcon: _searchController.text.isNotEmpty
                ? IconButton(
                    icon: const Icon(Icons.clear_rounded),
                    onPressed: () {
                      _searchController.clear();
                      setState(() {});
                    },
                  )
                : null,
            ),
            onChanged: (value) => setState(() {}),
            onSubmitted: (value) {
              _handleSearch(value);
              Navigator.pop(context);
            },
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(
              'Cancel',
              style: TextStyle(
                color: isDark 
                  ? AdminDesignSystem.darkTextTertiary 
                  : AdminDesignSystem.lightTextTertiary,
              ),
            ),
          ),
          TextButton(
            onPressed: () {
              _handleSearch(_searchController.text);
              Navigator.pop(context);
            },
            child: Text(
              'Search',
              style: TextStyle(color: AdminDesignSystem.adminPrimary),
            ),
          ),
        ],
      ),
    );
  }

  void _handleSearch(String query) {
    if (query.trim().isEmpty) return;
    
    // Navigate to search results or filter current view
    // This is a placeholder - implement actual search logic
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Searching for: $query'),
        duration: const Duration(seconds: 1),
      ),
    );
  }

  void _showNotificationsPanel(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        decoration: BoxDecoration(
          color: isDark 
            ? AdminDesignSystem.darkSurface 
            : AdminDesignSystem.lightSurface,
          borderRadius: const BorderRadius.only(
            topLeft: Radius.circular(AdminDesignSystem.radiusXL),
            topRight: Radius.circular(AdminDesignSystem.radiusXL),
          ),
        ),
        padding: const EdgeInsets.all(AdminDesignSystem.spacingLG),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                Text(
                  'Notifications',
                  style: AdminDesignSystem.getHeading2(isDark),
                ),
                const Spacer(),
                IconButton(
                  icon: const Icon(Icons.close_rounded),
                  onPressed: () => Navigator.pop(context),
                  color: isDark 
                    ? AdminDesignSystem.darkTextTertiary 
                    : AdminDesignSystem.lightTextTertiary,
                ),
              ],
            ),
            const SizedBox(height: AdminDesignSystem.spacingLG),
            _buildNotificationItem(
              'New user registered',
              'John Doe just signed up',
              '2 min ago',
              Icons.person_add_rounded,
              AdminDesignSystem.info,
            ),
            const SizedBox(height: AdminDesignSystem.spacingMD),
            _buildNotificationItem(
              'Career added',
              'Software Engineer role was added',
              '15 min ago',
              Icons.work_rounded,
              AdminDesignSystem.success,
            ),
            const SizedBox(height: AdminDesignSystem.spacingMD),
            _buildNotificationItem(
              'System update',
              'Database backup completed',
              '1 hour ago',
              Icons.system_update_rounded,
              AdminDesignSystem.warning,
            ),
            const SizedBox(height: AdminDesignSystem.spacingLG),
          ],
        ),
      ),
    );
  }

  Widget _buildNotificationItem(
    String title,
    String message,
    String time,
    IconData icon,
    Color color,
  ) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    
    return Container(
      padding: const EdgeInsets.all(AdminDesignSystem.spacingMD),
      decoration: BoxDecoration(
        color: color.withValues(alpha: isDark ? 0.1 : 0.05),
        borderRadius: BorderRadius.circular(AdminDesignSystem.radiusMD),
        border: Border.all(
          color: color.withValues(alpha: 0.2),
          width: 1,
        ),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.2),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(icon, color: color, size: 20),
          ),
          const SizedBox(width: AdminDesignSystem.spacingMD),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: AdminDesignSystem.getBodyMedium(isDark).copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  message,
                  style: AdminDesignSystem.getBodySmall(isDark),
                ),
              ],
            ),
          ),
          Text(
            time,
            style: AdminDesignSystem.getBodySmall(isDark),
          ),
        ],
      ),
    );
  }

  void _showAccountDialog(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    
    showDialog(
      context: context,
      builder: (context) => Consumer<AuthProvider>(
        builder: (context, authProvider, _) {
          final user = authProvider.user;
          final userName = user?.fullName ?? 'Admin';
          final userEmail = user?.email ?? 'admin@careerfit.com';
          
          return AlertDialog(
            backgroundColor: isDark 
              ? AdminDesignSystem.darkSurface 
              : AdminDesignSystem.lightSurface,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(AdminDesignSystem.radiusLG),
            ),
            title: Text(
              'Account',
              style: AdminDesignSystem.getHeading2(isDark),
            ),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildAccountItem('Name', userName, Icons.person_outline_rounded, isDark),
                const SizedBox(height: AdminDesignSystem.spacingMD),
                _buildAccountItem('Email', userEmail, Icons.email_outlined, isDark),
                const SizedBox(height: AdminDesignSystem.spacingMD),
                _buildAccountItem('Role', 'Administrator', Icons.admin_panel_settings_outlined, isDark),
              ],
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: Text(
                  'Close',
                  style: TextStyle(color: AdminDesignSystem.adminPrimary),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildAccountItem(String label, String value, IconData icon, bool isDark) {
    return Row(
      children: [
        Icon(
          icon,
          size: 20,
          color: isDark ? AdminDesignSystem.neonBlue : AdminDesignSystem.adminPrimary,
        ),
        const SizedBox(width: AdminDesignSystem.spacingMD),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: AdminDesignSystem.getBodySmall(isDark).copyWith(
                  color: isDark 
                    ? AdminDesignSystem.darkTextTertiary 
                    : AdminDesignSystem.lightTextTertiary,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                value,
                style: AdminDesignSystem.getBodyMedium(isDark).copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }


  Future<void> _showLogoutDialog(BuildContext context) async {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: isDark 
          ? AdminDesignSystem.darkSurface 
          : AdminDesignSystem.lightSurface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AdminDesignSystem.radiusLG),
        ),
        title: Text(
          'Logout',
          style: AdminDesignSystem.getHeading2(isDark),
        ),
        content: Text(
          'Are you sure you want to logout from admin panel?',
          style: AdminDesignSystem.getBodyMedium(isDark),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(
              'Cancel',
              style: TextStyle(
                color: isDark 
                  ? AdminDesignSystem.darkTextTertiary 
                  : AdminDesignSystem.lightTextTertiary,
              ),
            ),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(
              'Logout',
              style: TextStyle(
                color: AdminDesignSystem.error,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );

    if (confirmed == true && context.mounted) {
      final authProvider = Provider.of<AuthProvider>(context, listen: false);
      await authProvider.logout();
      if (context.mounted) {
        context.go('/splash');
      }
    }
  }
}
