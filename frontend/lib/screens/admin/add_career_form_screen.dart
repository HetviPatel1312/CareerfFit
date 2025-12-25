import 'dart:math';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import '../../providers/admin_provider.dart';
import '../../design/admin_design_system.dart';
import '../../widgets/error_dialog.dart';

class AddCareerFormScreen extends StatefulWidget {
  const AddCareerFormScreen({super.key});

  @override
  State<AddCareerFormScreen> createState() => _AddCareerFormScreenState();
}

class _AddCareerFormScreenState extends State<AddCareerFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _categoryController = TextEditingController();
  final _salaryController = TextEditingController();
  final _durationController = TextEditingController();

  
  bool _isLoading = false;

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    _categoryController.dispose();
    _salaryController.dispose();
    _durationController.dispose();
    super.dispose();
  }

  int _calculateDemandScore() {
    final salary = double.tryParse(_salaryController.text) ?? 0.0;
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
    
    // Add randomness
    final randomFactor = Random().nextInt(6); // 0-5
    return (baseScore + randomFactor).clamp(60, 99);
  }

  Future<void> _submitForm() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() => _isLoading = true);

    try {
      final adminProvider = Provider.of<AdminProvider>(context, listen: false);
      final success = await adminProvider.createCareer({
        'title': _titleController.text.trim(),
        'description': _descriptionController.text.trim(),
        'category': _categoryController.text.trim(),
        'averageSalary': double.tryParse(_salaryController.text) ?? 0.0,
        'minimumLearningTimeMonths': int.tryParse(_durationController.text) ?? 0,
        'demandScore': _calculateDemandScore(),
      });

      if (mounted) {
        setState(() => _isLoading = false);
        
        if (success) {
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: const Text('Career created successfully'),
                backgroundColor: AdminDesignSystem.success,
                behavior: SnackBarBehavior.floating,
              ),
            );
            context.pop();
          }
        } else {
          ErrorDialog.show(
            context,
            error: adminProvider.error ?? 'Failed to create career',
            title: 'Error',
          );
        }
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isLoading = false);
        ErrorDialog.show(
          context,
          error: e.toString(),
          title: 'Error',
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      color: isDark 
        ? AdminDesignSystem.darkBackground 
        : AdminDesignSystem.lightBackground,
      child: Column(
        children: [
          // Page Header
          Padding(
            padding: const EdgeInsets.all(AdminDesignSystem.spacing2XL), // 24px outer padding
            child: Row(
              children: [
                IconButton(
                  icon: Icon(
                    Icons.arrow_back_rounded,
                    color: isDark 
                      ? AdminDesignSystem.darkTextPrimary 
                      : AdminDesignSystem.lightTextPrimary,
                  ),
                  onPressed: () {
                    if (Navigator.of(context).canPop()) {
                      Navigator.of(context).pop();
                    } else {
                      context.go('/admin-dashboard');
                    }
                  },
                ),
                const SizedBox(width: AdminDesignSystem.spacingSM),
                Expanded(
                  child: Text(
                    'Add Career Role',
                    style: AdminDesignSystem.getHeading2(isDark),
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: SafeArea(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(AdminDesignSystem.spacing2XL),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                // Title Field
                _buildTextField(
                  controller: _titleController,
                  label: 'Career Title',
                  hint: 'e.g., Software Engineer',
                  icon: Icons.work_outline,
                  isDark: isDark,
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Please enter a career title';
                    }
                    return null;
                  },
                ),
                
                const SizedBox(height: AdminDesignSystem.spacing2XL),
                
                // Description Field
                _buildTextField(
                  controller: _descriptionController,
                  label: 'Description',
                  hint: 'Enter a detailed description of the career',
                  icon: Icons.description_outlined,
                  isDark: isDark,
                  maxLines: 4,
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Please enter a description';
                    }
                    if (value.trim().length < 20) {
                      return 'Description must be at least 20 characters';
                    }
                    return null;
                  },
                ),
                
                const SizedBox(height: AdminDesignSystem.spacing2XL),
                
                // Category Field
                _buildTextField(
                  controller: _categoryController,
                  label: 'Category',
                  hint: 'e.g., Technology, Healthcare, Finance',
                  icon: Icons.category_outlined,
                  isDark: isDark,
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Please enter a category';
                    }
                    return null;
                  },
                ),
                
                const SizedBox(height: AdminDesignSystem.spacing2XL),
                
                // Salary and Duration Row
                Row(
                  children: [
                    Expanded(
                      child: _buildTextField(
                        controller: _salaryController,
                        label: 'Average Salary',
                        hint: '0.00',
                        icon: Icons.attach_money,
                        isDark: isDark,
                        keyboardType: TextInputType.number,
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
                    const SizedBox(width: AdminDesignSystem.spacingLG),
                    Expanded(
                      child: _buildTextField(
                        controller: _durationController,
                        label: 'Duration (months)',
                        hint: '0',
                        icon: Icons.schedule,
                        isDark: isDark,
                        keyboardType: TextInputType.number,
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
                

                
                const SizedBox(height: AdminDesignSystem.spacing3XL),
                
                // Submit Button
                ElevatedButton(
                  onPressed: _isLoading ? null : _submitForm,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AdminDesignSystem.adminPrimary,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(
                      vertical: AdminDesignSystem.spacingLG,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(AdminDesignSystem.radiusMD),
                    ),
                    elevation: 0,
                  ),
                  child: _isLoading
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                        ),
                      )
                    : Text(
                        'Create Career',
                        style: AdminDesignSystem.getBodyLarge(false).copyWith(
                          color: Colors.white,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required String hint,
    required IconData icon,
    required bool isDark,
    int maxLines = 1,
    TextInputType? keyboardType,
    String? Function(String?)? validator,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(
              icon,
              size: 18,
              color: isDark 
                ? AdminDesignSystem.darkTextTertiary 
                : AdminDesignSystem.lightTextTertiary,
            ),
            const SizedBox(width: AdminDesignSystem.spacingSM),
            Text(
              label,
              style: AdminDesignSystem.getLabel(isDark).copyWith(
                fontSize: 12,
              ),
            ),
          ],
        ),
        const SizedBox(height: AdminDesignSystem.spacingSM),
        TextFormField(
          controller: controller,
          maxLines: maxLines,
          keyboardType: keyboardType,
          validator: validator,
          style: AdminDesignSystem.getBodyMedium(isDark),
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: AdminDesignSystem.getBodyMedium(isDark).copyWith(
              color: isDark 
                ? AdminDesignSystem.darkTextMuted 
                : AdminDesignSystem.lightTextMuted,
            ),
            filled: true,
            fillColor: isDark 
              ? AdminDesignSystem.darkSurfaceElevated 
              : AdminDesignSystem.lightSurface,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(AdminDesignSystem.radiusMD),
              borderSide: BorderSide(
                color: isDark 
                  ? AdminDesignSystem.darkBorder 
                  : AdminDesignSystem.lightBorder,
              ),
            ),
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
              borderSide: const BorderSide(
                color: AdminDesignSystem.adminPrimary,
                width: 2,
              ),
            ),
            errorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(AdminDesignSystem.radiusMD),
              borderSide: const BorderSide(
                color: AdminDesignSystem.error,
              ),
            ),
            focusedErrorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(AdminDesignSystem.radiusMD),
              borderSide: const BorderSide(
                color: AdminDesignSystem.error,
                width: 2,
              ),
            ),
            contentPadding: const EdgeInsets.symmetric(
              horizontal: AdminDesignSystem.spacingLG,
              vertical: AdminDesignSystem.spacingLG,
            ),
          ),
        ),
      ],
    );
  }
}

