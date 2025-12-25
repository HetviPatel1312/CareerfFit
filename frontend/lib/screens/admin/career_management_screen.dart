import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../providers/admin_provider.dart';
import '../../design/admin_design_system.dart';
import '../../widgets/error_dialog.dart';

class CareerManagementScreen extends StatefulWidget {
  const CareerManagementScreen({super.key});

  @override
  State<CareerManagementScreen> createState() => _CareerManagementScreenState();
}

class _CareerManagementScreenState extends State<CareerManagementScreen> {
  String _searchQuery = '';
  String _selectedCategory = 'All';
  int _currentPage = 0;
  static const int _itemsPerPage = 10;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<AdminProvider>(context, listen: false).fetchCareers();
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
                // Search Bar with Add Button
                Row(
                  children: [
                    Expanded(
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: AdminDesignSystem.spacingLG),
                        decoration: AdminDesignSystem.getCardDecoration(
                          isDark,
                          borderRadius: AdminDesignSystem.radiusMD,
                        ),
                        child: TextField(
                          style: AdminDesignSystem.getBodyMedium(isDark),
                          decoration: InputDecoration(
                            hintText: 'Search careers...',
                            hintStyle: AdminDesignSystem.getBodyMedium(isDark).copyWith(
                              color: isDark 
                                ? AdminDesignSystem.darkTextMuted 
                                : AdminDesignSystem.lightTextMuted,
                            ),
                            border: InputBorder.none,
                            icon: Icon(
                              Icons.search_rounded,
                              color: isDark 
                                ? AdminDesignSystem.darkTextTertiary 
                                : AdminDesignSystem.lightTextTertiary,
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
                    Material(
                      color: Colors.transparent,
                      child: InkWell(
                        onTap: () => _showAddCareerDialog(context),
                        borderRadius: BorderRadius.circular(AdminDesignSystem.radiusMD),
                        child: Container(
                          width: 48,
                          height: 48,
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              colors: [
                                AdminDesignSystem.success,
                                AdminDesignSystem.successDark,
                              ],
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                            ),
                            borderRadius: BorderRadius.circular(AdminDesignSystem.radiusMD),
                            boxShadow: [
                              BoxShadow(
                                color: AdminDesignSystem.success.withValues(alpha: 0.3),
                                blurRadius: 8,
                                offset: const Offset(0, 2),
                              ),
                            ],
                          ),
                          child: const Icon(
                            Icons.add_rounded,
                            color: Colors.white,
                            size: 24,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: AdminDesignSystem.spacingLG),

                // Category Filter
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      _buildCategoryChip('All', isDark),
                      _buildCategoryChip('Technology', isDark),
                      _buildCategoryChip('Healthcare', isDark),
                      _buildCategoryChip('Business', isDark),
                      _buildCategoryChip('Creative', isDark),
                    ],
                  ),
                ),
              ],
            ),
          ),

          // Careers List
          Expanded(
            child: Consumer<AdminProvider>(
              builder: (context, adminProvider, _) {
                if (adminProvider.isLoading && adminProvider.careers.isEmpty) {
                  return Center(
                    child: CircularProgressIndicator(
                      color: AdminDesignSystem.adminPrimary,
                    ),
                  );
                }

                if (adminProvider.error != null && adminProvider.careers.isEmpty) {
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
                          const SizedBox(height: AdminDesignSystem.spacingLG),
                          Text(
                            'Error loading careers',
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
                              adminProvider.fetchCareers();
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

                if (adminProvider.careers.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.work_off_rounded,
                          size: 64,
                          color: isDark
                            ? AdminDesignSystem.darkTextTertiary
                            : AdminDesignSystem.lightTextTertiary,
                        ),
                        const SizedBox(height: AdminDesignSystem.spacingLG),
                        Text(
                          'No careers found',
                          style: AdminDesignSystem.getBodyLarge(isDark),
                        ),
                      ],
                    ),
                  );
                }

                final filteredCareers = adminProvider.careers.where((career) {
                  final matchesSearch = _searchQuery.isEmpty ||
                      (career['title'] ?? '').toString().toLowerCase().contains(_searchQuery) ||
                      (career['description'] ?? '').toString().toLowerCase().contains(_searchQuery);
                  
                  final matchesCategory = _selectedCategory == 'All' ||
                      (career['category'] ?? '') == _selectedCategory;

                  return matchesSearch && matchesCategory;
                }).toList();

                // Pagination
                final totalPages = (filteredCareers.length / _itemsPerPage).ceil();
                final startIndex = _currentPage * _itemsPerPage;
                final endIndex = (startIndex + _itemsPerPage).clamp(0, filteredCareers.length);
                final paginatedCareers = filteredCareers.sublist(startIndex, endIndex);

                return RefreshIndicator(
                  onRefresh: () => adminProvider.fetchCareers(),
                  child: ListView.builder(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AdminDesignSystem.spacing2XL,
                    ),
                    itemCount: paginatedCareers.length + (totalPages > 1 ? 1 : 0), // Add 1 for pagination
                    itemBuilder: (context, index) {
                      // Show pagination after last record
                      if (index == paginatedCareers.length) {
                        return _buildPaginationControls(isDark, totalPages, filteredCareers.length);
                      }
                      final career = paginatedCareers[index];
                      return _buildCareerCard(career, index, adminProvider);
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

  Widget _buildCategoryChip(String category, bool isDark) {
    final isSelected = _selectedCategory == category;
    return Padding(
      padding: const EdgeInsets.only(right: AdminDesignSystem.spacingSM),
      child: InkWell(
        onTap: () {
          setState(() {
            _selectedCategory = category;
            _currentPage = 0; // Reset to first page on category change
          });
        },
        child: Container(
          padding: const EdgeInsets.symmetric(
            horizontal: AdminDesignSystem.spacingLG,
            vertical: AdminDesignSystem.spacingSM,
          ),
          decoration: BoxDecoration(
            color: isSelected
                ? AdminDesignSystem.success.withValues(alpha: isDark ? 0.3 : 0.2)
                : (isDark
                    ? AdminDesignSystem.darkSurfaceElevated
                    : AdminDesignSystem.lightSurface),
            borderRadius: BorderRadius.circular(AdminDesignSystem.radiusPill),
            border: Border.all(
              color: isSelected
                  ? AdminDesignSystem.success
                  : (isDark
                      ? AdminDesignSystem.darkBorder
                      : AdminDesignSystem.lightBorder),
              width: isSelected ? 1.5 : 1,
            ),
            boxShadow: isSelected && isDark
              ? AdminDesignSystem.getNeonGlow(AdminDesignSystem.success, isDark)
              : null,
          ),
          child: Text(
            category,
            style: AdminDesignSystem.getBodySmall(isDark).copyWith(
              color: isSelected
                  ? AdminDesignSystem.success
                  : (isDark
                      ? AdminDesignSystem.darkTextPrimary
                      : AdminDesignSystem.lightTextPrimary),
              fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildCareerCard(Map<String, dynamic> career, int index, AdminProvider adminProvider) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final title = career['title'] ?? '';
    final description = career['description'] ?? '';
    final category = career['category'] ?? '';
    final salary = career['averageSalary'] ?? 0;
    final duration = career['minimumLearningTimeMonths'] ?? 0;

    return Container(
      margin: const EdgeInsets.only(bottom: AdminDesignSystem.spacingLG),
      padding: const EdgeInsets.all(AdminDesignSystem.spacingLG),
      decoration: AdminDesignSystem.getGlassCardDecoration(
        isDark,
        borderRadius: AdminDesignSystem.radius2XL,
        elevated: true,
        glowColor: isDark ? AdminDesignSystem.neonGreen : null,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 56,
                height: 56,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  gradient: AdminDesignSystem.neonGreenGradient(),
                  borderRadius: BorderRadius.circular(AdminDesignSystem.radiusMD),
                  boxShadow: isDark
                    ? AdminDesignSystem.getNeonGlow(AdminDesignSystem.neonGreen, isDark)
                    : AdminDesignSystem.getShadow(isDark),
                ),
                child: const Icon(
                  Icons.work_rounded,
                  color: Colors.white,
                  size: 28,
                ),
              ),
              const SizedBox(width: 12),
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
                    const SizedBox(height: 4),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AdminDesignSystem.spacingSM,
                        vertical: AdminDesignSystem.spacingXS,
                      ),
                      decoration: BoxDecoration(
                        color: AdminDesignSystem.success.withValues(alpha: isDark ? 0.2 : 0.1),
                        borderRadius: BorderRadius.circular(AdminDesignSystem.radiusSM),
                        border: Border.all(
                          color: AdminDesignSystem.success.withValues(alpha: 0.5),
                          width: 1,
                        ),
                      ),
                      child: Text(
                        category,
                        style: AdminDesignSystem.getLabel(isDark).copyWith(
                          color: AdminDesignSystem.success,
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

          const SizedBox(height: AdminDesignSystem.spacingLG),

          Text(
            description,
            style: AdminDesignSystem.getBodyMedium(isDark),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),

          const SizedBox(height: AdminDesignSystem.spacingLG),

          Row(
            children: [
              Icon(
                Icons.attach_money_rounded,
                size: 16,
                color: isDark
                  ? AdminDesignSystem.darkTextTertiary
                  : AdminDesignSystem.lightTextTertiary,
              ),
              const SizedBox(width: 4),
              Text(
                '\$${salary.toStringAsFixed(0)}/year',
                style: AdminDesignSystem.getBodySmall(isDark),
              ),
              const SizedBox(width: AdminDesignSystem.spacingLG),
              Icon(
                Icons.schedule_rounded,
                size: 16,
                color: isDark
                  ? AdminDesignSystem.darkTextTertiary
                  : AdminDesignSystem.lightTextTertiary,
              ),
              const SizedBox(width: 4),
              Text(
                '$duration months',
                style: AdminDesignSystem.getBodySmall(isDark),
              ),
            ],
          ),

          const SizedBox(height: AdminDesignSystem.spacingLG),

          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              Material(
                color: Colors.transparent,
                child: InkWell(
                  onTap: () => _showEditCareerDialog(career, adminProvider),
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
                  onTap: () => _confirmDeleteCareer(career, adminProvider),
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

  void _showEditCareerDialog(Map<String, dynamic> career, AdminProvider adminProvider) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final titleController = TextEditingController(text: career['title']?.toString() ?? '');
    final descriptionController = TextEditingController(text: career['description']?.toString() ?? '');
    final categoryController = TextEditingController(text: career['category']?.toString() ?? '');
    final salaryController = TextEditingController(text: career['averageSalary']?.toString() ?? '');
    final durationController = TextEditingController(text: career['minimumLearningTimeMonths']?.toString() ?? '');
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
                Icons.edit_rounded,
                color: AdminDesignSystem.adminPrimary,
                size: 24,
              ),
              const SizedBox(width: AdminDesignSystem.spacingMD),
              Text(
                'Edit Career',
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
                          color: AdminDesignSystem.adminPrimary,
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
                          color: AdminDesignSystem.adminPrimary,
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
                          color: AdminDesignSystem.adminPrimary,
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
                                color: AdminDesignSystem.adminPrimary,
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
                                color: AdminDesignSystem.adminPrimary,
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
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            ElevatedButton(
              onPressed: isLoading ? null : () async {
                if (!formKey.currentState!.validate()) return;

                setDialogState(() => isLoading = true);
                
                try {
                  final success = await adminProvider.updateCareer(
                    career['id'],
                    {
                      'title': titleController.text.trim(),
                      'description': descriptionController.text.trim(),
                      'category': categoryController.text.trim(),
                      'averageSalary': double.tryParse(salaryController.text),
                      'minimumLearningTimeMonths': int.tryParse(durationController.text),
                    },
                  );
                  
                  if (!context.mounted) return;
                  
                  setDialogState(() => isLoading = false);
                  
                  if (success) {
                    Navigator.pop(context);
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          'Career updated successfully',
                          style: AdminDesignSystem.getBodyMedium(isDark),
                        ),
                        backgroundColor: AdminDesignSystem.success,
                        duration: const Duration(seconds: 3),
                      ),
                    );
                  } else {
                    ErrorDialog.show(
                      context,
                      title: 'Failed to Update Career',
                      error: adminProvider.error ?? 'Failed to update career',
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

  void _confirmDeleteCareer(Map<String, dynamic> career, AdminProvider adminProvider) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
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
                Icons.delete_rounded,
                color: AdminDesignSystem.error,
                size: 24,
              ),
              const SizedBox(width: AdminDesignSystem.spacingMD),
              Text(
                'Delete Career',
                style: AdminDesignSystem.getHeading2(isDark),
              ),
            ],
          ),
          content: Text(
            'Are you sure you want to delete "${career['title']}"? This action cannot be undone.',
            style: AdminDesignSystem.getBodyMedium(isDark),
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
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            ElevatedButton(
              onPressed: isLoading ? null : () async {
                setDialogState(() => isLoading = true);
                
                try {
                  final success = await adminProvider.deleteCareer(career['id']);
                  
                  if (!context.mounted) return;
                  
                  setDialogState(() => isLoading = false);
                  
                  if (success) {
                    Navigator.pop(context);
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          'Career deleted successfully',
                          style: AdminDesignSystem.getBodyMedium(isDark),
                        ),
                        backgroundColor: AdminDesignSystem.success,
                        duration: const Duration(seconds: 3),
                      ),
                    );
                  } else {
                    ErrorDialog.show(
                      context,
                      title: 'Failed to Delete Career',
                      error: adminProvider.error ?? 'Failed to delete career',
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
                backgroundColor: AdminDesignSystem.error,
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
                : const Text('Delete'),
            ),
          ],
        ),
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
                    ? (isDark ? AdminDesignSystem.neonGreen : AdminDesignSystem.success)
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
                          ? (isDark ? AdminDesignSystem.neonGreen : AdminDesignSystem.success)
                          : Colors.transparent,
                        borderRadius: BorderRadius.circular(AdminDesignSystem.radiusSM),
                        border: Border.all(
                          color: _currentPage == pageIndex
                            ? (isDark ? AdminDesignSystem.neonGreen : AdminDesignSystem.success)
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
                    ? (isDark ? AdminDesignSystem.neonGreen : AdminDesignSystem.success)
                    : (isDark ? AdminDesignSystem.darkTextMuted : AdminDesignSystem.lightTextMuted),
                ),
              ),
            ],
          ),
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

    int calculateDemandScore() {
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
                  fontWeight: FontWeight.w600,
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
                    'demandScore': calculateDemandScore(),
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
