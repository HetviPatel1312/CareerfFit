// ignore_for_file: no_leading_underscores_for_local_identifiers

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../providers/admin_provider.dart';
import '../../providers/auth_provider.dart';
import '../../design/admin_design_system.dart';
import '../../widgets/error_dialog.dart';

class AdminDashboardScreen extends StatefulWidget {
  const AdminDashboardScreen({super.key});

  @override
  State<AdminDashboardScreen> createState() => _AdminDashboardScreenState();
}

class _AdminDashboardScreenState extends State<AdminDashboardScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _refreshData();
    });
  }

  Future<void> _refreshData() async {
    final adminProvider = Provider.of<AdminProvider>(context, listen: false);
    await adminProvider.fetchDashboardStats();
    adminProvider.fetchTopCareers();
    adminProvider.fetchUsers();
    adminProvider.fetchCareers();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Refresh stats when returning to dashboard
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final adminProvider = Provider.of<AdminProvider>(context, listen: false);
      // Only refresh if stats are stale (older than 5 seconds)
      if (adminProvider.dashboardStats == null) {
        adminProvider.fetchDashboardStats();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
        onRefresh: () async {
          final adminProvider = Provider.of<AdminProvider>(context, listen: false);
          await adminProvider.fetchDashboardStats();
          await adminProvider.fetchTopCareers();
          await adminProvider.fetchUsers();
          await adminProvider.fetchCareers();
        },
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AdminDesignSystem.spacing2XL), // 24px outer padding
          child: Consumer<AdminProvider>(
            builder: (context, adminProvider, _) {
              if (adminProvider.isLoading && adminProvider.dashboardStats == null) {
                return const Center(
                  child: Padding(
                    padding: EdgeInsets.all(40.0),
                    child: CircularProgressIndicator(),
                  ),
                );
              }

              if (adminProvider.error != null && adminProvider.dashboardStats == null) {
                return Center(
                  child: Padding(
                    padding: const EdgeInsets.all(40.0),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.error_outline,
                          size: 64,
                          color: Colors.red,
                        ),
                        const SizedBox(height: 16),
                        Text(
                          'Error loading dashboard',
                          style: AdminDesignSystem.getHeading3(false),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          adminProvider.error!,
                          textAlign: TextAlign.center,
                          style: AdminDesignSystem.getBodyMedium(false),
                        ),
                        const SizedBox(height: 24),
                        ElevatedButton(
                          onPressed: () {
                            adminProvider.clearError();
                            _refreshData();
                          },
                          child: const Text('Retry'),
                        ),
                      ],
                    ),
                  ),
                );
              }

              final stats = adminProvider.dashboardStats ?? {};
              final totalUsers = stats['totalUsers'] ?? 0;
              final totalCareers = stats['totalCareers'] ?? 0;

              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: AdminDesignSystem.spacingLG),

                  
                  const SizedBox(height: AdminDesignSystem.spacingLG),

                  // KPI Cards Section
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AdminDesignSystem.spacingLG,
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: _buildKPICard(
                            'Total Users',
                            '$totalUsers',
                            Icons.people_outline_rounded,
                            AdminDesignSystem.adminPrimary,
                            100,
                          ),
                        ),
                        const SizedBox(width: AdminDesignSystem.spacingMD),
                        Expanded(
                          child: _buildKPICard(
                            'Total Careers',
                            '$totalCareers',
                            Icons.work_outline_rounded,
                            AdminDesignSystem.success,
                            200,
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: AdminDesignSystem.spacing3XL),

                  // Quick Actions
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AdminDesignSystem.spacingLG,
                    ),
                    child: _buildSectionTitle('Quick Actions'),
                  ),
                  const SizedBox(height: AdminDesignSystem.spacingLG),

                  Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AdminDesignSystem.spacingLG,
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: _buildQuickActionButton(
                            'Add Career Role',
                            Icons.add_business_rounded,
                            AdminDesignSystem.success,
                            () => _showAddCareerDialog(context),
                            600,
                          ),
                        ),
                        const SizedBox(width: AdminDesignSystem.spacingMD),
                        Expanded(
                          child: _buildQuickActionButton(
                            'Add Admin',
                            Icons.admin_panel_settings_rounded,
                            AdminDesignSystem.neonPurple,
                            () => _showAddAdminDialog(context),
                            650,
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: AdminDesignSystem.spacing3XL),

                  // Main Management Cards
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AdminDesignSystem.spacingLG,
                    ),
                    child: _buildSectionTitle('Management Modules'),
                  ),
                  const SizedBox(height: AdminDesignSystem.spacingLG),

                  Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AdminDesignSystem.spacingLG,
                    ),
                    child: Column(
                      children: [
                        // User Management Card
                        _buildManagementCard(
                          title: 'User Management',
                          icon: Icons.people_outline_rounded,
                          color: AdminDesignSystem.adminPrimary,
                          onTap: () => context.push('/admin/users'),
                          delay: 900,
                        ),

                        const SizedBox(height: AdminDesignSystem.spacingLG),

                        // Career Management Card
                        _buildManagementCard(
                          title: 'Career Management',
                          icon: Icons.work_outline_rounded,
                          color: AdminDesignSystem.success,
                          onTap: () => context.push('/admin/careers'),
                          delay: 1000,
                        ),

                        const SizedBox(height: AdminDesignSystem.spacingLG),

                        // Profile Settings Card
                        _buildManagementCard(
                          title: 'Profile Settings',
                          icon: Icons.person_outline_rounded,
                          color: AdminDesignSystem.neonPurple,
                          onTap: () => context.push('/admin/profile'),
                          delay: 1100,
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: AdminDesignSystem.spacing3XL),
                ],
              );
            },
          ),
        ),
      );
  }

  Widget _buildSectionTitle(String title) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Text(
      title,
      style: AdminDesignSystem.getHeading3(isDark),
    ).animate().fadeIn(delay: 500.ms);
  }

  Widget _buildKPICard(String label, String value, IconData icon, Color color, int delay) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    
    return Container(
      padding: const EdgeInsets.all(AdminDesignSystem.spacing2XL),
      decoration: AdminDesignSystem.getGlassCardDecoration(
        isDark,
        borderRadius: AdminDesignSystem.radius2XL,
        elevated: true,
        glowColor: isDark ? color : null,
      ).copyWith(
        boxShadow: [
          ...AdminDesignSystem.getShadowElevated(isDark),
          if (isDark)
            ...AdminDesignSystem.getNeonGlow(color, isDark),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 56,
            height: 56,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  color,
                  color.withValues(alpha: 0.7),
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(AdminDesignSystem.radiusMD),
              boxShadow: isDark
                ? AdminDesignSystem.getNeonGlow(color, isDark)
                : AdminDesignSystem.getShadow(isDark),
            ),
            child: Icon(icon, color: Colors.white, size: 28),
          ),
          const SizedBox(height: AdminDesignSystem.spacing2XL),
          Text(
            value,
            style: AdminDesignSystem.getHeading1(isDark).copyWith(
              fontSize: 32,
              fontWeight: FontWeight.w700,
              letterSpacing: -1.0,
            ),
          ),
          const SizedBox(height: AdminDesignSystem.spacingXS),
          Text(
            label,
            style: AdminDesignSystem.getLabel(isDark).copyWith(
              fontSize: 12,
            ),
          ),
        ],
      ),
    ).animate().fadeIn(delay: delay.ms, duration: 500.ms).slideY(begin: 0.15, end: 0);
  }

  Widget _buildQuickActionButton(String label, IconData icon, Color color, VoidCallback onTap, int delay) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AdminDesignSystem.radiusXL),
        child: Container(
          height: 100, // Fixed height for all buttons
          padding: const EdgeInsets.symmetric(
            horizontal: AdminDesignSystem.spacingMD,
            vertical: AdminDesignSystem.spacingLG,
          ),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                color.withValues(alpha: isDark ? 0.25 : 0.15),
                color.withValues(alpha: isDark ? 0.15 : 0.08),
              ],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(AdminDesignSystem.radiusXL),
            border: Border.all(
              color: color.withValues(alpha: isDark ? 0.5 : 0.4),
              width: 1.5,
            ),
            boxShadow: isDark
              ? AdminDesignSystem.getNeonGlow(color, isDark)
              : AdminDesignSystem.getShadow(isDark),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, color: color, size: 24),
              const SizedBox(height: AdminDesignSystem.spacingSM),
              Flexible(
                child: Text(
                  label,
                  style: AdminDesignSystem.getBodySmall(isDark).copyWith(
                    color: color,
                    fontWeight: FontWeight.w600,
                    fontSize: 11,
                  ),
                  textAlign: TextAlign.center,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
        ),
      ),
    ).animate().fadeIn(delay: delay.ms);
  }

  Widget _buildManagementCard({
    required String title,
    required IconData icon,
    required Color color,
    required VoidCallback onTap,
    required int delay,
  }) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AdminDesignSystem.radius2XL),
        child: Container(
          padding: const EdgeInsets.all(AdminDesignSystem.spacing2XL),
          decoration: AdminDesignSystem.getGlassCardDecoration(
            isDark,
            borderRadius: AdminDesignSystem.radius2XL,
            elevated: true,
            glowColor: isDark ? color : null,
          ),
          child: Row(
            children: [
              Container(
                width: 64,
                height: 64,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [color, color.withValues(alpha: 0.7)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(AdminDesignSystem.radiusMD),
                  boxShadow: isDark
                    ? AdminDesignSystem.getNeonGlow(color, isDark)
                    : [
                        BoxShadow(
                          color: color.withValues(alpha: 0.3),
                          blurRadius: 12,
                          offset: const Offset(0, 4),
                        ),
                      ],
                ),
                child: Icon(icon, size: 28, color: Colors.white),
              ),
              const SizedBox(width: AdminDesignSystem.spacingLG),
              Expanded(
                child: Text(
                  title,
                  style: AdminDesignSystem.getHeading3(isDark),
                ),
              ),
              Icon(
                Icons.arrow_forward_ios_rounded,
                color: isDark
                    ? AdminDesignSystem.darkTextTertiary
                    : AdminDesignSystem.lightTextTertiary,
                size: 18,
              ),
            ],
          ),
        ),
      ),
    ).animate().fadeIn(delay: delay.ms, duration: 500.ms).scale(
      begin: const Offset(0.96, 0.96),
      end: const Offset(1, 1),
    );
  }

  void _showAddAdminDialog(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    
    // Verify user is admin before showing dialog
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final currentUser = authProvider.user;
    
    if (currentUser == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Please login to continue',
            style: AdminDesignSystem.getBodyMedium(isDark),
          ),
          backgroundColor: AdminDesignSystem.error,
        ),
      );
      return;
    }
    
    if (currentUser.role != 'ADMIN') {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Admin privileges required. Current role: ${currentUser.role}',
            style: AdminDesignSystem.getBodyMedium(isDark),
          ),
          backgroundColor: AdminDesignSystem.error,
        ),
      );
      return;
    }
    
    final firstNameController = TextEditingController();
    final lastNameController = TextEditingController();
    final emailController = TextEditingController();
    final passwordController = TextEditingController();
    final confirmPasswordController = TextEditingController();
    final formKey = GlobalKey<FormState>();
    bool isLoading = false;
    bool showPassword = false;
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
                Icons.admin_panel_settings_rounded,
                color: AdminDesignSystem.neonPurple,
                size: 24,
              ),
              const SizedBox(width: AdminDesignSystem.spacingMD),
              Text(
                'Add New Admin',
                style: AdminDesignSystem.getHeading2(isDark),
              ),
            ],
          ),
          content: SizedBox(
            width: 450,
            child: SingleChildScrollView(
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
                          color: AdminDesignSystem.neonPurple,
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
                          color: AdminDesignSystem.neonPurple,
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
                          color: AdminDesignSystem.neonPurple,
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
                    const SizedBox(height: AdminDesignSystem.spacingLG),
                    TextFormField(
                      controller: passwordController,
                      style: AdminDesignSystem.getBodyMedium(isDark),
                      obscureText: !showPassword,
                      decoration: InputDecoration(
                        labelText: 'Password',
                        labelStyle: AdminDesignSystem.getBodySmall(isDark),
                        prefixIcon: Icon(
                          Icons.lock_outline_rounded,
                          color: AdminDesignSystem.neonPurple,
                        ),
                        suffixIcon: IconButton(
                          icon: Icon(
                            showPassword 
                              ? Icons.visibility_rounded 
                              : Icons.visibility_off_rounded,
                          ),
                          onPressed: () => setDialogState(() => showPassword = !showPassword),
                        ),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(AdminDesignSystem.radiusMD),
                        ),
                      ),
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Password is required';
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
                        labelText: 'Confirm Password',
                        labelStyle: AdminDesignSystem.getBodySmall(isDark),
                        prefixIcon: Icon(
                          Icons.lock_rounded,
                          color: AdminDesignSystem.neonPurple,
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
                          return 'Please confirm password';
                        }
                        if (value != passwordController.text) {
                          return 'Passwords do not match';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: AdminDesignSystem.spacingMD),
                    Container(
                      padding: const EdgeInsets.all(AdminDesignSystem.spacingMD),
                      decoration: BoxDecoration(
                        color: AdminDesignSystem.neonPurple.withValues(alpha: isDark ? 0.2 : 0.1),
                        borderRadius: BorderRadius.circular(AdminDesignSystem.radiusMD),
                        border: Border.all(
                          color: AdminDesignSystem.neonPurple.withValues(alpha: 0.3),
                          width: 1,
                        ),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            Icons.info_outline_rounded,
                            size: 18,
                            color: AdminDesignSystem.neonPurple,
                          ),
                          const SizedBox(width: AdminDesignSystem.spacingSM),
                          Expanded(
                            child: Text(
                              'The new user will be created with ADMIN role by default',
                              style: AdminDesignSystem.getBodySmall(isDark),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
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
                
                try {
                  final adminProvider = Provider.of<AdminProvider>(context, listen: false);
                  final success = await adminProvider.createAdmin(
                    firstName: firstNameController.text.trim(),
                    lastName: lastNameController.text.trim(),
                    email: emailController.text.trim(),
                    password: passwordController.text,
                  );

                  if (!context.mounted) return;
                  
                  setDialogState(() => isLoading = false);
                  
                  if (success) {
                    Navigator.pop(context);
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          'Admin user created successfully with ADMIN role!',
                          style: AdminDesignSystem.getBodyMedium(isDark),
                        ),
                        backgroundColor: AdminDesignSystem.success,
                        duration: const Duration(seconds: 3),
                      ),
                    );
                  } else {
                    // Show error dialog instead of snackbar for better visibility
                    showDialog(
                      context: context,
                      builder: (errorContext) => AlertDialog(
                        backgroundColor: isDark 
                          ? AdminDesignSystem.darkSurface 
                          : AdminDesignSystem.lightSurface,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(AdminDesignSystem.radius2XL),
                        ),
                        title: Row(
                          children: [
                            Icon(
                              Icons.error_outline_rounded,
                              color: AdminDesignSystem.error,
                              size: 24,
                            ),
                            const SizedBox(width: AdminDesignSystem.spacingMD),
                            Text(
                              'Failed to Create Admin',
                              style: AdminDesignSystem.getHeading3(isDark),
                            ),
                          ],
                        ),
                        content: Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              adminProvider.error ?? 'Failed to create admin user. Please try again.',
                              style: AdminDesignSystem.getBodyMedium(isDark),
                            ),
                            if (adminProvider.error != null && (adminProvider.error!.contains('401') || adminProvider.error!.contains('Authentication')))
                              Padding(
                                padding: const EdgeInsets.only(top: AdminDesignSystem.spacingMD),
                                child: Text(
                                  'Tip: Try logging out and logging back in as an admin to refresh your session.',
                                  style: AdminDesignSystem.getBodySmall(isDark).copyWith(
                                    color: AdminDesignSystem.warning,
                                  ),
                                ),
                              ),
                          ],
                        ),
                        actions: [
                          TextButton(
                            onPressed: () => Navigator.pop(errorContext),
                            child: Text(
                              'OK',
                              style: TextStyle(
                                color: AdminDesignSystem.adminPrimary,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      ),
                    );
                  }
                } catch (e) {
                  if (!context.mounted) return;
                  setDialogState(() => isLoading = false);
                  showDialog(
                    context: context,
                    builder: (errorContext) => AlertDialog(
                      backgroundColor: isDark 
                        ? AdminDesignSystem.darkSurface 
                        : AdminDesignSystem.lightSurface,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(AdminDesignSystem.radius2XL),
                      ),
                      title: Row(
                        children: [
                          Icon(
                            Icons.error_outline_rounded,
                            color: AdminDesignSystem.error,
                            size: 24,
                          ),
                          const SizedBox(width: AdminDesignSystem.spacingMD),
                          Text(
                            'Error',
                            style: AdminDesignSystem.getHeading3(isDark),
                          ),
                        ],
                      ),
                      content: Text(
                        'An unexpected error occurred: ${e.toString()}',
                        style: AdminDesignSystem.getBodyMedium(isDark),
                      ),
                      actions: [
                        TextButton(
                          onPressed: () => Navigator.pop(errorContext),
                          child: Text(
                            'OK',
                            style: TextStyle(
                              color: AdminDesignSystem.adminPrimary,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                  );
                }
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AdminDesignSystem.neonPurple,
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
                : const Text('Create Admin'),
            ),
          ],
        ),
      ),
    );
  }

  void _showAddCareerDialog(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final titleController = TextEditingController();
    final descriptionController = TextEditingController();
    final categoryController = TextEditingController();
    final salaryController = TextEditingController();
    final durationController = TextEditingController();
    final formKey = GlobalKey<FormState>();
    bool isLoading = false;

    int _calculateDemandScore() {
      final salary = double.tryParse(salaryController.text) ?? 0.0;
      int baseScore = 70;
      if (salary >= 150000) {
        baseScore = 90;
      } else if (salary >= 120000) {
        baseScore = 85;
      } else if (salary >= 100000) {
        baseScore = 80;
      } else if (salary >= 80000) {
        baseScore = 75;
      }
      final randomFactor = DateTime.now().millisecond % 6;
      return (baseScore + randomFactor).clamp(60, 99);
    }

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
                Icons.add_business_rounded,
                color: AdminDesignSystem.success,
                size: 24,
              ),
              const SizedBox(width: AdminDesignSystem.spacingMD),
              Text(
                'Add Career Role',
                style: AdminDesignSystem.getHeading2(isDark),
              ),
            ],
          ),
          content: SizedBox(
            width: 500,
            child: SingleChildScrollView(
              child: Form(
                key: formKey,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TextFormField(
                      controller: titleController,
                      style: AdminDesignSystem.getBodyMedium(isDark),
                      decoration: InputDecoration(
                        labelText: 'Career Title',
                        labelStyle: AdminDesignSystem.getBodySmall(isDark),
                        prefixIcon: Icon(
                          Icons.work_outline,
                          color: AdminDesignSystem.success,
                        ),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(AdminDesignSystem.radiusMD),
                        ),
                      ),
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return 'Career title is required';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: AdminDesignSystem.spacingLG),
                    TextFormField(
                      controller: descriptionController,
                      style: AdminDesignSystem.getBodyMedium(isDark),
                      maxLines: 3,
                      decoration: InputDecoration(
                        labelText: 'Description',
                        labelStyle: AdminDesignSystem.getBodySmall(isDark),
                        prefixIcon: Icon(
                          Icons.description_outlined,
                          color: AdminDesignSystem.success,
                        ),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(AdminDesignSystem.radiusMD),
                        ),
                      ),
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return 'Description is required';
                        }
                        if (value.trim().length < 20) {
                          return 'Description must be at least 20 characters';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: AdminDesignSystem.spacingLG),
                    TextFormField(
                      controller: categoryController,
                      style: AdminDesignSystem.getBodyMedium(isDark),
                      decoration: InputDecoration(
                        labelText: 'Category',
                        labelStyle: AdminDesignSystem.getBodySmall(isDark),
                        prefixIcon: Icon(
                          Icons.category_outlined,
                          color: AdminDesignSystem.success,
                        ),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(AdminDesignSystem.radiusMD),
                        ),
                      ),
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return 'Category is required';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: AdminDesignSystem.spacingLG),
                    Row(
                      children: [
                        Expanded(
                          child: TextFormField(
                            controller: salaryController,
                            style: AdminDesignSystem.getBodyMedium(isDark),
                            keyboardType: TextInputType.number,
                            decoration: InputDecoration(
                              labelText: 'Average Salary',
                              labelStyle: AdminDesignSystem.getBodySmall(isDark),
                              prefixIcon: Icon(
                                Icons.attach_money,
                                color: AdminDesignSystem.success,
                              ),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(AdminDesignSystem.radiusMD),
                              ),
                            ),
                            validator: (value) {
                              if (value == null || value.trim().isEmpty) {
                                return 'Required';
                              }
                              if (double.tryParse(value) == null) {
                                return 'Invalid number';
                              }
                              return null;
                            },
                          ),
                        ),
                        const SizedBox(width: AdminDesignSystem.spacingMD),
                        Expanded(
                          child: TextFormField(
                            controller: durationController,
                            style: AdminDesignSystem.getBodyMedium(isDark),
                            keyboardType: TextInputType.number,
                            decoration: InputDecoration(
                              labelText: 'Duration (months)',
                              labelStyle: AdminDesignSystem.getBodySmall(isDark),
                              prefixIcon: Icon(
                                Icons.schedule,
                                color: AdminDesignSystem.success,
                              ),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(AdminDesignSystem.radiusMD),
                              ),
                            ),
                            validator: (value) {
                              if (value == null || value.trim().isEmpty) {
                                return 'Required';
                              }
                              if (int.tryParse(value) == null) {
                                return 'Invalid number';
                              }
                              return null;
                            },
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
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
                
                try {
                  final adminProvider = Provider.of<AdminProvider>(context, listen: false);
                  final success = await adminProvider.createCareer({
                    'title': titleController.text.trim(),
                    'description': descriptionController.text.trim(),
                    'category': categoryController.text.trim(),
                    'averageSalary': double.tryParse(salaryController.text) ?? 0.0,
                    'minimumLearningTimeMonths': int.tryParse(durationController.text) ?? 0,
                    'demandScore': _calculateDemandScore(),
                  });

                  if (!context.mounted) return;
                  
                  setDialogState(() => isLoading = false);
                  
                  if (success) {
                    Navigator.pop(context);
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          'Career created successfully!',
                          style: AdminDesignSystem.getBodyMedium(isDark),
                        ),
                        backgroundColor: AdminDesignSystem.success,
                        duration: const Duration(seconds: 3),
                      ),
                    );
                  } else {
                    ErrorDialog.show(
                      context,
                      title: 'Failed to Create Career',
                      error: adminProvider.error ?? 'Failed to create career',
                    );
                  }
                } catch (e) {
                  if (!context.mounted) return;
                  setDialogState(() => isLoading = false);
                  ErrorDialog.show(
                    context,
                    title: 'Error',
                    error: 'An unexpected error occurred: ${e.toString()}',
                  );
                }
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AdminDesignSystem.success,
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
                : const Text('Create Career'),
            ),
          ],
        ),
      ),
    );
  }
}
