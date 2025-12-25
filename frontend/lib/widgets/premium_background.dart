import 'dart:math' as math;
import 'package:flutter/material.dart';

class PremiumBackground extends StatefulWidget {
  final bool isDark;
  const PremiumBackground({super.key, required this.isDark});

  @override
  State<PremiumBackground> createState() => _PremiumBackgroundState();
}

class _PremiumBackgroundState extends State<PremiumBackground> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  final List<_FloatingDetails> _items = [];

  final List<IconData> _icons = [
     Icons.code, Icons.gavel, Icons.palette, Icons.science, 
     Icons.psychology, Icons.video_camera_front, Icons.architecture,
     Icons.attach_money, Icons.flight, Icons.security, Icons.school,
     Icons.music_note, Icons.sports_basketball, Icons.mic, Icons.restaurant,
     Icons.local_hospital, Icons.handyman, Icons.computer
  ];

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: const Duration(seconds: 30))..repeat();
    final random = math.Random();
    
    for (int i = 0; i < 18; i++) {
      _items.add(_FloatingDetails(
        x: random.nextDouble(),
        y: random.nextDouble(),
        size: 15 + random.nextDouble() * 25,
        icon: _icons[random.nextInt(_icons.length)],
        speed: 0.02 + random.nextDouble() * 0.04,
        offset: random.nextDouble() * 2 * math.pi,
      ));
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Premium Dark/Light Background Colors
    final bgColor = widget.isDark ? const Color(0xFF0F172A) : const Color(0xFFF8FAFC);

    return Container(
      color: bgColor,
      child: Stack(
        children: [
          // 1. Ambient Glows (No Rectangular Borders)
          const _AmbientBackground(),

          // 2. Floating Icons
          AnimatedBuilder(
            animation: _controller,
            builder: (context, child) {
              return CustomPaint(
                size: Size.infinite,
                painter: _BackgroundPainter(_items, _controller.value, widget.isDark),
              );
            },
          ),
        ],
      ),
    );
  }
}

class _AmbientBackground extends StatelessWidget {
  const _AmbientBackground();

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Positioned(
          top: -200,
          left: -200,
          child: Container(
            width: 600,
            height: 600,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: RadialGradient(
                colors: [
                  const Color(0xFF6366F1).withValues(alpha: 0.25), 
                  Colors.transparent,
                ],
                stops: const [0.0, 0.7],
              ),
            ),
          ),
        ),
        Positioned(
          bottom: -200,
          right: -100,
          child: Container(
            width: 600,
            height: 600,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: RadialGradient(
                colors: [
                  const Color(0xFF8B5CF6).withValues(alpha: 0.25),
                  Colors.transparent,
                ],
                stops: const [0.0, 0.7],
              ),
            ),
          ),
        ),
        Align(
          alignment: Alignment.center,
          child: Container(
            width: 400,
            height: 400,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: RadialGradient(
                colors: [
                  Colors.blueAccent.withValues(alpha: 0.05),
                  Colors.transparent,
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _FloatingDetails {
  double x, y, size, speed, offset;
  IconData icon;
  _FloatingDetails({
    required this.x, required this.y, required this.size, 
    required this.icon, required this.speed, required this.offset
  });
}

class _BackgroundPainter extends CustomPainter {
  final List<_FloatingDetails> items;
  final double progress;
  final bool isDark;

  _BackgroundPainter(this.items, this.progress, this.isDark);

  @override
  void paint(Canvas canvas, Size size) {
    final iconColor = isDark ? Colors.white.withValues(alpha: 0.03) : Colors.black.withValues(alpha: 0.03);

    for (var item in items) {
      double dy = (item.y - (progress * item.speed)) % 1.0;
      if (dy < 0) dy += 1.0;
      double dx = item.x + math.sin((progress * math.pi * 2) + item.offset) * 0.02;
      final offset = Offset(dx * size.width, dy * size.height);
      
      final textPainter = TextPainter(
        text: TextSpan(
          text: String.fromCharCode(item.icon.codePoint),
          style: TextStyle(
            fontSize: item.size,
            fontFamily: item.icon.fontFamily,
            color: iconColor,
          ),
        ),
        textDirection: TextDirection.ltr,
      );
      textPainter.layout();
      textPainter.paint(canvas, offset);
    }
  }

  @override
  bool shouldRepaint(covariant _BackgroundPainter old) => true;
}
