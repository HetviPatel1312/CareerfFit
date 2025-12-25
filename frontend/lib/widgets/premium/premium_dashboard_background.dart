import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../../design/premium_design_system.dart';

/// Premium animated background with geometric patterns and gradients
class PremiumDashboardBackground extends StatefulWidget {
  final Widget child;

  const PremiumDashboardBackground({
    super.key,
    required this.child,
  });

  @override
  State<PremiumDashboardBackground> createState() => _PremiumDashboardBackgroundState();
}

class _PremiumDashboardBackgroundState extends State<PremiumDashboardBackground>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 20),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Stack(
      children: [
        // Base gradient background
        Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: isDark
                ? [
                    PremiumDesignSystem.darkBackgroundPrimary,
                    PremiumDesignSystem.darkBackgroundSecondary,
                    PremiumDesignSystem.darkBackgroundTertiary,
                  ]
                : [
                    PremiumDesignSystem.lightBackgroundPrimary,
                    PremiumDesignSystem.lightBackgroundSecondary,
                    PremiumDesignSystem.lightBackgroundTertiary,
                  ],
            ),
          ),
        ),
        
        // Animated gradient orbs
        AnimatedBuilder(
          animation: _controller,
          builder: (context, child) {
            return CustomPaint(
              painter: _PremiumBackgroundPainter(
                isDark: isDark,
                animationValue: _controller.value,
              ),
              size: Size.infinite,
            );
          },
        ),
        
        // Subtle overlay gradient for depth
        Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                Colors.transparent,
                (isDark 
                  ? PremiumDesignSystem.darkBackgroundPrimary 
                  : PremiumDesignSystem.lightBackgroundPrimary).withValues(alpha: 0.3),
              ],
            ),
          ),
        ),
        
        // Content
        widget.child,
      ],
    );
  }
}

class _PremiumBackgroundPainter extends CustomPainter {
  final bool isDark;
  final double animationValue;

  _PremiumBackgroundPainter({
    required this.isDark,
    required this.animationValue,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..style = PaintingStyle.fill
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 80);

    // Animated gradient orbs
    final orb1X = size.width * 0.2 + math.sin(animationValue * 2 * math.pi) * 50;
    final orb1Y = size.height * 0.15 + math.cos(animationValue * 2 * math.pi) * 30;
    final orb1Radius = 120 + math.sin(animationValue * 2 * math.pi) * 20;

    final orb2X = size.width * 0.8 + math.cos(animationValue * 2 * math.pi) * 40;
    final orb2Y = size.height * 0.3 + math.sin(animationValue * 2 * math.pi) * 50;
    final orb2Radius = 100 + math.cos(animationValue * 2 * math.pi) * 15;

    final orb3X = size.width * 0.5 + math.sin(animationValue * 3 * math.pi) * 60;
    final orb3Y = size.height * 0.7 + math.cos(animationValue * 3 * math.pi) * 40;
    final orb3Radius = 90 + math.sin(animationValue * 3 * math.pi) * 25;

    // Orb 1 - Indigo/Purple (Top Left)
    paint.shader = RadialGradient(
      colors: [
        PremiumDesignSystem.accentPrimary.withValues(alpha: isDark ? 0.2 : 0.12),
        PremiumDesignSystem.accentPrimary.withValues(alpha: isDark ? 0.1 : 0.05),
        PremiumDesignSystem.accentPrimary.withValues(alpha: 0),
      ],
      stops: const [0.0, 0.5, 1.0],
    ).createShader(
      Rect.fromCircle(center: Offset(orb1X, orb1Y), radius: orb1Radius),
    );
    canvas.drawCircle(Offset(orb1X, orb1Y), orb1Radius, paint);

    // Orb 2 - Blue (Top Right)
    paint.shader = RadialGradient(
      colors: [
        PremiumDesignSystem.accentBlue.withValues(alpha: isDark ? 0.18 : 0.1),
        PremiumDesignSystem.accentBlue.withValues(alpha: isDark ? 0.08 : 0.04),
        PremiumDesignSystem.accentBlue.withValues(alpha: 0),
      ],
      stops: const [0.0, 0.5, 1.0],
    ).createShader(
      Rect.fromCircle(center: Offset(orb2X, orb2Y), radius: orb2Radius),
    );
    canvas.drawCircle(Offset(orb2X, orb2Y), orb2Radius, paint);

    // Orb 3 - Purple (Bottom Center)
    paint.shader = RadialGradient(
      colors: [
        const Color(0xFF8B5CF6).withValues(alpha: isDark ? 0.15 : 0.08),
        const Color(0xFF8B5CF6).withValues(alpha: isDark ? 0.07 : 0.03),
        const Color(0xFF8B5CF6).withValues(alpha: 0),
      ],
      stops: const [0.0, 0.5, 1.0],
    ).createShader(
      Rect.fromCircle(center: Offset(orb3X, orb3Y), radius: orb3Radius),
    );
    canvas.drawCircle(Offset(orb3X, orb3Y), orb3Radius, paint);
    
    // Additional smaller orbs for depth
    final orb4X = size.width * 0.1 + math.cos(animationValue * 1.5 * math.pi) * 30;
    final orb4Y = size.height * 0.6 + math.sin(animationValue * 1.5 * math.pi) * 40;
    paint.shader = RadialGradient(
      colors: [
        PremiumDesignSystem.accentEmerald.withValues(alpha: isDark ? 0.1 : 0.05),
        PremiumDesignSystem.accentEmerald.withValues(alpha: 0),
      ],
    ).createShader(
      Rect.fromCircle(center: Offset(orb4X, orb4Y), radius: 60),
    );
    canvas.drawCircle(Offset(orb4X, orb4Y), 60, paint);

    // Subtle grid pattern with varying opacity
    final gridPaint = Paint()
      ..color = (isDark 
        ? PremiumDesignSystem.darkBorderPrimary 
        : PremiumDesignSystem.lightBorderPrimary).withValues(alpha: isDark ? 0.08 : 0.04)
      ..strokeWidth = 0.5;

    final gridSpacing = 60.0;
    for (double x = 0; x < size.width; x += gridSpacing) {
      final opacity = 0.5 + math.sin(x / size.width * math.pi) * 0.5;
      gridPaint.color = (isDark 
        ? PremiumDesignSystem.darkBorderPrimary 
        : PremiumDesignSystem.lightBorderPrimary).withValues(alpha: (isDark ? 0.08 : 0.04) * opacity);
      canvas.drawLine(
        Offset(x, 0),
        Offset(x, size.height),
        gridPaint,
      );
    }
    for (double y = 0; y < size.height; y += gridSpacing) {
      final opacity = 0.5 + math.cos(y / size.height * math.pi) * 0.5;
      gridPaint.color = (isDark 
        ? PremiumDesignSystem.darkBorderPrimary 
        : PremiumDesignSystem.lightBorderPrimary).withValues(alpha: (isDark ? 0.08 : 0.04) * opacity);
      canvas.drawLine(
        Offset(0, y),
        Offset(size.width, y),
        gridPaint,
      );
    }

    // Subtle geometric accent shapes
    final shapePaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5
      ..color = PremiumDesignSystem.accentPrimary.withValues(alpha: isDark ? 0.08 : 0.04);

    // Top right corner triangle
    final path1 = Path()
      ..moveTo(size.width * 0.88, size.height * 0.08)
      ..lineTo(size.width * 0.98, size.height * 0.08)
      ..lineTo(size.width * 0.98, size.height * 0.18)
      ..close();
    canvas.drawPath(path1, shapePaint);

    // Bottom left corner triangle
    final path2 = Path()
      ..moveTo(size.width * 0.02, size.height * 0.82)
      ..lineTo(size.width * 0.12, size.height * 0.82)
      ..lineTo(size.width * 0.12, size.height * 0.92)
      ..close();
    canvas.drawPath(path2, shapePaint);
    
    // Center decorative circle
    final circlePaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1
      ..color = PremiumDesignSystem.accentBlue.withValues(alpha: isDark ? 0.06 : 0.03);
    canvas.drawCircle(
      Offset(size.width * 0.5, size.height * 0.5),
      150,
      circlePaint,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}

