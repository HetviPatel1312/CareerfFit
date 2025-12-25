import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import '../../providers/auth_provider.dart';
import '../../providers/theme_provider.dart';
import '../../design/admin_design_system.dart';
import '../../widgets/error_dialog.dart';

class AdminProfileScreen extends StatefulWidget {
  const AdminProfileScreen({super.key});

  @override
  State<AdminProfileScreen> createState() => _AdminProfileScreenState();
}

class _AdminProfileScreenState extends State<AdminProfileScreen> {

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    
    return Container(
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
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(AdminDesignSystem.spacing2XL),
        child: Consumer<AuthProvider>(
          builder: (context, authProvider, _) {
            final user = authProvider.user;
            final userName = user?.fullName ?? 'Admin';
            final userEmail = user?.email ?? 'admin@careerfit.com';
            final initials = _getInitials(userName);
            
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Profile Header
                _buildProfileHeader(userName, userEmail, initials, isDark, user),
                
                const SizedBox(height: AdminDesignSystem.spacing3XL),
                
                // Account Information Section
                _buildSectionTitle('Account Information', isDark),
                const SizedBox(height: AdminDesignSystem.spacingLG),
                
                _buildSettingsCard(
                  icon: Icons.person_outline_rounded,
                  title: 'Edit Profile',
                  subtitle: 'Update your personal information',
                  isDark: isDark,
                  onTap: () => _showEditProfileDialog(context, user, isDark),
                ),
                
                const SizedBox(height: AdminDesignSystem.spacingLG),
                
                // Security Settings Section
                _buildSectionTitle('Security Settings', isDark),
                const SizedBox(height: AdminDesignSystem.spacingLG),
                
                _buildSettingsCard(
                  icon: Icons.lock_outline_rounded,
                  title: 'Change Password',
                  subtitle: 'Update your password',
                  isDark: isDark,
                  onTap: () => _showChangePasswordDialog(context, isDark),
                ),
                
                const SizedBox(height: AdminDesignSystem.spacingLG),
                
                // Network Settings Section
                _buildSectionTitle('Network Settings', isDark),
                const SizedBox(height: AdminDesignSystem.spacingLG),
                
                _buildSettingsCard(
                  icon: Icons.settings_ethernet_rounded,
                  title: 'Backend Configuration',
                  subtitle: 'Configure server connection for physical devices',
                  isDark: isDark,
                  onTap: () => context.push('/backend-config'),
                ),
                
                const SizedBox(height: AdminDesignSystem.spacingLG),
                
                // Preferences Section
                _buildSectionTitle('Preferences', isDark),
                const SizedBox(height: AdminDesignSystem.spacingLG),
                
                Consumer<ThemeProvider>(
                  builder: (context, themeProvider, _) {
                    return _buildSettingsCard(
                      icon: themeProvider.isDarkMode 
                        ? Icons.dark_mode_rounded 
                        : Icons.light_mode_rounded,
                      title: 'Theme',
                      subtitle: themeProvider.isDarkMode ? 'Dark mode' : 'Light mode',
                      isDark: isDark,
                      onTap: () => themeProvider.toggleTheme(),
                    );
                  },
                ),
                
                const SizedBox(height: AdminDesignSystem.spacing3XL),
                
                // Logout Button
                _buildLogoutButton(context, isDark),
                
                const SizedBox(height: AdminDesignSystem.spacing2XL),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _buildProfileHeader(String userName, String userEmail, String initials, bool isDark, dynamic user) {
    return Container(
      padding: const EdgeInsets.all(AdminDesignSystem.spacing2XL),
      decoration: AdminDesignSystem.getGlassCardDecoration(
        isDark,
        borderRadius: AdminDesignSystem.radius2XL,
        elevated: true,
        glowColor: isDark ? AdminDesignSystem.neonBlue : null,
      ),
      child: Row(
        children: [
          // Avatar
          Container(
            width: 80,
            height: 80,
            decoration: BoxDecoration(
              gradient: AdminDesignSystem.neonBlueGradient(),
              shape: BoxShape.circle,
              boxShadow: isDark
                ? AdminDesignSystem.getNeonGlow(AdminDesignSystem.neonBlue, isDark)
                : AdminDesignSystem.getShadowElevated(isDark),
            ),
            child: Center(
              child: Text(
                initials,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 32,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
          
          const SizedBox(width: AdminDesignSystem.spacing2XL),
          
          // User Info
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  userName,
                  style: AdminDesignSystem.getHeading2(isDark),
                ),
                const SizedBox(height: AdminDesignSystem.spacingXS),
                Text(
                  userEmail,
                  style: AdminDesignSystem.getBodyMedium(isDark),
                ),
                const SizedBox(height: AdminDesignSystem.spacingSM),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AdminDesignSystem.spacingMD,
                    vertical: AdminDesignSystem.spacingXS,
                  ),
                  decoration: BoxDecoration(
                    color: AdminDesignSystem.error.withValues(alpha: isDark ? 0.2 : 0.1),
                    borderRadius: BorderRadius.circular(AdminDesignSystem.radiusPill),
                    border: Border.all(
                      color: AdminDesignSystem.error.withValues(alpha: 0.5),
                      width: 1,
                    ),
                  ),
                  child: Text(
                    'ADMIN',
                    style: AdminDesignSystem.getLabel(isDark).copyWith(
                      color: AdminDesignSystem.error,
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionTitle(String title, bool isDark) {
    return Text(
      title,
      style: AdminDesignSystem.getHeading3(isDark),
    );
  }

  Widget _buildSettingsCard({
    required IconData icon,
    required String title,
    required String subtitle,
    required bool isDark,
    required VoidCallback onTap,
  }) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AdminDesignSystem.radiusXL),
        child: Container(
          padding: const EdgeInsets.all(AdminDesignSystem.spacingLG),
          decoration: AdminDesignSystem.getGlassCardDecoration(
            isDark,
            borderRadius: AdminDesignSystem.radiusXL,
            elevated: true,
          ),
          child: Row(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: AdminDesignSystem.adminPrimary.withValues(
                    alpha: isDark ? 0.2 : 0.1,
                  ),
                  borderRadius: BorderRadius.circular(AdminDesignSystem.radiusMD),
                ),
                child: Icon(
                  icon,
                  color: AdminDesignSystem.adminPrimary,
                  size: 24,
                ),
              ),
              const SizedBox(width: AdminDesignSystem.spacingLG),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: AdminDesignSystem.getBodyLarge(isDark).copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      style: AdminDesignSystem.getBodySmall(isDark),
                    ),
                  ],
                ),
              ),
              Icon(
                Icons.arrow_forward_ios_rounded,
                size: 16,
                color: isDark
                  ? AdminDesignSystem.darkTextTertiary
                  : AdminDesignSystem.lightTextTertiary,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildLogoutButton(BuildContext context, bool isDark) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () => _showLogoutDialog(context, isDark),
        borderRadius: BorderRadius.circular(AdminDesignSystem.radiusXL),
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(vertical: AdminDesignSystem.spacingLG),
          decoration: BoxDecoration(
            color: AdminDesignSystem.error.withValues(alpha: isDark ? 0.2 : 0.1),
            borderRadius: BorderRadius.circular(AdminDesignSystem.radiusXL),
            border: Border.all(
              color: AdminDesignSystem.error.withValues(alpha: 0.5),
              width: 1.5,
            ),
            boxShadow: isDark
              ? AdminDesignSystem.getNeonGlow(AdminDesignSystem.error, isDark)
              : AdminDesignSystem.getShadow(isDark),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.logout_rounded,
                color: AdminDesignSystem.error,
                size: 20,
              ),
              const SizedBox(width: AdminDesignSystem.spacingMD),
              Text(
                'Logout',
                style: AdminDesignSystem.getBodyLarge(isDark).copyWith(
                  color: AdminDesignSystem.error,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),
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

  void _showEditProfileDialog(BuildContext context, dynamic user, bool isDark) {
    final firstNameController = TextEditingController(text: user?.firstName ?? '');
    final lastNameController = TextEditingController(text: user?.lastName ?? '');
    final emailController = TextEditingController(text: user?.email ?? '');
    final formKey = GlobalKey<FormState>();
    bool isLoading = false;

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          backgroundColor: isDark 
            ? AdminDesignSystem.darkSurface 
            : AdminDesignSystem.lightSurface,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AdminDesignSystem.radius2XL),
          ),
          title: Row(
            children: [
              Icon(
                Icons.person_outline_rounded,
                color: AdminDesignSystem.adminPrimary,
                size: 24,
              ),
              const SizedBox(width: AdminDesignSystem.spacingMD),
              Text(
                'Edit Profile',
                style: AdminDesignSystem.getHeading2(isDark),
              ),
            ],
          ),
          content: SizedBox(
            width: 400,
            child: Form(
              key: formKey,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextFormField(
                    controller: firstNameController,
                    style: AdminDesignSystem.getBodyMedium(isDark),
                    decoration: InputDecoration(
                      labelText: 'First Name',
                      labelStyle: AdminDesignSystem.getBodySmall(isDark),
                      prefixIcon: Icon(
                        Icons.person_outline_rounded,
                        color: AdminDesignSystem.adminPrimary,
                      ),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(AdminDesignSystem.radiusMD),
                      ),
                    ),
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return 'First name is required';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: AdminDesignSystem.spacingLG),
                  TextFormField(
                    controller: lastNameController,
                    style: AdminDesignSystem.getBodyMedium(isDark),
                    decoration: InputDecoration(
                      labelText: 'Last Name',
                      labelStyle: AdminDesignSystem.getBodySmall(isDark),
                      prefixIcon: Icon(
                        Icons.person_outline_rounded,
                        color: AdminDesignSystem.adminPrimary,
                      ),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(AdminDesignSystem.radiusMD),
                      ),
                    ),
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return 'Last name is required';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: AdminDesignSystem.spacingLG),
                  TextFormField(
                    controller: emailController,
                    style: AdminDesignSystem.getBodyMedium(isDark),
                    keyboardType: TextInputType.emailAddress,
                    decoration: InputDecoration(
                      labelText: 'Email',
                      labelStyle: AdminDesignSystem.getBodySmall(isDark),
                      prefixIcon: Icon(
                        Icons.email_outlined,
                        color: AdminDesignSystem.adminPrimary,
                      ),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(AdminDesignSystem.radiusMD),
                      ),
                    ),
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return 'Email is required';
                      }
                      if (!RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$').hasMatch(value.trim())) {
                        return 'Please enter a valid email';
                      }
                      return null;
                    },
                  ),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: isLoading ? null : () => Navigator.pop(context),
              child: Text(
                'Cancel',
                style: TextStyle(
                  color: isDark 
                    ? AdminDesignSystem.darkTextTertiary 
                    : AdminDesignSystem.lightTextTertiary,
                ),
              ),
            ),
            ElevatedButton(
              onPressed: isLoading ? null : () async {
                if (!formKey.currentState!.validate()) return;

                setDialogState(() => isLoading = true);
                final authProvider = Provider.of<AuthProvider>(context, listen: false);
                final success = await authProvider.updateProfile(
                  firstNameController.text.trim(),
                  lastNameController.text.trim(),
                  emailController.text.trim(),
                );

                if (context.mounted) {
                  setDialogState(() => isLoading = false);
                  if (success) {
                    Navigator.pop(context);
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          'Profile updated successfully!',
                          style: AdminDesignSystem.getBodyMedium(isDark),
                        ),
                        backgroundColor: AdminDesignSystem.success,
                      ),
                    );
                  } else {
                    ErrorDialog.show(
                      context,
                      title: 'Update Failed',
                      error: authProvider.error ?? 'Failed to update profile',
                    );
                  }
                }
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AdminDesignSystem.adminPrimary,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(AdminDesignSystem.radiusMD),
                ),
              ),
              child: isLoading
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                    ),
                  )
                : const Text('Save'),
            ),
          ],
        ),
      ),
    );
  }

  void _showChangePasswordDialog(BuildContext context, bool isDark) {
    final currentPasswordController = TextEditingController();
    final newPasswordController = TextEditingController();
    final confirmPasswordController = TextEditingController();
    final formKey = GlobalKey<FormState>();
    bool isLoading = false;
    bool showCurrentPassword = false;
    bool showNewPassword = false;
    bool showConfirmPassword = false;

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          backgroundColor: isDark 
            ? AdminDesignSystem.darkSurface 
            : AdminDesignSystem.lightSurface,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AdminDesignSystem.radius2XL),
          ),
          title: Row(
            children: [
              Icon(
                Icons.lock_outline_rounded,
                color: AdminDesignSystem.adminPrimary,
                size: 24,
              ),
              const SizedBox(width: AdminDesignSystem.spacingMD),
              Text(
                'Change Password',
                style: AdminDesignSystem.getHeading2(isDark),
              ),
            ],
          ),
          content: SizedBox(
            width: 400,
            child: Form(
              key: formKey,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextFormField(
                    controller: currentPasswordController,
                    style: AdminDesignSystem.getBodyMedium(isDark),
                    obscureText: !showCurrentPassword,
                    decoration: InputDecoration(
                      labelText: 'Current Password',
                      labelStyle: AdminDesignSystem.getBodySmall(isDark),
                      prefixIcon: Icon(
                        Icons.lock_outline_rounded,
                        color: AdminDesignSystem.adminPrimary,
                      ),
                      suffixIcon: IconButton(
                        icon: Icon(
                          showCurrentPassword 
                            ? Icons.visibility_rounded 
                            : Icons.visibility_off_rounded,
                        ),
                        onPressed: () => setDialogState(() => showCurrentPassword = !showCurrentPassword),
                      ),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(AdminDesignSystem.radiusMD),
                      ),
                    ),
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Current password is required';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: AdminDesignSystem.spacingLG),
                  TextFormField(
                    controller: newPasswordController,
                    style: AdminDesignSystem.getBodyMedium(isDark),
                    obscureText: !showNewPassword,
                    decoration: InputDecoration(
                      labelText: 'New Password',
                      labelStyle: AdminDesignSystem.getBodySmall(isDark),
                      prefixIcon: Icon(
                        Icons.lock_rounded,
                        color: AdminDesignSystem.adminPrimary,
                      ),
                      suffixIcon: IconButton(
                        icon: Icon(
                          showNewPassword 
                            ? Icons.visibility_rounded 
                            : Icons.visibility_off_rounded,
                        ),
                        onPressed: () => setDialogState(() => showNewPassword = !showNewPassword),
                      ),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(AdminDesignSystem.radiusMD),
                      ),
                    ),
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'New password is required';
                      }
                      if (value.length < 6) {
                        return 'Password must be at least 6 characters';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: AdminDesignSystem.spacingLG),
                  TextFormField(
                    controller: confirmPasswordController,
                    style: AdminDesignSystem.getBodyMedium(isDark),
                    obscureText: !showConfirmPassword,
                    decoration: InputDecoration(
                      labelText: 'Confirm New Password',
                      labelStyle: AdminDesignSystem.getBodySmall(isDark),
                      prefixIcon: Icon(
                        Icons.lock_rounded,
                        color: AdminDesignSystem.adminPrimary,
                      ),
                      suffixIcon: IconButton(
                        icon: Icon(
                          showConfirmPassword 
                            ? Icons.visibility_rounded 
                            : Icons.visibility_off_rounded,
                        ),
                        onPressed: () => setDialogState(() => showConfirmPassword = !showConfirmPassword),
                      ),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(AdminDesignSystem.radiusMD),
                      ),
                    ),
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Please confirm your password';
                      }
                      if (value != newPasswordController.text) {
                        return 'Passwords do not match';
                      }
                      return null;
                    },
                  ),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: isLoading ? null : () => Navigator.pop(context),
              child: Text(
                'Cancel',
                style: TextStyle(
                  color: isDark 
                    ? AdminDesignSystem.darkTextTertiary 
                    : AdminDesignSystem.lightTextTertiary,
                ),
              ),
            ),
            ElevatedButton(
              onPressed: isLoading ? null : () async {
                if (!formKey.currentState!.validate()) return;

                setDialogState(() => isLoading = true);
                final authProvider = Provider.of<AuthProvider>(context, listen: false);
                final success = await authProvider.changePassword(
                  currentPasswordController.text,
                  newPasswordController.text,
                );

                if (context.mounted) {
                  setDialogState(() => isLoading = false);
                  if (success) {
                    Navigator.pop(context);
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          'Password changed successfully!',
                          style: AdminDesignSystem.getBodyMedium(isDark),
                        ),
                        backgroundColor: AdminDesignSystem.success,
                      ),
                    );
                  } else {
                    ErrorDialog.show(
                      context,
                      title: 'Password Change Failed',
                      error: authProvider.error ?? 'Failed to change password',
                    );
                  }
                }
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AdminDesignSystem.adminPrimary,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(AdminDesignSystem.radiusMD),
                ),
              ),
              child: isLoading
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                    ),
                  )
                : const Text('Change Password'),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _showLogoutDialog(BuildContext context, bool isDark) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: isDark 
          ? AdminDesignSystem.darkSurface 
          : AdminDesignSystem.lightSurface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AdminDesignSystem.radius2XL),
        ),
        title: Row(
          children: [
            Icon(
              Icons.logout_rounded,
              color: AdminDesignSystem.error,
              size: 24,
            ),
            const SizedBox(width: AdminDesignSystem.spacingMD),
            Text(
              'Logout',
              style: AdminDesignSystem.getHeading2(isDark),
            ),
          ],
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
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: AdminDesignSystem.error,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(AdminDesignSystem.radiusMD),
              ),
            ),
            child: const Text('Logout'),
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
