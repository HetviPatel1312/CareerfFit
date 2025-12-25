import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../providers/admin_provider.dart';
import '../../design/admin_design_system.dart';

class UserManagementScreen extends StatefulWidget {
  const UserManagementScreen({super.key});

  @override
  State<UserManagementScreen> createState() => _UserManagementScreenState();
}

class _UserManagementScreenState extends State<UserManagementScreen> {
  String _searchQuery = '';
  String _sortOption = 'Newest First';
  int _currentPage = 0;
  static const int _itemsPerPage = 10;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<AdminProvider>(context, listen: false).fetchUsers();
    });
  }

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
      child: Column(
        children: [
          // Page Header
          Padding(
            padding: const EdgeInsets.all(AdminDesignSystem.spacing2XL), // 24px outer padding
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Search Bar and Sort Button in One Row
                Row(
                  children: [
                    // Search Bar - Takes available space
                    Expanded(
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: AdminDesignSystem.spacingLG),
                        decoration: AdminDesignSystem.getGlassCardDecoration(
                          isDark,
                          borderRadius: AdminDesignSystem.radiusMD,
                          elevated: true,
                        ),
                        child: TextField(
                          style: AdminDesignSystem.getBodyMedium(isDark),
                          decoration: InputDecoration(
                            hintText: 'Search users...',
                            hintStyle: AdminDesignSystem.getBodyMedium(isDark).copyWith(
                              color: isDark 
                                ? AdminDesignSystem.darkTextMuted 
                                : AdminDesignSystem.lightTextMuted,
                            ),
                            border: InputBorder.none,
                            prefixIcon: Icon(
                              Icons.search_rounded,
                              color: isDark 
                                ? AdminDesignSystem.neonBlue
                                : AdminDesignSystem.adminPrimary,
                            ),
                          ),
                          onChanged: (value) {
                            setState(() {
                              _searchQuery = value.toLowerCase();
                              _currentPage = 0; // Reset to first page on search
                            });
                          },
                        ),
                      ),
                    ),
                    
                    const SizedBox(width: AdminDesignSystem.spacingMD),
                    
                    // Sort Button
                    PopupMenuButton<String>(
                      initialValue: _sortOption,
                          onSelected: (String value) {
                            setState(() {
                              _sortOption = value;
                              _currentPage = 0; // Reset to first page on sort
                            });
                          },
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(AdminDesignSystem.radiusMD),
                      ),
                      itemBuilder: (BuildContext context) => <PopupMenuEntry<String>>[
                        PopupMenuItem<String>(
                          value: 'Newest First',
                          child: Row(
                            children: [
                              Icon(
                                Icons.arrow_downward_rounded,
                                size: 18,
                                color: isDark 
                                  ? AdminDesignSystem.neonBlue
                                  : AdminDesignSystem.adminPrimary,
                              ),
                              const SizedBox(width: AdminDesignSystem.spacingSM),
                              Text(
                                'Newest First',
                                style: AdminDesignSystem.getBodyMedium(isDark),
                              ),
                            ],
                          ),
                        ),
                        PopupMenuItem<String>(
                          value: 'Oldest First',
                          child: Row(
                            children: [
                              Icon(
                                Icons.arrow_upward_rounded,
                                size: 18,
                                color: isDark 
                                  ? AdminDesignSystem.neonBlue
                                  : AdminDesignSystem.adminPrimary,
                              ),
                              const SizedBox(width: AdminDesignSystem.spacingSM),
                              Text(
                                'Oldest First',
                                style: AdminDesignSystem.getBodyMedium(isDark),
                              ),
                            ],
                          ),
                        ),
                        PopupMenuItem<String>(
                          value: 'Alphabetical (A-Z)',
                          child: Row(
                            children: [
                              Icon(
                                Icons.sort_by_alpha_rounded,
                                size: 18,
                                color: isDark 
                                  ? AdminDesignSystem.neonBlue
                                  : AdminDesignSystem.adminPrimary,
                              ),
                              const SizedBox(width: AdminDesignSystem.spacingSM),
                              Text(
                                'Alphabetical (A-Z)',
                                style: AdminDesignSystem.getBodyMedium(isDark),
                              ),
                            ],
                          ),
                        ),
                      ],
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: AdminDesignSystem.spacingLG,
                          vertical: AdminDesignSystem.spacingMD,
                        ),
                        decoration: AdminDesignSystem.getGlassCardDecoration(
                          isDark,
                          borderRadius: AdminDesignSystem.radiusMD,
                          elevated: true,
                          glowColor: isDark ? AdminDesignSystem.neonBlue : null,
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.sort_rounded,
                              size: 20,
                              color: isDark 
                                ? AdminDesignSystem.neonBlue
                                : AdminDesignSystem.adminPrimary,
                            ),
                            const SizedBox(width: AdminDesignSystem.spacingSM),
                            Text(
                              _sortOption,
                              style: AdminDesignSystem.getBodyMedium(isDark),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),







          // Users List
          Expanded(
            child: Consumer<AdminProvider>(
              builder: (context, adminProvider, _) {
                if (adminProvider.isLoading && adminProvider.users.isEmpty) {
                  return Center(
                    child: CircularProgressIndicator(
                      color: AdminDesignSystem.adminPrimary,
                    ),
                  );
                }

                if (adminProvider.error != null && adminProvider.users.isEmpty) {
                  return Center(
                    child: Padding(
                      padding: const EdgeInsets.all(40.0),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.error_outline,
                            size: 64,
                            color: AdminDesignSystem.error,
                          ),
                          const SizedBox(height: 16),
                          Text(
                            'Error loading users',
                            style: AdminDesignSystem.getHeading3(isDark),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            adminProvider.error!,
                            textAlign: TextAlign.center,
                            style: AdminDesignSystem.getBodyMedium(isDark),
                          ),
                          const SizedBox(height: 24),
                          ElevatedButton(
                            onPressed: () {
                              adminProvider.clearError();
                              adminProvider.fetchUsers();
                            },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AdminDesignSystem.adminPrimary,
                            ),
                            child: const Text('Retry'),
                          ),
                        ],
                      ),
                    ),
                  );
                }

                if (adminProvider.users.isEmpty) {
                  return Center(
                    child: Text(
                      'No users found',
                      style: AdminDesignSystem.getBodyLarge(isDark),
                    ),
                  );
                }

                // Filter and Sort Users
                final users = adminProvider.users.where((user) {
                  // Filter out ADMINs
                  final role = (user['role'] ?? 'USER').toString();
                  if (role == 'ADMIN') return false;

                  // Search Filter
                  if (_searchQuery.isEmpty) return true;
                  final email = (user['email'] ?? '').toString().toLowerCase();
                  final firstName = (user['firstName'] ?? '').toString().toLowerCase();
                  final lastName = (user['lastName'] ?? '').toString().toLowerCase();
                  return email.contains(_searchQuery) ||
                      firstName.contains(_searchQuery) ||
                      lastName.contains(_searchQuery);
                }).toList();

                // Sort Users
                users.sort((a, b) {
                  switch (_sortOption) {
                    case 'Alphabetical (A-Z)':
                      final nameA = '${a['firstName'] ?? ''} ${a['lastName'] ?? ''}'.toLowerCase();
                      final nameB = '${b['firstName'] ?? ''} ${b['lastName'] ?? ''}'.toLowerCase();
                      return nameA.compareTo(nameB);
                    case 'Oldest First':
                      final dateA = DateTime.tryParse(a['createdAt'] ?? '') ?? DateTime.now();
                      final dateB = DateTime.tryParse(b['createdAt'] ?? '') ?? DateTime.now();
                      return dateA.compareTo(dateB);
                    case 'Newest First':
                    default:
                      final dateA = DateTime.tryParse(a['createdAt'] ?? '') ?? DateTime(2000);
                      final dateB = DateTime.tryParse(b['createdAt'] ?? '') ?? DateTime(2000);
                      return dateB.compareTo(dateA);
                  }
                });

                if (users.isEmpty) {
                  return Center(
                    child: Text(
                      'No users found matching filters',
                      style: AdminDesignSystem.getBodyLarge(isDark),
                    ),
                  );
                }

                // Pagination
                final totalPages = (users.length / _itemsPerPage).ceil();
                final startIndex = _currentPage * _itemsPerPage;
                final endIndex = (startIndex + _itemsPerPage).clamp(0, users.length);
                final paginatedUsers = users.sublist(startIndex, endIndex);

                return RefreshIndicator(
                  onRefresh: () => adminProvider.fetchUsers(),
                  child: ListView.builder(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AdminDesignSystem.spacing2XL,
                    ),
                    itemCount: paginatedUsers.length + (totalPages > 1 ? 1 : 0), // Add 1 for pagination
                    itemBuilder: (context, index) {
                      // Show pagination after last record
                      if (index == paginatedUsers.length) {
                        return _buildPaginationControls(isDark, totalPages, users.length);
                      }
                      final user = paginatedUsers[index];
                      return _buildUserCard(user, index, adminProvider);
                    },
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildUserCard(Map<String, dynamic> user, int index, AdminProvider adminProvider) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final firstName = user['firstName'] ?? '';
    final lastName = user['lastName'] ?? '';
    final email = user['email'] ?? '';
    final role = user['role'] ?? 'USER';
    final createdAt = user['createdAt'] ?? '';
    final initials = '${firstName.isNotEmpty ? firstName[0] : ''}${lastName.isNotEmpty ? lastName[0] : ''}'.toUpperCase();
    final roleColor = role == 'ADMIN' ? AdminDesignSystem.error : AdminDesignSystem.success;

    return Container(
      margin: const EdgeInsets.only(bottom: AdminDesignSystem.spacingLG),
      padding: const EdgeInsets.all(AdminDesignSystem.spacingLG),
      decoration: AdminDesignSystem.getGlassCardDecoration(
        isDark,
        borderRadius: AdminDesignSystem.radius2XL,
        elevated: true,
        glowColor: isDark ? AdminDesignSystem.neonBlue : null,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              // Avatar
              Container(
                width: 56,
                height: 56,
                decoration: BoxDecoration(
                  gradient: AdminDesignSystem.neonBlueGradient(),
                  shape: BoxShape.circle,
                  boxShadow: isDark
                    ? AdminDesignSystem.getNeonGlow(AdminDesignSystem.neonBlue, isDark)
                    : AdminDesignSystem.getShadow(isDark),
                ),
                child: Center(
                  child: Text(
                    initials.isEmpty ? 'U' : initials,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              
              // User Info
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '$firstName $lastName',
                      style: AdminDesignSystem.getBodyLarge(isDark).copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      email,
                      style: AdminDesignSystem.getBodySmall(isDark),
                    ),
                  ],
                ),
              ),

              // Role Badge
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: AdminDesignSystem.spacingMD,
                  vertical: AdminDesignSystem.spacingXS,
                ),
                decoration: BoxDecoration(
                  color: roleColor.withValues(alpha: isDark ? 0.2 : 0.1),
                  borderRadius: BorderRadius.circular(AdminDesignSystem.radiusPill),
                  border: Border.all(
                    color: roleColor.withValues(alpha: 0.5),
                    width: 1,
                  ),
                  boxShadow: isDark
                    ? AdminDesignSystem.getNeonGlow(roleColor, isDark)
                    : null,
                ),
                child: Text(
                  role,
                  style: AdminDesignSystem.getLabel(isDark).copyWith(
                    color: roleColor,
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          
          const SizedBox(height: 12),
          
          // Created Date
          Row(
            children: [
              Icon(
                Icons.calendar_today_rounded,
                size: 14,
                color: isDark
                  ? AdminDesignSystem.darkTextTertiary
                  : AdminDesignSystem.lightTextTertiary,
              ),
              const SizedBox(width: 6),
              Text(
                'Joined: ${_formatDate(createdAt)}',
                style: AdminDesignSystem.getBodySmall(isDark),
              ),
            ],
          ),

          const SizedBox(height: AdminDesignSystem.spacingLG),

          // Actions
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              Material(
                color: Colors.transparent,
                child: InkWell(
                  onTap: () => _showEditUserDialog(user, adminProvider),
                  borderRadius: BorderRadius.circular(AdminDesignSystem.radiusMD),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AdminDesignSystem.spacingMD,
                      vertical: AdminDesignSystem.spacingSM,
                    ),
                    decoration: BoxDecoration(
                      color: AdminDesignSystem.adminPrimary.withValues(alpha: isDark ? 0.3 : 0.15),
                      borderRadius: BorderRadius.circular(AdminDesignSystem.radiusMD),
                      border: Border.all(
                        color: AdminDesignSystem.adminPrimary.withValues(alpha: isDark ? 0.8 : 0.6),
                        width: 1.5,
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.edit_rounded,
                          size: 16,
                          color: AdminDesignSystem.adminPrimary,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          'Edit',
                          style: AdminDesignSystem.getBodySmall(isDark).copyWith(
                            color: AdminDesignSystem.adminPrimary,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(width: AdminDesignSystem.spacingSM),
              Material(
                color: Colors.transparent,
                child: InkWell(
                  onTap: () => _confirmDeleteUser(user, adminProvider),
                  borderRadius: BorderRadius.circular(AdminDesignSystem.radiusMD),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AdminDesignSystem.spacingMD,
                      vertical: AdminDesignSystem.spacingSM,
                    ),
                    decoration: BoxDecoration(
                      color: AdminDesignSystem.error.withValues(alpha: isDark ? 0.3 : 0.15),
                      borderRadius: BorderRadius.circular(AdminDesignSystem.radiusMD),
                      border: Border.all(
                        color: AdminDesignSystem.error.withValues(alpha: isDark ? 0.8 : 0.6),
                        width: 1.5,
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.delete_rounded,
                          size: 16,
                          color: AdminDesignSystem.error,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          'Delete',
                          style: AdminDesignSystem.getBodySmall(isDark).copyWith(
                            color: AdminDesignSystem.error,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    ).animate().fadeIn(delay: (index * 100).ms).slideX(begin: 0.2, end: 0);
  }

  String _formatDate(String dateStr) {
    try {
      final date = DateTime.parse(dateStr);
      return '${date.day}/${date.month}/${date.year}';
    } catch (e) {
      return 'N/A';
    }
  }

  void _showEditUserDialog(Map<String, dynamic> user, AdminProvider adminProvider) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final firstNameController = TextEditingController(text: user['firstName']);
    final lastNameController = TextEditingController(text: user['lastName']);
    final emailController = TextEditingController(text: user['email']);

    showDialog(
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
              Icons.edit_rounded,
              color: AdminDesignSystem.adminPrimary,
              size: 24,
            ),
            const SizedBox(width: AdminDesignSystem.spacingMD),
            Text(
              'Edit User',
              style: AdminDesignSystem.getHeading2(isDark),
            ),
          ],
        ),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: firstNameController,
                style: AdminDesignSystem.getBodyMedium(isDark),
                decoration: InputDecoration(
                  labelText: 'First Name',
                  labelStyle: AdminDesignSystem.getBodySmall(isDark),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(AdminDesignSystem.radiusMD),
                    borderSide: BorderSide(
                      color: isDark 
                        ? AdminDesignSystem.darkBorder 
                        : AdminDesignSystem.lightBorder,
                    ),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(AdminDesignSystem.radiusMD),
                    borderSide: BorderSide(
                      color: AdminDesignSystem.adminPrimary,
                      width: 2,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: lastNameController,
                style: AdminDesignSystem.getBodyMedium(isDark),
                decoration: InputDecoration(
                  labelText: 'Last Name',
                  labelStyle: AdminDesignSystem.getBodySmall(isDark),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(AdminDesignSystem.radiusMD),
                    borderSide: BorderSide(
                      color: isDark 
                        ? AdminDesignSystem.darkBorder 
                        : AdminDesignSystem.lightBorder,
                    ),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(AdminDesignSystem.radiusMD),
                    borderSide: BorderSide(
                      color: AdminDesignSystem.adminPrimary,
                      width: 2,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: emailController,
                style: AdminDesignSystem.getBodyMedium(isDark),
                decoration: InputDecoration(
                  labelText: 'Email',
                  labelStyle: AdminDesignSystem.getBodySmall(isDark),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(AdminDesignSystem.radiusMD),
                    borderSide: BorderSide(
                      color: isDark 
                        ? AdminDesignSystem.darkBorder 
                        : AdminDesignSystem.lightBorder,
                    ),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(AdminDesignSystem.radiusMD),
                    borderSide: BorderSide(
                      color: AdminDesignSystem.adminPrimary,
                      width: 2,
                    ),
                  ),
                ),
              ),
            ],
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
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          ElevatedButton(
            onPressed: () async {
              final success = await adminProvider.updateUser(
                user['id'],
                {
                  'firstName': firstNameController.text,
                  'lastName': lastNameController.text,
                  'email': emailController.text,
                },
              );
              if (context.mounted) {
                Navigator.pop(context);
                if (success) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        'User updated successfully',
                        style: AdminDesignSystem.getBodyMedium(isDark),
                      ),
                      backgroundColor: AdminDesignSystem.success,
                    ),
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
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }

  void _confirmDeleteUser(Map<String, dynamic> user, AdminProvider adminProvider) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    
    showDialog(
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
              Icons.delete_rounded,
              color: AdminDesignSystem.error,
              size: 24,
            ),
            const SizedBox(width: AdminDesignSystem.spacingMD),
            Text(
              'Delete User',
              style: AdminDesignSystem.getHeading2(isDark),
            ),
          ],
        ),
        content: Text(
          'Are you sure you want to delete ${user['firstName']} ${user['lastName']}? This action cannot be undone.',
          style: AdminDesignSystem.getBodyMedium(isDark),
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
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          ElevatedButton(
            onPressed: () async {
              final success = await adminProvider.deleteUser(user['id']);
              if (context.mounted) {
                Navigator.pop(context);
                if (success) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        'User deleted successfully',
                        style: AdminDesignSystem.getBodyMedium(isDark),
                      ),
                      backgroundColor: AdminDesignSystem.success,
                    ),
                  );
                }
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AdminDesignSystem.error,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(AdminDesignSystem.radiusMD),
              ),
            ),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }

  Widget _buildPaginationControls(bool isDark, int totalPages, int totalItems) {
    // Show max 7 page numbers to prevent overflow
    const int maxVisiblePages = 7;
    int startPage = 0;
    int endPage = totalPages;

    if (totalPages > maxVisiblePages) {
      if (_currentPage < maxVisiblePages ~/ 2) {
        startPage = 0;
        endPage = maxVisiblePages;
      } else if (_currentPage > totalPages - (maxVisiblePages ~/ 2) - 1) {
        startPage = totalPages - maxVisiblePages;
        endPage = totalPages;
      } else {
        startPage = _currentPage - (maxVisiblePages ~/ 2);
        endPage = _currentPage + (maxVisiblePages ~/ 2) + 1;
      }
    }

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AdminDesignSystem.spacing2XL,
        vertical: AdminDesignSystem.spacingLG,
      ),
      margin: const EdgeInsets.only(top: AdminDesignSystem.spacingLG),
      decoration: BoxDecoration(
        color: isDark
          ? AdminDesignSystem.darkSurface
          : AdminDesignSystem.lightSurface,
        border: Border(
          top: BorderSide(
            color: isDark
              ? AdminDesignSystem.darkBorder
              : AdminDesignSystem.lightBorder,
            width: 1,
          ),
        ),
      ),
      child: Center(
        child: SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              IconButton(
                onPressed: _currentPage > 0
                  ? () => setState(() => _currentPage--)
                  : null,
                icon: Icon(
                  Icons.chevron_left_rounded,
                  color: _currentPage > 0
                    ? (isDark ? AdminDesignSystem.neonBlue : AdminDesignSystem.adminPrimary)
                    : (isDark ? AdminDesignSystem.darkTextMuted : AdminDesignSystem.lightTextMuted),
                ),
              ),
              if (startPage > 0) ...[
                InkWell(
                  onTap: () => setState(() => _currentPage = 0),
                  borderRadius: BorderRadius.circular(AdminDesignSystem.radiusSM),
                  child: Container(
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(AdminDesignSystem.radiusSM),
                      border: Border.all(
                        color: isDark ? AdminDesignSystem.darkBorder : AdminDesignSystem.lightBorder,
                        width: 1,
                      ),
                    ),
                    child: Center(
                      child: Text(
                        '1',
                        style: AdminDesignSystem.getBodySmall(isDark),
                      ),
                    ),
                  ),
                ),
                if (startPage > 1)
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    child: Text(
                      '...',
                      style: AdminDesignSystem.getBodySmall(isDark),
                    ),
                  ),
              ],
              ...List.generate(endPage - startPage, (index) {
                final pageIndex = startPage + index;
                return Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: InkWell(
                    onTap: () => setState(() => _currentPage = pageIndex),
                    borderRadius: BorderRadius.circular(AdminDesignSystem.radiusSM),
                    child: Container(
                      width: 36,
                      height: 36,
                      decoration: BoxDecoration(
                        color: _currentPage == pageIndex
                          ? (isDark ? AdminDesignSystem.neonBlue : AdminDesignSystem.adminPrimary)
                          : Colors.transparent,
                        borderRadius: BorderRadius.circular(AdminDesignSystem.radiusSM),
                        border: Border.all(
                          color: _currentPage == pageIndex
                            ? (isDark ? AdminDesignSystem.neonBlue : AdminDesignSystem.adminPrimary)
                            : (isDark ? AdminDesignSystem.darkBorder : AdminDesignSystem.lightBorder),
                          width: 1,
                        ),
                      ),
                      child: Center(
                        child: Text(
                          '${pageIndex + 1}',
                          style: AdminDesignSystem.getBodySmall(isDark).copyWith(
                            color: _currentPage == pageIndex
                              ? Colors.white
                              : (isDark ? AdminDesignSystem.darkTextPrimary : AdminDesignSystem.lightTextPrimary),
                            fontWeight: _currentPage == pageIndex ? FontWeight.w600 : FontWeight.normal,
                          ),
                        ),
                      ),
                    ),
                  ),
                );
              }),
              if (endPage < totalPages) ...[
                if (endPage < totalPages - 1)
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    child: Text(
                      '...',
                      style: AdminDesignSystem.getBodySmall(isDark),
                    ),
                  ),
                InkWell(
                  onTap: () => setState(() => _currentPage = totalPages - 1),
                  borderRadius: BorderRadius.circular(AdminDesignSystem.radiusSM),
                  child: Container(
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(AdminDesignSystem.radiusSM),
                      border: Border.all(
                        color: isDark ? AdminDesignSystem.darkBorder : AdminDesignSystem.lightBorder,
                        width: 1,
                      ),
                    ),
                    child: Center(
                      child: Text(
                        '$totalPages',
                        style: AdminDesignSystem.getBodySmall(isDark),
                      ),
                    ),
                  ),
                ),
              ],
              IconButton(
                onPressed: _currentPage < totalPages - 1
                  ? () => setState(() => _currentPage++)
                  : null,
                icon: Icon(
                  Icons.chevron_right_rounded,
                  color: _currentPage < totalPages - 1
                    ? (isDark ? AdminDesignSystem.neonBlue : AdminDesignSystem.adminPrimary)
                    : (isDark ? AdminDesignSystem.darkTextMuted : AdminDesignSystem.lightTextMuted),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
