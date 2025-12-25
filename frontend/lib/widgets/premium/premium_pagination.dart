import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../design/premium_design_system.dart';

/// Premium pagination widget with numeric-only page indicators
class PremiumPagination extends StatelessWidget {
  final int currentPage;
  final int totalPages;
  final Function(int) onPageChanged;
  final bool isDark;

  const PremiumPagination({
    super.key,
    required this.currentPage,
    required this.totalPages,
    required this.onPageChanged,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    if (totalPages <= 1) return const SizedBox.shrink();

    return Container(
      padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          // Previous button (left arrow)
          if (currentPage > 0)
            _buildPageButton(
              icon: Icons.chevron_left_rounded,
              onTap: () => onPageChanged(currentPage - 1),
              isDisabled: false,
            ),
          
          const SizedBox(width: 8),
          
          // Page numbers
          ..._buildPageNumbers(),
          
          const SizedBox(width: 8),
          
          // Next button (right arrow)
          if (currentPage < totalPages - 1)
            _buildPageButton(
              icon: Icons.chevron_right_rounded,
              onTap: () => onPageChanged(currentPage + 1),
              isDisabled: false,
            ),
        ],
      ),
    );
  }

  List<Widget> _buildPageNumbers() {
    List<Widget> pages = [];
    final int maxVisible = 5; // Maximum visible page numbers
    
    if (totalPages <= maxVisible) {
      // Show all pages if total is less than max
      for (int i = 0; i < totalPages; i++) {
        pages.add(_buildPageNumber(i));
        if (i < totalPages - 1) {
          pages.add(const SizedBox(width: 4));
        }
      }
    } else {
      // Show pages with ellipsis
      if (currentPage < 3) {
        // Show first 3, ellipsis, last page
        for (int i = 0; i < 3; i++) {
          pages.add(_buildPageNumber(i));
          pages.add(const SizedBox(width: 4));
        }
        pages.add(_buildEllipsis());
        pages.add(const SizedBox(width: 4));
        pages.add(_buildPageNumber(totalPages - 1));
      } else if (currentPage > totalPages - 4) {
        // Show first page, ellipsis, last 3
        pages.add(_buildPageNumber(0));
        pages.add(const SizedBox(width: 4));
        pages.add(_buildEllipsis());
        pages.add(const SizedBox(width: 4));
        for (int i = totalPages - 3; i < totalPages; i++) {
          pages.add(_buildPageNumber(i));
          if (i < totalPages - 1) {
            pages.add(const SizedBox(width: 4));
          }
        }
      } else {
        // Show first, ellipsis, current-1, current, current+1, ellipsis, last
        pages.add(_buildPageNumber(0));
        pages.add(const SizedBox(width: 4));
        pages.add(_buildEllipsis());
        pages.add(const SizedBox(width: 4));
        for (int i = currentPage - 1; i <= currentPage + 1; i++) {
          pages.add(_buildPageNumber(i));
          pages.add(const SizedBox(width: 4));
        }
        pages.add(_buildEllipsis());
        pages.add(const SizedBox(width: 4));
        pages.add(_buildPageNumber(totalPages - 1));
      }
    }

    return pages;
  }

  Widget _buildPageNumber(int page) {
    final isActive = page == currentPage;
    
    return GestureDetector(
      onTap: () => onPageChanged(page),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          gradient: isActive
              ? LinearGradient(
                  colors: [
                    PremiumDesignSystem.accentPrimary,
                    PremiumDesignSystem.accentSecondary,
                  ],
                )
              : null,
          color: isActive
              ? null
              : (isDark
                  ? PremiumDesignSystem.darkSurface
                  : PremiumDesignSystem.lightSurface),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isActive
                ? PremiumDesignSystem.accentPrimary.withValues(alpha: 0.3)
                : (isDark
                    ? PremiumDesignSystem.darkBorderPrimary
                    : PremiumDesignSystem.lightBorderPrimary),
            width: isActive ? 1.5 : 1,
          ),
          boxShadow: isActive
              ? [
                  BoxShadow(
                    color: PremiumDesignSystem.accentPrimary.withValues(alpha: 0.3),
                    blurRadius: 8,
                    spreadRadius: 0,
                    offset: const Offset(0, 2),
                  ),
                ]
              : PremiumDesignSystem.getShadowSoft(isDark),
        ),
        child: Center(
          child: Text(
            '${page + 1}',
            style: TextStyle(
              fontSize: 15,
              fontWeight: isActive ? FontWeight.w700 : FontWeight.w600,
              color: isActive
                  ? Colors.white
                  : (isDark
                      ? PremiumDesignSystem.darkTextPrimary
                      : PremiumDesignSystem.lightTextPrimary),
            ),
          ),
        ),
      ),
    )
        .animate(target: isActive ? 1 : 0)
        .scale(begin: const Offset(0.9, 0.9), end: const Offset(1.0, 1.0), duration: 200.ms)
        .then()
        .shimmer(duration: 1000.ms, color: Colors.white.withValues(alpha: 0.1));
  }

  Widget _buildPageButton({
    required IconData icon,
    required VoidCallback onTap,
    required bool isDisabled,
  }) {
    return GestureDetector(
      onTap: isDisabled ? null : onTap,
      child: Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          color: isDisabled
              ? (isDark
                  ? PremiumDesignSystem.darkSurface.withValues(alpha: 0.3)
                  : PremiumDesignSystem.lightSurface.withValues(alpha: 0.5))
              : (isDark
                  ? PremiumDesignSystem.darkSurface
                  : PremiumDesignSystem.lightSurface),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isDisabled
                ? (isDark
                    ? PremiumDesignSystem.darkBorderPrimary.withValues(alpha: 0.3)
                    : PremiumDesignSystem.lightBorderPrimary.withValues(alpha: 0.3))
                : (isDark
                    ? PremiumDesignSystem.darkBorderPrimary
                    : PremiumDesignSystem.lightBorderPrimary),
          ),
          boxShadow: isDisabled
              ? null
              : PremiumDesignSystem.getShadowSoft(isDark),
        ),
        child: Icon(
          icon,
          size: 24,
          color: isDisabled
              ? (isDark
                  ? PremiumDesignSystem.darkTextMuted
                  : PremiumDesignSystem.lightTextMuted)
              : (isDark
                  ? PremiumDesignSystem.darkTextPrimary
                  : PremiumDesignSystem.lightTextPrimary),
        ),
      ),
    ).animate().fadeIn(duration: 200.ms);
  }

  Widget _buildEllipsis() {
    return Container(
      width: 40,
      height: 40,
      alignment: Alignment.center,
      child: Text(
        '...',
        style: TextStyle(
          fontSize: 18,
          fontWeight: FontWeight.bold,
          color: isDark
              ? PremiumDesignSystem.darkTextMuted
              : PremiumDesignSystem.lightTextMuted,
        ),
      ),
    );
  }
}

