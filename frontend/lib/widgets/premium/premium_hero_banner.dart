import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../design/premium_design_system.dart';

/// Premium hero banner with animated quotes, advanced animations, and glassmorphic design
class PremiumHeroBanner extends StatefulWidget {
  final List<String> quotes;
  final Duration animationDuration;

  const PremiumHeroBanner({
    super.key,
    this.quotes = const [
      "Your career journey starts here",
      "Discover your potential",
      "Build your future",
      "Navigate your path to success",
      "Unlock new opportunities",
    ],
    this.animationDuration = const Duration(seconds: 5),
  });

  @override
  State<PremiumHeroBanner> createState() => _PremiumHeroBannerState();
}

class _PremiumHeroBannerState extends State<PremiumHeroBanner>
    with TickerProviderStateMixin {
  int _currentIndex = 0;
  late AnimationController _pulseController;
  late AnimationController _glowController;
  late AnimationController _iconRotationController;
  late Animation<double> _pulseAnimation;
  late Animation<double> _glowAnimation;
  late Animation<double> _iconRotationAnimation;
  bool _isHovered = false;

  @override
  void initState() {
    super.initState();
    
    // Pulse animation for the card
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2000),
    )..repeat(reverse: true);
    
    _pulseAnimation = Tween<double>(begin: 1.0, end: 1.02).animate(
      CurvedAnimation(
        parent: _pulseController,
        curve: Curves.easeInOut,
      ),
    );
    
    // Glow animation for the icon
    _glowController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    )..repeat(reverse: true);
    
    _glowAnimation = Tween<double>(begin: 0.3, end: 0.8).animate(
      CurvedAnimation(
        parent: _glowController,
        curve: Curves.easeInOut,
      ),
    );
    
    // Icon rotation animation
    _iconRotationController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 3),
    )..repeat();
    
    _iconRotationAnimation = Tween<double>(begin: 0, end: 2 * math.pi).animate(
      CurvedAnimation(
        parent: _iconRotationController,
        curve: Curves.linear,
      ),
    );
    
    _startAnimation();
  }

  @override
  void dispose() {
    _pulseController.dispose();
    _glowController.dispose();
    _iconRotationController.dispose();
    super.dispose();
  }

  void _startAnimation() {
    Future.delayed(widget.animationDuration, () {
      if (mounted) {
        setState(() {
          _currentIndex = (_currentIndex + 1) % widget.quotes.length;
        });
        _startAnimation();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    
    return MouseRegion(
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      child: AnimatedBuilder(
        animation: Listenable.merge([_pulseAnimation, _glowAnimation]),
        builder: (context, child) {
          return Transform.scale(
            scale: _isHovered ? _pulseAnimation.value * 1.01 : _pulseAnimation.value,
            child: Container(
              margin: const EdgeInsets.symmetric(
                horizontal: PremiumDesignSystem.spacingLG,
                vertical: PremiumDesignSystem.spacingMD,
              ),
              padding: const EdgeInsets.all(PremiumDesignSystem.spacing2XL),
              decoration: PremiumDesignSystem.getCardDecoration(
                isDark,
                borderRadius: PremiumDesignSystem.radius2XL,
                elevated: true,
              ).copyWith(
                color: isDark
                  ? PremiumDesignSystem.darkSurface
                  : PremiumDesignSystem.lightSurface,
                gradient: LinearGradient(
                  colors: isDark
                    ? [
                        PremiumDesignSystem.darkSurface.withValues(alpha: 0.95),
                        PremiumDesignSystem.darkSurfaceElevated.withValues(alpha: 0.9),
                      ]
                    : [
                        PremiumDesignSystem.lightSurface,
                        PremiumDesignSystem.lightSurfaceElevated,
                      ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                border: Border.all(
                  color: PremiumDesignSystem.accentPrimary.withValues(
                    alpha: _isHovered 
                      ? (isDark ? 0.5 : 0.4)
                      : (isDark ? 0.3 : 0.2),
                  ),
                  width: _isHovered ? 1.5 : 1,
                ),
                boxShadow: [
                  ...PremiumDesignSystem.getShadowLarge(isDark),
                  // Animated glow shadow
                  BoxShadow(
                    color: PremiumDesignSystem.accentPrimary.withValues(
                      alpha: _glowAnimation.value * (isDark ? 0.3 : 0.15),
                    ),
                    blurRadius: 20 + (_glowAnimation.value * 10),
                    spreadRadius: -2,
                    offset: const Offset(0, 4),
                  ),
                  // Hover shadow enhancement
                  if (_isHovered)
                    BoxShadow(
                      color: PremiumDesignSystem.accentPrimary.withValues(
                        alpha: isDark ? 0.2 : 0.1,
                      ),
                      blurRadius: 30,
                      spreadRadius: -5,
                      offset: const Offset(0, 8),
                    ),
                ],
              ),
              child: Row(
                children: [
                  // Premium Animated Icon Container
                  AnimatedBuilder(
                    animation: _iconRotationAnimation,
                    builder: (context, child) {
                      return Transform.rotate(
                        angle: _iconRotationAnimation.value * 0.05, // Subtle rotation
                        child: Container(
                          width: 64,
                          height: 64,
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              colors: [
                                PremiumDesignSystem.accentPrimary,
                                PremiumDesignSystem.accentSecondary,
                                const Color(0xFF8B5CF6),
                              ],
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                              stops: const [0.0, 0.5, 1.0],
                            ),
                            borderRadius: BorderRadius.circular(
                              PremiumDesignSystem.radiusMD,
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: PremiumDesignSystem.accentPrimary.withValues(
                                  alpha: _glowAnimation.value * (isDark ? 0.6 : 0.4),
                                ),
                                blurRadius: 15 + (_glowAnimation.value * 10),
                                spreadRadius: 2,
                                offset: const Offset(0, 4),
                              ),
                              BoxShadow(
                                color: PremiumDesignSystem.accentPrimary.withValues(
                                  alpha: 0.3,
                                ),
                                blurRadius: 8,
                                spreadRadius: -2,
                                offset: const Offset(0, 2),
                              ),
                            ],
                          ),
                          child: Stack(
                            alignment: Alignment.center,
                            children: [
                              // Animated background pattern
                              AnimatedBuilder(
                                animation: _glowController,
                                builder: (context, child) {
                                  return CustomPaint(
                                    size: const Size(64, 64),
                                    painter: _IconPatternPainter(
                                      progress: _glowAnimation.value,
                                    ),
                                  );
                                },
                              ),
                              // Icon
                              const Icon(
                                Icons.show_chart_rounded,
                                color: Colors.white,
                                size: 32,
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                  const SizedBox(width: PremiumDesignSystem.spacingXL),
                  // Animated Quote with enhanced transitions
                  Expanded(
                    child: AnimatedSwitcher(
                      duration: const Duration(milliseconds: 600),
                      transitionBuilder: (child, animation) {
                        return FadeTransition(
                          opacity: animation,
                          child: SlideTransition(
                            position: Tween<Offset>(
                              begin: const Offset(0, 0.15),
                              end: Offset.zero,
                            ).animate(CurvedAnimation(
                              parent: animation,
                              curve: Curves.easeOutCubic,
                            )),
                            child: ScaleTransition(
                              scale: Tween<double>(begin: 0.95, end: 1.0).animate(
                                CurvedAnimation(
                                  parent: animation,
                                  curve: Curves.easeOutCubic,
                                ),
                              ),
                              child: child,
                            ),
                          ),
                        );
                      },
                      child: Text(
                        widget.quotes[_currentIndex],
                        key: ValueKey<int>(_currentIndex),
                        style: PremiumDesignSystem.getHeading3(isDark).copyWith(
                          fontWeight: FontWeight.w700,
                          letterSpacing: -0.5,
                          fontSize: 20,
                          height: 1.3,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    )
        .animate()
        .fadeIn(duration: 600.ms, curve: Curves.easeOut)
        .slideY(begin: -0.1, end: 0, duration: 600.ms, curve: Curves.easeOutCubic)
        .scale(
          begin: const Offset(0.95, 0.95),
          end: const Offset(1, 1),
          duration: 600.ms,
          curve: Curves.easeOutCubic,
        );
  }
}

/// Custom painter for animated icon background pattern
class _IconPatternPainter extends CustomPainter {
  final double progress;

  _IconPatternPainter({required this.progress});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5
      ..color = Colors.white.withValues(alpha: 0.3 * progress);

    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 3;

    // Draw animated circular pattern
    for (int i = 0; i < 3; i++) {
      final angle = (i * 2 * math.pi / 3) + (progress * 2 * math.pi);
      final x = center.dx + radius * math.cos(angle);
      final y = center.dy + radius * math.sin(angle);
      
      canvas.drawCircle(
        Offset(x, y),
        2 + (progress * 2),
        paint..color = Colors.white.withValues(alpha: 0.4 * progress),
      );
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}

