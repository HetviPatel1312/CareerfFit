import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../design/premium_design_system.dart';

/// Premium action button with advanced animations, hover effects, and gradient icon
class PremiumActionButton extends StatefulWidget {
  final String label;
  final IconData icon;
  final VoidCallback onTap;
  final List<Color> gradientColors;
  final int animationDelay;

  const PremiumActionButton({
    super.key,
    required this.label,
    required this.icon,
    required this.onTap,
    this.gradientColors = const [
      PremiumDesignSystem.accentPrimary,
      PremiumDesignSystem.accentSecondary,
    ],
    this.animationDelay = 0,
  });

  @override
  State<PremiumActionButton> createState() => _PremiumActionButtonState();
}

class _PremiumActionButtonState extends State<PremiumActionButton>
    with TickerProviderStateMixin {
  late AnimationController _tapController;
  late AnimationController _hoverController;
  late AnimationController _glowController;
  late AnimationController _iconPulseController;
  late Animation<double> _scaleAnimation;
  late Animation<double> _hoverAnimation;
  late Animation<double> _glowAnimation;
  late Animation<double> _iconPulseAnimation;
  bool _isHovered = false;

  @override
  void initState() {
    super.initState();
    
    // Tap animation
    _tapController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 150),
    );
    _scaleAnimation = Tween<double>(begin: 1.0, end: 0.95).animate(
      CurvedAnimation(parent: _tapController, curve: Curves.easeInOut),
    );
    
    // Hover animation
    _hoverController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300),
    );
    _hoverAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _hoverController, curve: Curves.easeOutCubic),
    );
    
    // Glow animation
    _glowController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2000),
    )..repeat(reverse: true);
    _glowAnimation = Tween<double>(begin: 0.4, end: 0.8).animate(
      CurvedAnimation(parent: _glowController, curve: Curves.easeInOut),
    );
    
    // Icon pulse animation
    _iconPulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    )..repeat(reverse: true);
    _iconPulseAnimation = Tween<double>(begin: 1.0, end: 1.1).animate(
      CurvedAnimation(parent: _iconPulseController, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _tapController.dispose();
    _hoverController.dispose();
    _glowController.dispose();
    _iconPulseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final primaryColor = widget.gradientColors[0];
    
    return MouseRegion(
      onEnter: (_) {
        setState(() => _isHovered = true);
        _hoverController.forward();
      },
      onExit: (_) {
        setState(() => _isHovered = false);
        _hoverController.reverse();
      },
      child: GestureDetector(
        onTapDown: (_) => _tapController.forward(),
        onTapUp: (_) {
          _tapController.reverse();
          widget.onTap();
        },
        onTapCancel: () => _tapController.reverse(),
        child: AnimatedBuilder(
          animation: Listenable.merge([
            _scaleAnimation,
            _hoverAnimation,
            _glowAnimation,
            _iconPulseAnimation,
          ]),
          builder: (context, child) {
            return Transform.scale(
              scale: _scaleAnimation.value * (1.0 + (_hoverAnimation.value * 0.02)),
              child: Container(
                padding: const EdgeInsets.all(PremiumDesignSystem.spacingLG),
                decoration: PremiumDesignSystem.getCardDecoration(
                  isDark,
                  borderRadius: PremiumDesignSystem.radiusXL,
                  elevated: true,
                ).copyWith(
                  color: isDark
                    ? PremiumDesignSystem.darkSurface
                    : PremiumDesignSystem.lightSurface,
                  border: Border.all(
                    color: primaryColor.withValues(
                      alpha: _hoverAnimation.value * (isDark ? 0.5 : 0.3) + 
                             (isDark ? 0.2 : 0.1),
                    ),
                    width: 1 + (_hoverAnimation.value * 0.5),
                  ),
                  boxShadow: [
                    ...PremiumDesignSystem.getShadowMedium(isDark),
                    // Animated glow shadow
                    BoxShadow(
                      color: primaryColor.withValues(
                        alpha: _glowAnimation.value * (isDark ? 0.25 : 0.12),
                      ),
                      blurRadius: 16 + (_glowAnimation.value * 8),
                      spreadRadius: -2,
                      offset: const Offset(0, 4),
                    ),
                    // Hover shadow enhancement
                    if (_isHovered)
                      BoxShadow(
                        color: primaryColor.withValues(
                          alpha: isDark ? 0.2 : 0.1,
                        ),
                        blurRadius: 24,
                        spreadRadius: -4,
                        offset: const Offset(0, 8),
                      ),
                  ],
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Premium animated icon container
                    Transform.scale(
                      scale: _iconPulseAnimation.value,
                      child: Container(
                        width: 56,
                        height: 56,
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [
                              widget.gradientColors[0],
                              widget.gradientColors.length > 1
                                ? widget.gradientColors[1]
                                : widget.gradientColors[0],
                              widget.gradientColors[0].withValues(alpha: 0.8),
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
                              color: primaryColor.withValues(
                                alpha: _glowAnimation.value * (isDark ? 0.6 : 0.4),
                              ),
                              blurRadius: 12 + (_glowAnimation.value * 8),
                              spreadRadius: 2,
                              offset: const Offset(0, 4),
                            ),
                            BoxShadow(
                              color: primaryColor.withValues(alpha: 0.3),
                              blurRadius: 8,
                              spreadRadius: -2,
                              offset: const Offset(0, 2),
                            ),
                          ],
                        ),
                        child: Icon(
                          widget.icon,
                          color: Colors.white,
                          size: 28,
                        ),
                      ),
                    ),
                    const SizedBox(height: PremiumDesignSystem.spacingMD),
                    // Label with hover effect
                    AnimatedDefaultTextStyle(
                      duration: const Duration(milliseconds: 200),
                      style: PremiumDesignSystem.getBodyMedium(isDark).copyWith(
                        fontWeight: _isHovered ? FontWeight.w700 : FontWeight.w600,
                        color: _isHovered
                          ? primaryColor
                          : (isDark
                              ? PremiumDesignSystem.darkTextPrimary
                              : PremiumDesignSystem.lightTextPrimary),
                      ),
                      child: Text(
                        widget.label,
                        textAlign: TextAlign.center,
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    )
        .animate()
        .fadeIn(
          delay: (widget.animationDelay * 100).ms,
          duration: 500.ms,
          curve: Curves.easeOut,
        )
        .slideY(
          begin: 0.15,
          end: 0,
          delay: (widget.animationDelay * 100).ms,
          duration: 500.ms,
          curve: Curves.easeOutCubic,
        )
        .scale(
          begin: const Offset(0.9, 0.9),
          end: const Offset(1, 1),
          delay: (widget.animationDelay * 100).ms,
          duration: 500.ms,
          curve: Curves.easeOutCubic,
        );
  }
}

