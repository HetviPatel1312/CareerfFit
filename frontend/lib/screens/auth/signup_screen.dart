// ignore_for_file: deprecated_member_use

import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:career_pathway/utils/app_fonts.dart';
import '../../providers/auth_provider.dart';
import '../../providers/theme_provider.dart';
import '../../widgets/premium_background.dart';
import '../../widgets/help_bottom_sheet.dart';
import '../../widgets/error_dialog.dart';

class SignupScreen extends StatefulWidget {
  const SignupScreen({super.key});

  @override
  State<SignupScreen> createState() => _SignupScreenState();
}

class _SignupScreenState extends State<SignupScreen> {
  final _formKey = GlobalKey<FormState>();
  final _firstNameController = TextEditingController();
  final _lastNameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  bool _obscurePassword = true;
  bool _obscureConfirmPassword = true;
  bool _agreeToTerms = false;

  @override
  void dispose() {
    _firstNameController.dispose();
    _lastNameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  void _showHelp(bool isDark) {
    HelpBottomSheet.show(
      context,
      title: 'Registration Guide',
      isDark: isDark,
      sections: [
        const HelpSection(
          heading: 'Getting Started',
          body: 'Create your CareerFit account to unlock personalized career insights.',
          icon: Icons.start_rounded,
        ),
        const HelpSection(
          heading: 'How to Register',
          body: '1. Enter your First and Last Name.\n2. Provide a valid Email Address.\n3. Create a strong password (min. 6 characters).\n4. Agree to our Terms & Privacy Policy.',
          icon: Icons.list_alt_rounded,
        ),
        const HelpSection(
          heading: 'What happens next?',
          body: 'After signing up, you will be guided through a quick questionnaire to analyze your skills and interests.',
          icon: Icons.next_plan_outlined,
        ),
      ],
    );
  }

  Future<void> _handleSignup() async {
    if (_formKey.currentState!.validate() && _agreeToTerms) {
      final authProvider = Provider.of<AuthProvider>(context, listen: false);
      final success = await authProvider.signup(
        _emailController.text.trim(),
        _passwordController.text,
        _firstNameController.text.trim(),
        _lastNameController.text.trim(),
      );

      if (success && mounted) {
        context.go('/questionnaire');
      } else if (mounted) {
        ErrorDialog.show(
          context,
          error: authProvider.error ?? 'Unknown error occurred',
          title: 'Registration Failed',
        );
      }
    } else if (!_agreeToTerms) {
      ErrorDialog.show(
        context,
        error: 'Please agree to the Terms and Conditions to continue.',
        title: 'Terms Required',
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context);
    final isDark = themeProvider.isDarkMode;

    // Adaptive Colors
    final textColor = isDark ? Colors.white : const Color(0xFF1E293B);
    final subTextColor = isDark ? Colors.white70 : const Color(0xFF64748B);
    final cardColor = isDark ? const Color(0xFF1E293B).withValues(alpha: 0.4) : Colors.white.withValues(alpha: 0.8);
    final borderColor = isDark ? Colors.white.withValues(alpha: 0.1) : Colors.grey.withValues(alpha: 0.2);
    final inputFillColor = isDark ? Colors.white.withValues(alpha: 0.05) : Colors.grey.withValues(alpha: 0.05);

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        flexibleSpace: ClipRect(
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
            child: Container(
              decoration: BoxDecoration(
                color: isDark ? const Color(0xFF0F172A).withValues(alpha: 0.6) : Colors.white.withValues(alpha: 0.6),
                border: Border(
                  bottom: BorderSide(
                    color: isDark ? Colors.white.withValues(alpha: 0.05) : Colors.black.withValues(alpha: 0.05),
                    width: 1,
                  ),
                ),
              ),
            ),
          ),
        ),
        leading: IconButton(
          icon: Icon(Icons.arrow_back_ios_new_rounded, color: textColor),
          onPressed: () {
            if (Navigator.of(context).canPop()) {
              Navigator.of(context).pop();
            } else {
              context.go('/splash');
            }
          },
        ),
        title: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 32,
              height: 32,
              padding: const EdgeInsets.all(2), // White padding
              decoration: BoxDecoration(
                color: Colors.white,
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.1),
                    blurRadius: 4,
                  )
                ]
              ),
              child: ClipOval(
                child: Image.asset('assets/images/logo.png', fit: BoxFit.contain),
              ),
            ),
            const SizedBox(width: 12),
            Text(
              'CareerFit',
              style: AppFonts.outfit(
                color: textColor,
                fontWeight: FontWeight.w600,
                fontSize: 20
              ),
            ),
          ],
        ),
        centerTitle: true,
        actions: [
          IconButton(
            onPressed: () => _showHelp(isDark),
            icon: Icon(Icons.help_outline_rounded, color: textColor),
            tooltip: 'Help',
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: Stack(
        children: [
          // 1. Shared Premium Background
          Positioned.fill(
            child: PremiumBackground(isDark: isDark),
          ),

          // 2. Content
          SafeArea(
            child: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(24.0),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const SizedBox(height: 20), // Spacing for header

                    // Center Icon (Not Logo)
                    Hero(
                      tag: 'signup_icon',
                      child: Container(
                        width: 110, 
                        height: 110,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: isDark ? const Color(0xFF1E293B) : Colors.white,
                          boxShadow: [
                            BoxShadow(
                              color: const Color(0xFF6366F1).withValues(alpha: 0.3),
                              blurRadius: 20,
                              offset: const Offset(0, 10),
                            ),
                          ],
                          border: Border.all(color: borderColor),
                        ),
                        child: Center(
                          child: Icon(
                            Icons.person_add_rounded,
                            size: 48,
                            color: isDark ? Colors.white : const Color(0xFF6366F1),
                          ),
                        ),
                      ),
                    ).animate().scale(delay: 200.ms, duration: 600.ms),

                    const SizedBox(height: 24),

                    Text(
                      'Join CareerFit',
                      style: AppFonts.righteous(
                        fontSize: 32,
                        fontWeight: FontWeight.bold,
                        color: textColor,
                      ),
                    ).animate().fadeIn(delay: 400.ms).slideY(begin: 0.2, end: 0),

                    const SizedBox(height: 8),

                    Text(
                      'Discover your potential with AI-driven insights.',
                      textAlign: TextAlign.center,
                      style: AppFonts.inter(
                        fontSize: 15,
                        color: subTextColor,
                      ),
                    ).animate().fadeIn(delay: 500.ms),

                    const SizedBox(height: 32),

                    // Glassmorphism Form Card
                    ClipRRect(
                      borderRadius: BorderRadius.circular(24),
                      child: BackdropFilter(
                        filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
                        child: Container(
                          padding: const EdgeInsets.all(32),
                          decoration: BoxDecoration(
                            color: cardColor,
                            borderRadius: BorderRadius.circular(24),
                            border: Border.all(color: borderColor),
                          ),
                          child: Form(
                            key: _formKey,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                // Name Fields
                                Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Expanded(
                                      child: _buildTextField(
                                        controller: _firstNameController,
                                        label: 'First Name',
                                        icon: Icons.person_outline,
                                        textColor: textColor,
                                        isDark: isDark,
                                        inputFillColor: inputFillColor,
                                        borderColor: borderColor,
                                      ),
                                    ),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: _buildTextField(
                                        controller: _lastNameController,
                                        label: 'Last Name',
                                        icon: Icons.person_outline,
                                        textColor: textColor,
                                        isDark: isDark,
                                        inputFillColor: inputFillColor,
                                        borderColor: borderColor,
                                      ),
                                    ),
                                  ],
                                ).animate().slideX(delay: 600.ms),

                                const SizedBox(height: 20),

                                // Email
                                _buildTextField(
                                  controller: _emailController,
                                  label: 'Email Address',
                                  icon: Icons.email_outlined,
                                  keyboardType: TextInputType.emailAddress,
                                  textColor: textColor,
                                  isDark: isDark,
                                  inputFillColor: inputFillColor,
                                  borderColor: borderColor,
                                ).animate().slideX(delay: 700.ms),

                                const SizedBox(height: 20),

                                // Password
                                _buildTextField(
                                  controller: _passwordController,
                                  label: 'Password',
                                  icon: Icons.lock_outline,
                                  isObscure: _obscurePassword,
                                  textColor: textColor,
                                  isDark: isDark,
                                  inputFillColor: inputFillColor,
                                  borderColor: borderColor,
                                  suffixIcon: IconButton(
                                    icon: Icon(
                                      _obscurePassword ? Icons.visibility_off : Icons.visibility,
                                      color: subTextColor,
                                    ),
                                    onPressed: () => setState(() => _obscurePassword = !_obscurePassword),
                                  ),
                                ).animate().slideX(delay: 800.ms),

                                const SizedBox(height: 20),

                                // Confirm Password
                                _buildTextField(
                                  controller: _confirmPasswordController,
                                  label: 'Confirm Password',
                                  icon: Icons.lock_outline,
                                  isObscure: _obscureConfirmPassword,
                                  textColor: textColor,
                                  isDark: isDark,
                                  inputFillColor: inputFillColor,
                                  borderColor: borderColor,
                                  suffixIcon: IconButton(
                                    icon: Icon(
                                      _obscureConfirmPassword ? Icons.visibility_off : Icons.visibility,
                                      color: subTextColor,
                                    ),
                                    onPressed: () => setState(() => _obscureConfirmPassword = !_obscureConfirmPassword),
                                  ),
                                  validator: (val) => val != _passwordController.text ? 'Passwords do not match' : null,
                                ).animate().slideX(delay: 900.ms),

                                const SizedBox(height: 24),

                                // Terms Checkbox
                                Row(
                                  children: [
                                    Transform.scale(
                                      scale: 1.1,
                                      child: Checkbox(
                                        value: _agreeToTerms,
                                        onChanged: (v) => setState(() => _agreeToTerms = v ?? false),
                                        activeColor: const Color(0xFF6366F1),
                                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
                                        side: BorderSide(color: subTextColor),
                                      ),
                                    ),
                                    Expanded(
                                      child: Wrap(
                                        children: [
                                          Text('I agree to the ', style: AppFonts.inter(color: subTextColor, fontSize: 13)),
                                          GestureDetector(
                                            onTap: () => context.go('/terms-conditions'),
                                            child: Text('Terms', style: AppFonts.inter(color: const Color(0xFF6366F1), fontWeight: FontWeight.bold, fontSize: 13)),
                                          ),
                                          Text(' & ', style: AppFonts.inter(color: subTextColor, fontSize: 13)),
                                          GestureDetector(
                                            onTap: () => context.go('/privacy-policy'),
                                            child: Text('Privacy Policy', style: AppFonts.inter(color: const Color(0xFF6366F1), fontWeight: FontWeight.bold, fontSize: 13)),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ).animate().fadeIn(delay: 1000.ms),

                                const SizedBox(height: 32),

                                // Signup Button
                                Consumer<AuthProvider>(
                                  builder: (context, authProvider, _) {
                                    return Container(
                                      width: double.infinity,
                                      height: 56,
                                      decoration: BoxDecoration(
                                        gradient: const LinearGradient(
                                          colors: [Color(0xFF6366F1), Color(0xFF8B5CF6)],
                                        ),
                                        borderRadius: BorderRadius.circular(16),
                                        boxShadow: [
                                          BoxShadow(
                                            color: const Color(0xFF6366F1).withValues(alpha: 0.4),
                                            blurRadius: 16,
                                            offset: const Offset(0, 8),
                                          ),
                                        ],
                                      ),
                                      child: Material(
                                        color: Colors.transparent,
                                        child: InkWell(
                                          onTap: authProvider.isLoading ? null : _handleSignup,
                                          borderRadius: BorderRadius.circular(16),
                                          child: Center(
                                            child: authProvider.isLoading
                                                ? const CircularProgressIndicator(color: Colors.white)
                                                : Text(
                                                    'Create Account',
                                                    style: AppFonts.outfit(
                                                      fontSize: 18,
                                                      fontWeight: FontWeight.bold,
                                                      color: Colors.white,
                                                    ),
                                                  ),
                                          ),
                                        ),
                                      ),
                                    );
                                  },
                                ).animate().slideY(delay: 1100.ms, begin: 0.2, end: 0),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),

                    const SizedBox(height: 24),

                    // Sign In Link
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text("Already have an account? ", style: AppFonts.inter(color: subTextColor)),
                        GestureDetector(
                          onTap: () => context.go('/user-login'),
                          child: Text(
                            'Log In',
                            style: AppFonts.inter(
                              color: const Color(0xFF6366F1),
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ],
                    ),
                    
                    const SizedBox(height: 40),
                  ],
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
    required IconData icon,
    bool isObscure = false,
    TextInputType? keyboardType,
    Widget? suffixIcon,
    String? Function(String?)? validator,
    required Color textColor,
    required bool isDark,
    required Color inputFillColor,
    required Color borderColor,
  }) {
    return TextFormField(
      controller: controller,
      obscureText: isObscure,
      keyboardType: keyboardType,
      style: AppFonts.inter(color: textColor),
      validator: validator ?? (val) => (val == null || val.isEmpty) ? '$label is required' : null,
      decoration: InputDecoration(
        labelText: label,
        hintText: label,
        labelStyle: AppFonts.inter(color: isDark ? Colors.white60 : Colors.black45),
        floatingLabelStyle: AppFonts.inter(
          color: const Color(0xFF6366F1),
          fontSize: 14,
        ),
        floatingLabelBehavior: FloatingLabelBehavior.auto,
        hintStyle: AppFonts.inter(
          color: isDark ? Colors.white38 : Colors.black26,
          fontSize: 16,
        ),
        prefixIcon: Icon(icon, color: isDark ? Colors.white60 : Colors.black45),
        suffixIcon: suffixIcon,
        filled: true,
        fillColor: inputFillColor,
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: borderColor),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Color(0xFF6366F1), width: 2),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: Colors.red.withValues(alpha: 0.5)),
        ),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 18),
        isDense: false,
      ),
    );
  }
}
