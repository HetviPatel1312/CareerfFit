// ignore_for_file: deprecated_member_use

import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:career_pathway/utils/app_fonts.dart';
import '../providers/auth_provider.dart';
import '../providers/theme_provider.dart';
// Import the shared background
import '../widgets/premium_background.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> with TickerProviderStateMixin {
  late AnimationController _initController;

  @override
  void initState() {
    super.initState();
    _initController = AnimationController(vsync: this, duration: const Duration(seconds: 1));
    _initializeApp();
  }

  @override
  void dispose() {
    _initController.dispose();
    super.dispose();
  }

  Future<void> _initializeApp() async {
    try {
      final authProvider = Provider.of<AuthProvider>(context, listen: false);
      // Allow animations to play out
      await Future.delayed(const Duration(seconds: 4));

      if (!mounted) return;
      await authProvider.loadUser();

      if (!mounted) return;

      if (authProvider.isAuthenticated) {
        if (authProvider.user?.role == 'ADMIN') {
          context.go('/admin-dashboard');
        } else {
          context.go('/dashboard');
        }
      }
    } catch (e) {
      debugPrint('Initialization error: $e');
    }
  }

  void _showAboutSheet() {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) => BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
        child: Container(
          decoration: BoxDecoration(
            color: isDark ? const Color(0xFF1E293B).withValues(alpha: 0.95) : Colors.white.withValues(alpha: 0.95),
            borderRadius: const BorderRadius.vertical(top: Radius.circular(32)),
            border: Border.all(color: Colors.white.withValues(alpha: 0.1)),
          ),
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 60,
                height: 60,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: const Color(0xFF6366F1).withValues(alpha: 0.1),
                  shape: BoxShape.circle,
                ),
                child: Image.asset('assets/images/logo.png'),
              ),
              const SizedBox(height: 16),
              Text(
                'CareerFit AI',
                style: AppFonts.righteous(
                  fontSize: 28, 
                  fontWeight: FontWeight.bold, 
                  color: isDark ? Colors.white : const Color(0xFF0F172A)
                ),
              ),
              const SizedBox(height: 12),
              Text(
                'Version 1.0.0',
                style: AppFonts.inter(
                  fontSize: 12,
                  color: isDark ? Colors.white54 : Colors.black45
                ),
              ),
              const SizedBox(height: 24),
              Text(
                'Empowering your professional journey with advanced AI analysis and personalized career pathing.',
                textAlign: TextAlign.center,
                style: AppFonts.inter(
                  fontSize: 16,
                  height: 1.5,
                  color: isDark ? Colors.white70 : const Color(0xFF475569)
                ),
              ),
              const SizedBox(height: 32),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context);
    final isDark = themeProvider.isDarkMode;
    
    // Premium Color Palette
    final primaryColor = const Color(0xFF6366F1); // Indigo 500
    final secondaryColor = const Color(0xFF8B5CF6); // Violet 500

    return Scaffold(
      // Background logic is handled by PremiumBackground
      body: Stack(
        children: [
          // 0. Shared Premium Background
          Positioned.fill(
            child: PremiumBackground(isDark: isDark),
          ),

          // 1. Main Content
          SafeArea(
            child: Column(
              children: [
                // --- Top Header ---
                Padding(
                  padding: const EdgeInsets.fromLTRB(24, 16, 24, 0),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      // Theme Switch Pill
                       InkWell(
                        onTap: () => themeProvider.toggleTheme(),
                        borderRadius: BorderRadius.circular(30),
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                          decoration: BoxDecoration(
                            color: isDark ? Colors.white.withValues(alpha: 0.08) : Colors.black.withValues(alpha: 0.04),
                            borderRadius: BorderRadius.circular(30),
                            border: Border.all(
                              color: isDark ? Colors.white.withValues(alpha: 0.1) : Colors.black.withValues(alpha: 0.05)
                            ),
                          ),
                          child: Row(
                            children: [
                              Icon(
                                isDark ? Icons.light_mode_rounded : Icons.dark_mode_rounded, 
                                size: 16,
                                color: isDark ? Colors.amber[300] : Colors.indigo[400],
                              ),
                              const SizedBox(width: 8),
                              Text(
                                isDark ? 'Light Mode' : 'Dark Mode',
                                style: AppFonts.inter(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                  color: isDark ? Colors.white70 : Colors.black87,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ).animate().fadeIn().slideY(begin: -0.5, end: 0),

                      // Info Button
                      IconButton(
                        onPressed: _showAboutSheet,
                        icon: const Icon(Icons.info_outline_rounded),
                        color: isDark ? Colors.white54 : Colors.black45,
                        tooltip: 'About',
                      ).animate().fadeIn().slideY(begin: -0.5, end: 0),
                    ],
                  ),
                ),

                const SizedBox(height: 16),

                // --- Brand Section ---
                _BrandHeader(isDark: isDark),

                // --- CLEAN CAROUSEL (Text & Icon Floating) ---
                Expanded(
                  child: _AdvancedCarousel(isDark: isDark),
                ),

                // --- Action Buttons ---
                Padding(
                  padding: const EdgeInsets.fromLTRB(32, 0, 32, 16),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // 1. Main CTA: "Start Your Journey" (Gradient Button)
                      Container(
                        width: double.infinity,
                        height: 58, 
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [primaryColor, secondaryColor],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                          borderRadius: BorderRadius.circular(18),
                          boxShadow: [
                            BoxShadow(
                              color: primaryColor.withValues(alpha: 0.4),
                              blurRadius: 20,
                              offset: const Offset(0, 8),
                            ),
                          ],
                        ),
                        child: Material(
                          color: Colors.transparent,
                          child: InkWell(
                            onTap: () => context.push('/signup'), // Redirects to registration
                            borderRadius: BorderRadius.circular(18),
                            child: Center(
                              child: Text(
                                'Start Your Journey',
                                style: AppFonts.outfit(
                                  fontSize: 18,
                                  fontWeight: FontWeight.w600,
                                  color: Colors.white,
                                  letterSpacing: 0.5,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ).animate(onPlay: (c) => c.repeat(period: 4.seconds))
                      .shimmer(duration: 1200.ms, color: Colors.white54, angle: 0.78),

                      const SizedBox(height: 20),

                      // 2. Login Text Link: "Already have an account? Log In"
                      GestureDetector(
                        onTap: () => context.push('/user-login'),
                        child: Text.rich(
                          TextSpan(
                            text: 'Already have an account? ',
                            style: AppFonts.inter(
                              color: isDark ? Colors.white60 : Colors.black54,
                              fontSize: 14,
                              fontWeight: FontWeight.w500,
                            ),
                            children: [
                              TextSpan(
                                text: 'Log In',
                                style: AppFonts.inter(
                                  fontWeight: FontWeight.bold,
                                  color: primaryColor,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      
                      const SizedBox(height: 20),

                      // 3. Admin Panel (Separate, Good UI)
                      GestureDetector(
                        onTap: () => context.push('/admin-login'),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 300),
                          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                          decoration: BoxDecoration(
                            color: isDark ? Colors.white.withValues(alpha: 0.05) : Colors.black.withValues(alpha: 0.03),
                            borderRadius: BorderRadius.circular(30),
                            border: Border.all(
                              color: isDark ? Colors.white.withValues(alpha: 0.1) : Colors.black.withValues(alpha: 0.05)
                            ),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.admin_panel_settings_outlined, 
                                size: 16, 
                                color: isDark ? Colors.white60 : Colors.black54
                              ),
                              const SizedBox(width: 8),
                              Text(
                                'Admin Portal',
                                style: AppFonts.inter(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                  color: isDark ? Colors.white60 : Colors.black54,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ).animate().fadeIn(delay: 500.ms).slideY(begin: 0.2, end: 0),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// -----------------------------------------------------------------------------
// Component: Brand Header (Logo + Title)
// -----------------------------------------------------------------------------
class _BrandHeader extends StatelessWidget {
  final bool isDark;
  const _BrandHeader({required this.isDark});

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Hero(
          tag: 'app_logo',
          child: Container(
            width: 140, 
            height: 140,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: isDark ? const Color(0xFF1E293B) : Colors.white,
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFF6366F1).withValues(alpha: isDark ? 0.4 : 0.2), 
                  blurRadius: 50,
                  spreadRadius: 5,
                ),
              ],
              border: Border.all(
                color: isDark ? Colors.white24 : Colors.grey.withValues(alpha: 0.2),
                width: 2,
              ),
            ),
            child: ClipOval(
              child: Padding(
                padding: const EdgeInsets.all(0),
                child: Image.asset('assets/images/logo.png', fit: BoxFit.cover),
              ),
            ),
          ),
        ).animate().scale(duration: 800.ms, curve: Curves.easeOutBack),

        const SizedBox(height: 24), 

        Text(
          'CareerFit',
          style: AppFonts.righteous(
            fontSize: 54, 
            color: isDark ? Colors.white : const Color(0xFF0F172A),
            height: 1.0,
            letterSpacing: 1.5,
          ),
        ).animate().fadeIn(delay: 200.ms).slideY(begin: 0.1, end: 0),

        const SizedBox(height: 10),

        Text(
          'AI-Powered Career Intelligence',
          style: AppFonts.inter(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            color: const Color(0xFF6366F1), 
            letterSpacing: 1.2,
          ),
        ).animate().fadeIn(delay: 400.ms),
      ],
    );
  }
}

// -----------------------------------------------------------------------------
// Middle: Clean Carousel
// -----------------------------------------------------------------------------
class _AdvancedCarousel extends StatefulWidget {
  final bool isDark;
  const _AdvancedCarousel({required this.isDark});

  @override
  State<_AdvancedCarousel> createState() => _AdvancedCarouselState();
}

class _AdvancedCarouselState extends State<_AdvancedCarousel> {
  late PageController _pageController;
  int _activeIndex = 0;
  
  final List<Map<String, dynamic>> _features = [
    {
      "title": "Discover Your Potential",
      "desc": "AI-driven analysis to find the career that matches your unique strengths.",
      "icon": Icons.psychology_rounded,
    },
    {
      "title": "Explore Career Paths",
      "desc": "Visualize your professional journey with a personalized roadmap to success.",
      "icon": Icons.explore_rounded,
    },
    {
      "title": "Achieve Your Goals",
      "desc": "Connect with roles that align with your long-term values and happiness.",
      "icon": Icons.emoji_events_rounded,
    },
  ];

  @override
  void initState() {
    super.initState();
    _pageController = PageController();
    
    // Auto-advance Carousel
    Future.doWhile(() async {
      await Future.delayed(const Duration(seconds: 5));
      if (mounted && _pageController.hasClients) {
        final nextIndex = (_activeIndex + 1) % _features.length;
        _pageController.animateToPage(
          nextIndex, 
          duration: const Duration(milliseconds: 800), 
          curve: Curves.fastOutSlowIn
        );
      }
      return mounted;
    });
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Expanded(
          child: PageView.builder(
            controller: _pageController,
            onPageChanged: (index) => setState(() => _activeIndex = index % _features.length),
            itemBuilder: (context, index) {
              final feature = _features[index % _features.length];
              return Padding(
                padding: const EdgeInsets.symmetric(horizontal: 32.0), // Wider padding for text
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    // Icon Bubble
                    Container(
                      width: 64,
                      height: 64,
                      decoration: BoxDecoration(
                        color: widget.isDark ? const Color(0xFF1E293B) : Colors.white,
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.1),
                            blurRadius: 10,
                            offset: const Offset(0, 4),
                          )
                        ],
                      ),
                      child: Icon(
                        feature['icon'], 
                        size: 28, 
                        color: const Color(0xFF818CF8) // Consistent Brand Color
                      ),
                    ),
                    const SizedBox(height: 24),
                    
                    // Title
                    Text(
                      feature['title'],
                      textAlign: TextAlign.center,
                      style: AppFonts.outfit(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: widget.isDark ? Colors.white : const Color(0xFF0F172A),
                      ),
                    ),
                    
                    const SizedBox(height: 12),

                    // Description
                    Text(
                      feature['desc'],
                      textAlign: TextAlign.center,
                      style: AppFonts.inter(
                        fontSize: 15,
                        height: 1.5,
                        color: widget.isDark ? Colors.white70 : Colors.black54,
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
        
        // INDICATORS
        Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: List.generate(_features.length, (index) {
              final isActive = index == _activeIndex;
              return AnimatedContainer(
                duration: const Duration(milliseconds: 300),
                margin: const EdgeInsets.symmetric(horizontal: 4),
                height: 6,
                width: isActive ? 32 : 8, // Pill vs Dot
                decoration: BoxDecoration(
                  color: isActive ? const Color(0xFF6366F1) : (widget.isDark ? Colors.white24 : Colors.black12),
                  borderRadius: BorderRadius.circular(4),
                ),
              );
            }),
          ),
        ),
      ],
    );
  }
}
