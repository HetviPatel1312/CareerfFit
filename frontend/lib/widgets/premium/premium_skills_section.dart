import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../design/premium_design_system.dart';

/// Premium skills section with gradient pill tags
class PremiumSkillsSection extends StatelessWidget {
  final List<String> skills;
  final String title;

  const PremiumSkillsSection({
    super.key,
    required this.skills,
    this.title = 'Your Skills',
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    
    return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: PremiumDesignSystem.spacingLG),
          child: Row(
            children: [
              Container(
                width: 3,
                height: 20,
                decoration: BoxDecoration(
                  gradient: PremiumDesignSystem.gradientIndigo(),
                  borderRadius: BorderRadius.circular(PremiumDesignSystem.radiusPill),
                ),
              ),
              const SizedBox(width: PremiumDesignSystem.spacingMD),
              Text(
                title,
                style: PremiumDesignSystem.getHeading3(isDark),
              ),
            ],
          ),
        ),
        const SizedBox(height: PremiumDesignSystem.spacingMD),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: PremiumDesignSystem.spacingLG),
          child: Wrap(
            spacing: PremiumDesignSystem.spacingSM,
            runSpacing: PremiumDesignSystem.spacingSM,
            children: skills.asMap().entries.map((entry) {
              final index = entry.key;
              final skill = entry.value;
              return _SkillPill(
                skill: skill,
                delay: index * 50,
                isDark: isDark,
              );
            }).toList(),
          ),
          ),
        ],
    ).animate().fadeIn(delay: 300.ms, duration: 500.ms);
  }
}

class _SkillPill extends StatefulWidget {
  final String skill;
  final int delay;
  final bool isDark;

  const _SkillPill({
    required this.skill,
    this.delay = 0,
    required this.isDark,
  });

  @override
  State<_SkillPill> createState() => _SkillPillState();
}

class _SkillPillState extends State<_SkillPill> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      child: Transform.translate(
        offset: Offset(0, _isHovered ? -2.0 : 0.0),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          curve: Curves.easeOutCubic,
          padding: const EdgeInsets.symmetric(
            horizontal: PremiumDesignSystem.spacingLG,
            vertical: PremiumDesignSystem.spacingMD,
          ),
          decoration: BoxDecoration(
            color: widget.isDark
              ? PremiumDesignSystem.darkSurfaceElevated
              : PremiumDesignSystem.lightSurface,
            borderRadius: BorderRadius.circular(PremiumDesignSystem.radiusPill),
            border: Border.all(
              color: _isHovered
                ? PremiumDesignSystem.accentPrimary
                : (widget.isDark 
                    ? PremiumDesignSystem.darkBorderPrimary
                    : PremiumDesignSystem.lightBorderPrimary),
              width: _isHovered ? 1.5 : 1,
            ),
            boxShadow: _isHovered
              ? PremiumDesignSystem.getShadowGlow(
                  PremiumDesignSystem.accentPrimary,
                  widget.isDark,
                )
              : PremiumDesignSystem.getShadowSoft(widget.isDark),
          ),
          child: Text(
            widget.skill,
            style: PremiumDesignSystem.getBodyMedium(widget.isDark).copyWith(
              fontWeight: FontWeight.w600,
              color: _isHovered
                ? PremiumDesignSystem.accentPrimary
                : (widget.isDark 
                    ? PremiumDesignSystem.darkTextSecondary
                    : PremiumDesignSystem.lightTextSecondary),
            ),
          ),
        ),
      ),
    ).animate()
        .fadeIn(delay: (widget.delay).ms, duration: 400.ms)
        .scale(begin: const Offset(0.8, 0.8), end: const Offset(1, 1), delay: (widget.delay).ms);
  }
}

