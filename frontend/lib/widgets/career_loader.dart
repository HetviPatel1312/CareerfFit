import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'dart:async';

class CareerLoader extends StatefulWidget {
  const CareerLoader({super.key});

  @override
  State<CareerLoader> createState() => _CareerLoaderState();
}

class _CareerLoaderState extends State<CareerLoader> {
  int _currentMessageIndex = 0;
  int _currentIconIndex = 0;
  Timer? _messageTimer;
  Timer? _iconTimer;

  final List<String> _messages = [
    'Analyzing your profile...',
    'Finding perfect matches...',
    'Calculating compatibility...',
    'Exploring career paths...',
    'Matching your skills...',
    'Discovering opportunities...',
    'Almost there...',
  ];

  final List<IconData> _careerIcons = [
    Icons.work_outline,
    Icons.school_outlined,
    Icons.lightbulb_outline,
    Icons.track_changes_outlined,
    Icons.rocket_launch_outlined,
    Icons.psychology_outlined,
    Icons.trending_up_outlined,
  ];

  @override
  void initState() {
    super.initState();
    // Cycle through messages every 2 seconds
    _messageTimer = Timer.periodic(const Duration(seconds: 2), (timer) {
      if (mounted) {
        setState(() {
          _currentMessageIndex = (_currentMessageIndex + 1) % _messages.length;
        });
      }
    });

    // Cycle through icons every 1.5 seconds
    _iconTimer = Timer.periodic(const Duration(milliseconds: 1500), (timer) {
      if (mounted) {
        setState(() {
          _currentIconIndex = (_currentIconIndex + 1) % _careerIcons.length;
        });
      }
    });
  }

  @override
  void dispose() {
    _messageTimer?.cancel();
    _iconTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.transparent,
      elevation: 0,
      child: Container(
        padding: const EdgeInsets.all(32),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Color(0xFF1E3A8A),
              Color(0xFF3B82F6),
              Color(0xFF8B5CF6),
            ],
          ),
          borderRadius: BorderRadius.circular(24),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.3),
              blurRadius: 30,
              offset: const Offset(0, 10),
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Animated Icon Container
            Container(
              width: 120,
              height: 120,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white.withValues(alpha: 0.2),
                boxShadow: [
                  BoxShadow(
                    color: Colors.white.withValues(alpha: 0.3),
                    blurRadius: 20,
                    spreadRadius: 5,
                  ),
                ],
              ),
              child: Center(
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 500),
                  transitionBuilder: (Widget child, Animation<double> animation) {
                    return ScaleTransition(
                      scale: animation,
                      child: RotationTransition(
                        turns: animation,
                        child: child,
                      ),
                    );
                  },
                  child: Icon(
                    _careerIcons[_currentIconIndex],
                    key: ValueKey<int>(_currentIconIndex),
                    size: 60,
                    color: Colors.white,
                  ),
                ),
              ),
            )
                .animate(onPlay: (controller) => controller.repeat())
                .shimmer(
                  duration: 2000.ms,
                  color: Colors.white.withValues(alpha: 0.3),
                )
                .then()
                .shake(duration: 500.ms, hz: 2),

            const SizedBox(height: 32),

            // Animated Message - Fixed size container
            Container(
              height: 70,
              width: double.infinity,
              alignment: Alignment.center,
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 500),
                transitionBuilder: (Widget child, Animation<double> animation) {
                  return FadeTransition(
                    opacity: animation,
                    child: SlideTransition(
                      position: Tween<Offset>(
                        begin: const Offset(0, 0.3),
                        end: Offset.zero,
                      ).animate(animation),
                      child: child,
                    ),
                  );
                },
                child: Text(
                  _messages[_currentMessageIndex],
                  key: ValueKey<int>(_currentMessageIndex),
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w600,
                    color: Colors.white,
                    letterSpacing: 0.5,
                    height: 1.2,
                  ),
                  textAlign: TextAlign.center,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ),

            const SizedBox(height: 24),

            // Loading indicator
            SizedBox(
              width: 200,
              child: LinearProgressIndicator(
                backgroundColor: Colors.white.withValues(alpha: 0.2),
                valueColor: AlwaysStoppedAnimation<Color>(
                  Colors.white.withValues(alpha: 0.8),
                ),
                minHeight: 4,
                borderRadius: BorderRadius.circular(2),
              ),
            )
                .animate(onPlay: (controller) => controller.repeat())
                .shimmer(duration: 1500.ms),

            const SizedBox(height: 16),

            // Subtitle
            Text(
              'This may take a few moments',
              style: TextStyle(
                fontSize: 14,
                color: Colors.white.withValues(alpha: 0.8),
                fontWeight: FontWeight.w400,
              ),
              textAlign: TextAlign.center,
            ).animate().fadeIn(delay: 300.ms),
          ],
        ),
      ),
    );
  }
}
