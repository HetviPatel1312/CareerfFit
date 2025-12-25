import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:career_pathway/utils/app_fonts.dart';

class HelpBottomSheet extends StatelessWidget {
  final String title;
  final List<HelpSection> sections;
  final bool isDark;

  const HelpBottomSheet({
    super.key,
    required this.title,
    required this.sections,
    required this.isDark,
  });

  static void show(BuildContext context, {required String title, required List<HelpSection> sections, required bool isDark}) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (context) => HelpBottomSheet(title: title, sections: sections, isDark: isDark),
    );
  }

  @override
  Widget build(BuildContext context) {
    // Colors
    final bgColor = isDark ? const Color(0xFF1E293B).withValues(alpha: 0.95) : Colors.white.withValues(alpha: 0.95);
    final titleColor = isDark ? Colors.white : const Color(0xFF0F172A);
    final headingColor = isDark ? const Color(0xFF818CF8) : const Color(0xFF4F46E5);
    final textColor = isDark ? Colors.white70 : const Color(0xFF475569);
    final dividerColor = isDark ? Colors.white10 : Colors.black12;

    return BackdropFilter(
      filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
      child: Container(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.of(context).size.height * 0.85,
        ),
        decoration: BoxDecoration(
          color: bgColor,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(32)),
          border: Border.all(color: Colors.white.withValues(alpha: 0.1)),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.2),
              blurRadius: 20,
              offset: const Offset(0, -5),
            )
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Handle
            const SizedBox(height: 12),
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: isDark ? Colors.white24 : Colors.black12,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            
            // Header
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 24, 24, 0),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: isDark ? const Color(0xFF6366F1).withValues(alpha: 0.2) : const Color(0xFF6366F1).withValues(alpha: 0.1),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(Icons.help_outline_rounded, color: headingColor, size: 24),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Text(
                      title,
                      style: AppFonts.outfit(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                        color: titleColor,
                      ),
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: Icon(Icons.close_rounded, color: textColor),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            Divider(color: dividerColor, height: 1),

            // Content
            Flexible(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: sections.map((section) {
                    final hasAction = section.onTap != null;
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 24),
                      child: hasAction
                          ? InkWell(
                              onTap: section.onTap,
                              borderRadius: BorderRadius.circular(12),
                              child: Container(
                                padding: const EdgeInsets.all(16),
                                decoration: BoxDecoration(
                                  color: isDark 
                                      ? Colors.white.withValues(alpha: 0.05)
                                      : Colors.black.withValues(alpha: 0.03),
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(
                                    color: headingColor.withValues(alpha: 0.3),
                                    width: 1,
                                  ),
                                ),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    if (section.heading != null)
                                      Padding(
                                        padding: const EdgeInsets.only(bottom: 8),
                                        child: Row(
                                          children: [
                                            if (section.icon != null) ...[
                                              Icon(section.icon, size: 18, color: headingColor),
                                              const SizedBox(width: 8),
                                            ],
                                            Expanded(
                                              child: Text(
                                                section.heading!,
                                                style: AppFonts.inter(
                                                  fontSize: 16,
                                                  fontWeight: FontWeight.w600,
                                                  color: titleColor,
                                                ),
                                              ),
                                            ),
                                            Icon(
                                              Icons.arrow_forward_ios_rounded,
                                              size: 16,
                                              color: headingColor,
                                            ),
                                          ],
                                        ),
                                      ),
                                    Text(
                                      section.body,
                                      style: AppFonts.inter(
                                        fontSize: 14,
                                        height: 1.6,
                                        color: textColor,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            )
                          : Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                if (section.heading != null)
                                  Padding(
                                    padding: const EdgeInsets.only(bottom: 8),
                                    child: Row(
                                      children: [
                                        if (section.icon != null) ...[
                                          Icon(section.icon, size: 18, color: headingColor),
                                          const SizedBox(width: 8),
                                        ],
                                        Text(
                                          section.heading!,
                                          style: AppFonts.inter(
                                            fontSize: 16,
                                            fontWeight: FontWeight.w600,
                                            color: titleColor,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                Text(
                                  section.body,
                                  style: AppFonts.inter(
                                    fontSize: 14,
                                    height: 1.6,
                                    color: textColor,
                                  ),
                                ),
                              ],
                            ),
                    );
                  }).toList(),
                ),
              ),
            ),
            
            // Footer Action (Optional)
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 0, 24, 32),
              child: SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () => Navigator.pop(context),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF6366F1),
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                    elevation: 0,
                  ),
                  child: Text(
                    'Got it!',
                    style: AppFonts.inter(fontWeight: FontWeight.w600),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class HelpSection {
  final String? heading;
  final String body;
  final IconData? icon;
  final VoidCallback? onTap;

  const HelpSection({
    this.heading,
    required this.body,
    this.icon,
    this.onTap,
  });
}
