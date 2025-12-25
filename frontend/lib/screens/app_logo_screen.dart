import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../providers/auth_provider.dart';
import '../design/premium_design_system.dart';

class AppLogoScreen extends StatefulWidget {
  const AppLogoScreen({super.key});

  @override
  State<AppLogoScreen> createState() => _AppLogoScreenState();
}

class _AppLogoScreenState extends State<AppLogoScreen> {
  bool _hasRedirected = false;

  @override
  void initState() {
    super.initState();
    // Wait for the first frame to render before starting the timer
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _checkAuthAndRedirect();
    });
  }

  Future<void> _checkAuthAndRedirect() async {
    if (_hasRedirected) return;
    
    // Show logo for at least 3.5 seconds to enjoy the animations
    await Future.delayed(const Duration(milliseconds: 3500));

    if (!mounted) return;

    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('auth_token');

      if (token != null && token.isNotEmpty) {
        // Token exists, decode it to check role
        String? userRole;
        try {
          final parts = token.split('.');
          if (parts.length == 3) {
            // Decode JWT payload
            final payload = parts[1];
            // Add padding if needed
            String normalized = base64.normalize(payload);
            final decoded = utf8.decode(base64Url.decode(normalized));
            final Map<String, dynamic> payloadMap = jsonDecode(decoded);
            userRole = payloadMap['role'];
          }
        } catch (e) {
          debugPrint('Error decoding token: $e');
        }

        // Load user to validate token
        // ignore: use_build_context_synchronously
        final authProvider = Provider.of<AuthProvider>(context, listen: false);
        await authProvider.loadUser();

        if (!mounted) return;

        // Check if user is authenticated and route accordingly
        if (authProvider.isAuthenticated) {
          _hasRedirected = true;
          if (userRole == 'ADMIN' || authProvider.user?.role == 'ADMIN') {
            if (mounted) context.go('/admin-dashboard');
          } else {
            if (mounted) context.go('/dashboard');
          }
        } else {
          // Token invalid, go to splash
          _hasRedirected = true;
          if (mounted) context.go('/splash');
        }
      } else {
        // No token, go to splash screen
        _hasRedirected = true;
        if (mounted) context.go('/splash');
      }
    } catch (e) {
      debugPrint('Error checking auth: $e');
      // On error, go to splash
      _hasRedirected = true;
      if (mounted) {
        context.go('/splash');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bgColor = isDark
        ? PremiumDesignSystem.darkBackgroundPrimary
        : PremiumDesignSystem.lightBackgroundPrimary;

    return Scaffold(
      backgroundColor: bgColor,
      body: Container(
        decoration: BoxDecoration(
          gradient: isDark
              ? LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    PremiumDesignSystem.darkBackgroundPrimary,
                    PremiumDesignSystem.darkBackgroundSecondary,
                    PremiumDesignSystem.darkBackgroundPrimary,
                  ],
                )
              : LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    PremiumDesignSystem.lightBackgroundPrimary,
                    PremiumDesignSystem.lightBackgroundSecondary,
                    PremiumDesignSystem.lightBackgroundPrimary,
                  ],
                ),
        ),
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Animated Round Logo Container - Pure Circle, No Square Border
              ClipOval(
                child: Container(
                  width: 150,
                  height: 150,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: PremiumDesignSystem.gradientIndigo(),
                    boxShadow: [
                      BoxShadow(
                        color: PremiumDesignSystem.accentPrimary.withValues(alpha: 0.4),
                        blurRadius: 30,
                        spreadRadius: 5,
                        offset: const Offset(0, 10),
                      ),
                      BoxShadow(
                        color: PremiumDesignSystem.accentSecondary.withValues(alpha: 0.2),
                        blurRadius: 50,
                        spreadRadius: 10,
                        offset: const Offset(0, 20),
                      ),
                    ],
                  ),
                  child: Image.asset(
                    'assets/images/logo.png',
                    width: 150,
                    height: 150,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) {
                      // Fallback icon if logo not found
                      return Container(
                        width: 150,
                        height: 150,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          gradient: PremiumDesignSystem.gradientIndigo(),
                        ),
                        child: const Icon(
                          Icons.work_outline_rounded,
                          size: 70,
                          color: Colors.white,
                        ),
                      );
                    },
                  ),
                ),
              )
                  .animate()
                  .fadeIn(duration: 800.ms, curve: Curves.easeOut)
                  .scale(
                    begin: const Offset(0.0, 0.0),
                    end: const Offset(1.0, 1.0),
                    duration: 800.ms,
                    curve: Curves.elasticOut,
                  )
                  .then()
                  .shimmer(
                    duration: 1500.ms,
                    delay: 400.ms,
                    color: Colors.white.withValues(alpha: 0.3),
                  )
                  .then()
                  .scale(
                    begin: const Offset(1.0, 1.0),
                    end: const Offset(1.05, 1.05),
                    duration: 500.ms,
                    curve: Curves.easeInOut,
                  )
                  .then(delay: 100.ms)
                  .scale(
                    begin: const Offset(1.05, 1.05),
                    end: const Offset(1.0, 1.0),
                    duration: 500.ms,
                    curve: Curves.easeInOut,
                  ),

              const SizedBox(height: 40),

              // App Name with animated fade and slide
              Text(
                'CareerFit',
                style: TextStyle(
                  fontSize: 42,
                  fontWeight: FontWeight.bold,
                  color: isDark
                      ? PremiumDesignSystem.darkTextPrimary
                      : PremiumDesignSystem.lightTextPrimary,
                  letterSpacing: 1.5,
                  shadows: [
                    Shadow(
                      color: PremiumDesignSystem.accentPrimary.withValues(alpha: 0.3),
                      blurRadius: 20,
                      offset: const Offset(0, 5),
                    ),
                  ],
                ),
              )
                  .animate()
                  .fadeIn(
                    delay: 600.ms,
                    duration: 800.ms,
                    curve: Curves.easeOut,
                  )
                  .slideY(
                    begin: 0.3,
                    end: 0,
                    delay: 600.ms,
                    duration: 800.ms,
                    curve: Curves.easeOut,
                  )
                  .then()
                  .shimmer(
                    duration: 2000.ms,
                    delay: 300.ms,
                    color: PremiumDesignSystem.accentPrimary.withValues(alpha: 0.5),
                  ),

              const SizedBox(height: 12),

              // Tagline with animated fade
              Text(
                'Find Your Perfect Career Path',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w400,
                  color: isDark
                      ? PremiumDesignSystem.darkTextSecondary
                      : PremiumDesignSystem.lightTextSecondary,
                  letterSpacing: 0.8,
                ),
              )
                  .animate()
                  .fadeIn(
                    delay: 1000.ms,
                    duration: 800.ms,
                    curve: Curves.easeOut,
                  )
                  .slideY(
                    begin: 0.2,
                    end: 0,
                    delay: 1000.ms,
                    duration: 800.ms,
                    curve: Curves.easeOut,
                  ),
            ],
          ),
        ),
      ),
    );
  }
}

