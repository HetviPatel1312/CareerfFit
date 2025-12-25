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

class UserLoginScreen extends StatefulWidget {
  const UserLoginScreen({super.key});

  @override
  State<UserLoginScreen> createState() => _UserLoginScreenState();
}

class _UserLoginScreenState extends State<UserLoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _obscurePassword = true;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _showHelp(bool isDark) {
    HelpBottomSheet.show(
      context,
      title: 'Login Help',
      isDark: isDark,
      sections: [
        const HelpSection(
          heading: 'Accessing Your Account',
          body: 'Enter your registered email address and password to sign in.',
          icon: Icons.login_rounded,
        ),
        const HelpSection(
          heading: 'Forgot Password?',
          body: 'If you cannot remember your password, please contact support or use the password recovery option if available.',
          icon: Icons.lock_reset_rounded,
        ),
        const HelpSection(
          heading: 'New User?',
          body: 'Tap "Sign Up" at the bottom of the screen to create a new profile.',
          icon: Icons.person_add_rounded,
        ),
      ],
    );
  }

  Future<void> _handleLogin() async {
    if (_formKey.currentState!.validate()) {
      final authProvider = Provider.of<AuthProvider>(context, listen: false);
      final success = await authProvider.login(
        _emailController.text.trim(),
        _passwordController.text,
        isAdmin: false,
      );

      if (success && mounted) {
        if (authProvider.user?.role == 'USER') {
          context.go('/dashboard');
        } else {
          await authProvider.logout();
          if (mounted) {
            ErrorDialog.show(
              context,
              error: 'Access denied. Please use Admin Login.',
              title: 'Access Denied',
            );
          }
        }
      } else if (mounted) {
        ErrorDialog.show(
          context,
          error: authProvider.error ?? 'Unknown error occurred',
          title: 'Login Failed',
        );
      }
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
                    const SizedBox(height: 20),

                    // Center Icon (Not Logo)
                    Hero(
                      tag: 'login_icon',
                      child: Container(
                        width: 100,
                        height: 100,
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
                            Icons.login_rounded,
                            size: 48,
                            color: isDark ? Colors.white : const Color(0xFF6366F1),
                          ),
                        ),
                      ),
                    ).animate().scale(delay: 200.ms, duration: 600.ms),

                    const SizedBox(height: 24),

                    Text(
                      'Welcome Back',
                      style: AppFonts.righteous(
                        fontSize: 32,
                        fontWeight: FontWeight.bold,
                        color: textColor,
                      ),
                    ).animate().fadeIn(delay: 400.ms).slideY(begin: 0.2, end: 0),

                    const SizedBox(height: 8),

                    Text(
                      'Sign in to continue your journey.',
                      textAlign: TextAlign.center,
                      style: AppFonts.inter(
                        fontSize: 15,
                        color: subTextColor,
                      ),
                    ).animate().fadeIn(delay: 500.ms),

                    const SizedBox(height: 32),

                    // Glass Form Card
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
                                // Email
                                TextFormField(
                                  controller: _emailController,
                                  keyboardType: TextInputType.emailAddress,
                                  style: AppFonts.inter(color: textColor),
                                  validator: (val) => (val == null || val.isEmpty) ? 'Email is required' : null,
                                  decoration: InputDecoration(
                                    labelText: 'Email Address',
                                    labelStyle: AppFonts.inter(color: isDark ? Colors.white60 : Colors.black45),
                                    prefixIcon: Icon(Icons.email_outlined, color: isDark ? Colors.white60 : Colors.black45),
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
                                  ),
                                ).animate().slideX(delay: 600.ms),

                                const SizedBox(height: 20),

                                // Password
                                TextFormField(
                                  controller: _passwordController,
                                  obscureText: _obscurePassword,
                                  style: AppFonts.inter(color: textColor),
                                  validator: (val) => (val == null || val.isEmpty) ? 'Password is required' : null,
                                  decoration: InputDecoration(
                                    labelText: 'Password',
                                    labelStyle: AppFonts.inter(color: isDark ? Colors.white60 : Colors.black45),
                                    prefixIcon: Icon(Icons.lock_outline, color: isDark ? Colors.white60 : Colors.black45),
                                    suffixIcon: IconButton(
                                      icon: Icon(_obscurePassword ? Icons.visibility_off : Icons.visibility, color: subTextColor),
                                      onPressed: () => setState(() => _obscurePassword = !_obscurePassword),
                                    ),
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
                                  ),
                                ).animate().slideX(delay: 700.ms),

                                const SizedBox(height: 32),

                                // Login Button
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
                                          onTap: authProvider.isLoading ? null : _handleLogin,
                                          borderRadius: BorderRadius.circular(16),
                                          child: Center(
                                            child: authProvider.isLoading
                                                ? const CircularProgressIndicator(color: Colors.white)
                                                : Text(
                                                    'Login',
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
                                ).animate().slideY(delay: 800.ms, begin: 0.2, end: 0),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),

                    const SizedBox(height: 24),

                    // Sign Up Link
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text("Don't have an account? ", style: AppFonts.inter(color: subTextColor)),
                        GestureDetector(
                          onTap: () => context.go('/signup'),
                          child: Text(
                            'Sign Up',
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
}
