// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../providers/auth_provider.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    _initializeApp();
  }

  Future<void> _initializeApp() async {
    try {
      // Access provider before async gap
      final authProvider = Provider.of<AuthProvider>(context, listen: false);

      await Future.delayed(const Duration(seconds: 2));

      if (!mounted) return;

      await authProvider.loadUser();

      if (!mounted) return;

      if (authProvider.isAuthenticated) {
        // Route based on user role
        if (authProvider.user?.role == 'ADMIN') {
          context.go('/admin-dashboard');
        } else {
          context.go('/dashboard');
        }
      }
      // If not authenticated, stay on splash screen to let user choose login/register
    } catch (e) {
      // Handle any errors during initialization
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error initializing app: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  // Role-selection dialog removed: splash now only shows Login/Register buttons

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Color(0xFF0F172A), // slate-900
              Color(0xFF1E293B), // slate-800
              Color(0xFF111827), // gray-900
            ],
          ),
        ),
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Top Bar
                Row(
                  children: [
                    // Back button for navigation
                    if (Navigator.canPop(context))
                      IconButton(
                        icon: const Icon(Icons.arrow_back, color: Colors.white),
                        onPressed: () => Navigator.pop(context),
                      ),
                    Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: const Color(0xFF6366F1),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(Icons.trending_up, color: Colors.white),
                    ),
                    const SizedBox(width: 12),
                    const Text(
                      'Career Pathway',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 20,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const Spacer(),
                    TextButton(
                      onPressed: () => context.go('/user-login'),
                      child: const Text('Login',
                          style: TextStyle(color: Colors.white70)),
                    ),
                    const SizedBox(width: 8),
                    ElevatedButton(
                      onPressed: () => context.go('/signup'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF6366F1),
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(
                            horizontal: 16, vertical: 10),
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10)),
                        elevation: 0,
                      ),
                      child: const Text('Register'),
                    ),
                  ],
                ),

                const SizedBox(height: 32),

                // Hero Section
                LayoutBuilder(
                  builder: (context, constraints) {
                    final isWide = constraints.maxWidth > 900;
                    return Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        // Left - Texts and CTAs
                        Expanded(
                          flex: isWide ? 6 : 10,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 12, vertical: 6),
                                    decoration: BoxDecoration(
                                      color: const Color(0xFF6366F1)
                                          .withOpacity(0.1),
                                      borderRadius: BorderRadius.circular(20),
                                    ),
                                    child: const Row(
                                      children: [
                                        Icon(Icons.auto_awesome,
                                            size: 16, color: Color(0xFF6366F1)),
                                        SizedBox(width: 6),
                                        Text(
                                          'AI-Powered Platform',
                                          style: TextStyle(
                                            color: Color(0xFF6366F1),
                                            fontWeight: FontWeight.w600,
                                            fontSize: 14,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              )
                                  .animate()
                                  .fadeIn(duration: 400.ms)
                                  .slideX(begin: -0.2, end: 0),
                              const SizedBox(height: 24),
                              Text(
                                'Transform Your Career Journey with AI-Driven Guidance',
                                style: Theme.of(context)
                                    .textTheme
                                    .headlineSmall
                                    ?.copyWith(
                                      color: Colors.white,
                                      fontWeight: FontWeight.w800,
                                      fontSize: 40,
                                      height: 1.2,
                                    ),
                              )
                                  .animate()
                                  .fadeIn(duration: 600.ms)
                                  .slideY(begin: 0.2, end: 0, duration: 600.ms),
                              const SizedBox(height: 20),
                              Text(
                                'Unlock your potential with personalized career paths, AI-matched opportunities, and expert-crafted development roadmaps. Join thousands of professionals who found their dream careers through our platform.',
                                style: Theme.of(context)
                                    .textTheme
                                    .bodyLarge
                                    ?.copyWith(
                                      color: Colors.white70,
                                      height: 1.6,
                                      fontSize: 18,
                                    ),
                              ),
                              const SizedBox(height: 32),
                              Wrap(
                                spacing: 12,
                                runSpacing: 12,
                                children: [
                                  ElevatedButton.icon(
                                    onPressed: () => context.go('/signup'),
                                    icon: const Icon(Icons.rocket_launch,
                                        size: 18),
                                    label: const Text('Get Started'),
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: const Color(0xFF6366F1),
                                      foregroundColor: Colors.white,
                                      padding: const EdgeInsets.symmetric(
                                          horizontal: 18, vertical: 14),
                                      shape: RoundedRectangleBorder(
                                          borderRadius:
                                              BorderRadius.circular(12)),
                                      elevation: 0,
                                    ),
                                  ),
                                  OutlinedButton.icon(
                                    onPressed: () => context.go('/user-login'),
                                    icon: const Icon(Icons.person_outline,
                                        size: 18, color: Colors.white70),
                                    label: const Text('Login as User'),
                                    style: OutlinedButton.styleFrom(
                                      side: const BorderSide(
                                          color: Colors.white24),
                                      foregroundColor: Colors.white70,
                                      padding: const EdgeInsets.symmetric(
                                          horizontal: 18, vertical: 14),
                                      shape: RoundedRectangleBorder(
                                          borderRadius:
                                              BorderRadius.circular(12)),
                                    ),
                                  ),
                                  OutlinedButton.icon(
                                    onPressed: () => context.go('/admin-login'),
                                    icon: const Icon(
                                        Icons.admin_panel_settings_outlined,
                                        size: 18,
                                        color: Colors.white70),
                                    label: const Text('Login as Admin'),
                                    style: OutlinedButton.styleFrom(
                                      side: const BorderSide(
                                          color: Colors.white24),
                                      foregroundColor: Colors.white70,
                                      padding: const EdgeInsets.symmetric(
                                          horizontal: 18, vertical: 14),
                                      shape: RoundedRectangleBorder(
                                          borderRadius:
                                              BorderRadius.circular(12)),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),

                        if (isWide) const SizedBox(width: 24),

                        // Right - Illustration Card
                        if (isWide)
                          Expanded(
                            flex: 5,
                            child: Container(
                              padding: const EdgeInsets.all(20),
                              decoration: BoxDecoration(
                                color: Colors.white
                                    .withAlpha((0.03 * 255).round()),
                                borderRadius: BorderRadius.circular(16),
                                border: Border.all(color: Colors.white10),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: const [
                                  Text(
                                    'What you get',
                                    style: TextStyle(
                                        color: Colors.white70,
                                        fontWeight: FontWeight.w600),
                                  ),
                                  SizedBox(height: 12),
                                  _FeatureLine(
                                      icon: Icons.stars,
                                      text:
                                          'Personalized career recommendations'),
                                  _FeatureLine(
                                      icon: Icons.route,
                                      text: 'Step-by-step skill roadmaps'),
                                  _FeatureLine(
                                      icon: Icons.show_chart,
                                      text: 'Progress tracking and insights'),
                                  _FeatureLine(
                                      icon: Icons.bookmark_outline,
                                      text: 'Save careers to your dashboard'),
                                ],
                              ),
                            ),
                          ),
                      ],
                    );
                  },
                ),

                const SizedBox(height: 40),

                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(40),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.02),
                    borderRadius: BorderRadius.circular(24),
                    border: Border.all(color: Colors.white10),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Text(
                        'Why Industry Leaders Choose Career Pathway',
                        style:
                            Theme.of(context).textTheme.headlineSmall?.copyWith(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w700,
                                  fontSize: 28,
                                ),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        'Join thousands of professionals who transformed their careers with our AI-powered platform',
                        style: TextStyle(
                          color: Colors.white.withOpacity(0.7),
                          fontSize: 16,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 40),
                      Wrap(
                        spacing: 24,
                        runSpacing: 24,
                        alignment: WrapAlignment.center,
                        children: [
                          _FeatureCard(
                            title: 'AI-Powered Career Matching',
                            subtitle:
                                'Our advanced AI analyzes your unique skills, experience, and preferences to suggest optimal career paths with 94% accuracy.',
                            icon: Icons.psychology_alt,
                          ).animate().fadeIn(delay: 200.ms),
                          _FeatureCard(
                            title: 'Personalized Learning Paths',
                            subtitle:
                                'Get custom-tailored roadmaps with curated resources, industry-recognized certifications, and skill milestones.',
                            icon: Icons.route_outlined,
                          ).animate().fadeIn(delay: 400.ms),
                          _FeatureCard(
                            title: 'Real-Time Market Insights',
                            subtitle:
                                'Access up-to-date salary data, industry demand trends, and required skills from leading companies worldwide.',
                            icon: Icons.insights_outlined,
                          ).animate().fadeIn(delay: 600.ms),
                          _FeatureCard(
                            title: 'Progress Tracking & Analytics',
                            subtitle:
                                'Monitor your growth with detailed analytics, milestone tracking, and personalized achievement recommendations.',
                            icon: Icons.dashboard_customize_outlined,
                          ).animate().fadeIn(delay: 800.ms),
                        ],
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 32),

                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    TextButton(
                      onPressed: () => context.go('/terms-conditions'),
                      child: const Text('Terms & Conditions',
                          style: TextStyle(color: Colors.white54)),
                    ),
                    const SizedBox(width: 12),
                    TextButton(
                      onPressed: () => context.go('/privacy-policy'),
                      child: const Text('Privacy Policy',
                          style: TextStyle(color: Colors.white54)),
                    ),
                  ],
                )
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _FeatureCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final IconData icon;

  const _FeatureCard({
    required this.title,
    required this.subtitle,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 340,
      constraints: const BoxConstraints(minHeight: 140),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Colors.white.withOpacity(0.05),
            Colors.white.withOpacity(0.02),
          ],
        ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white.withOpacity(0.1)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [Color(0xFF6366F1), Color(0xFF818CF8)],
              ),
              borderRadius: BorderRadius.circular(12),
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFF6366F1).withOpacity(0.3),
                  blurRadius: 12,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Icon(icon, color: Colors.white, size: 24),
          ),
          const SizedBox(height: 16),
          Text(
            title,
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.w700,
              fontSize: 18,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            subtitle,
            style: TextStyle(
              color: Colors.white.withOpacity(0.7),
              height: 1.5,
              fontSize: 14,
            ),
          ),
        ],
      ),
    )
        .animate(onPlay: (controller) => controller.repeat())
        .shimmer(duration: 3000.ms, delay: 2000.ms)
        .then()
        .animate(onPlay: (controller) => controller.repeat())
        .moveY(begin: 0, end: -4, duration: 2000.ms, curve: Curves.easeInOut)
        .then()
        .moveY(begin: -4, end: 0, duration: 2000.ms, curve: Curves.easeInOut);
  }
}

class _FeatureLine extends StatelessWidget {
  final IconData icon;
  final String text;

  const _FeatureLine({required this.icon, required this.text});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          Icon(icon, color: const Color(0xFF6366F1), size: 18),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(color: Colors.white70),
            ),
          ),
        ],
      ),
    );
  }
}
