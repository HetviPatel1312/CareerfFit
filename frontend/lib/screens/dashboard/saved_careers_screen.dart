import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:career_pathway/utils/app_fonts.dart';
import 'package:go_router/go_router.dart';
import '../../providers/career_provider.dart';
import '../../widgets/premium/premium_pagination.dart';

class SavedCareersScreen extends StatefulWidget {
  const SavedCareersScreen({super.key});

  @override
  State<SavedCareersScreen> createState() => _SavedCareersScreenState();
}

class _SavedCareersScreenState extends State<SavedCareersScreen> {
  int _currentPage = 0;
  static const int _itemsPerPage = 10;
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final careerProvider =
          Provider.of<CareerProvider>(context, listen: false);
      careerProvider.loadBookmarkedCareers(); // Load only bookmarked careers
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: Consumer<CareerProvider>(
        builder: (context, careerProvider, child) {
          if (careerProvider.isGlobalLoading) {
            return const Center(
              child: CircularProgressIndicator(
                valueColor: AlwaysStoppedAnimation<Color>(Color(0xFF6C63FF)),
              ),
            );
          }

          if (careerProvider.error != null) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(
                    Icons.error_outline,
                    size: 64,
                    color: Colors.red,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Error loading saved careers',
                    style: AppFonts.outfit(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: Theme.of(context).textTheme.bodyLarge?.color,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    careerProvider.error!,
                    textAlign: TextAlign.center,
                    style: AppFonts.inter(
                      fontSize: 14,
                      color: Theme.of(context).brightness == Brightness.dark
                          ? Colors.white70
                          : Colors.grey[600],
                    ),
                  ),
                  const SizedBox(height: 24),
                  ElevatedButton(
                    onPressed: () {
                      careerProvider.clearError();
                      careerProvider.loadBookmarkedCareers();
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Theme.of(context).colorScheme.primary,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 32,
                        vertical: 16,
                      ),
                    ),
                    child: Text(
                      'Retry',
                      style: AppFonts.inter(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            );
          }

          if (careerProvider.bookmarkedCareers.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.bookmark_border,
                    size: 80,
                    color: Theme.of(context).brightness == Brightness.dark
                        ? Colors.white.withValues(alpha: 0.3)
                        : Colors.grey.withValues(alpha: 0.3),
                  ),
                  const SizedBox(height: 24),
                  Text(
                    'No Saved Careers',
                    style: AppFonts.outfit(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: Theme.of(context).textTheme.bodyLarge?.color,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'Start adding careers to your dashboard',
                    style: AppFonts.inter(
                      fontSize: 14,
                      color: Theme.of(context).brightness == Brightness.dark
                          ? Colors.white70
                          : Colors.grey[600],
                    ),
                  ),
                ],
              ),
            );
          }

          // Pagination calculation
          final totalPages = (careerProvider.bookmarkedCareers.length / _itemsPerPage).ceil();
          final startIndex = _currentPage * _itemsPerPage;
          final endIndex = (startIndex + _itemsPerPage).clamp(0, careerProvider.bookmarkedCareers.length);
          final paginatedList = careerProvider.bookmarkedCareers.sublist(startIndex, endIndex);

          // Reset to page 0 if current page is out of bounds
          if (_currentPage >= totalPages && totalPages > 0) {
            WidgetsBinding.instance.addPostFrameCallback((_) {
              setState(() => _currentPage = 0);
            });
          }

          return Column(
            children: [
              // Header
              Container(
                padding: const EdgeInsets.all(24),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: Theme.of(context).brightness == Brightness.dark
                              ? [const Color(0xFF6C63FF), const Color(0xFF5A52D5)]
                              : [Theme.of(context).colorScheme.primary.withValues(alpha: 0.8), Theme.of(context).colorScheme.primary],
                        ),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(
                        Icons.bookmark,
                        color: Colors.white,
                        size: 24,
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Your Saved Careers',
                            style: AppFonts.outfit(
                              fontSize: 24,
                              fontWeight: FontWeight.bold,
                              color: Theme.of(context).textTheme.bodyLarge?.color,
                            ),
                          ),
                          Text(
                            'You have ${careerProvider.bookmarkedCareers.length} saved careers',
                            style: AppFonts.inter(
                              fontSize: 14,
                              color: Theme.of(context).brightness == Brightness.dark
                                  ? Colors.white70
                                  : Colors.grey[600],
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              // Career List
              Expanded(
                child: ListView.builder(
                  controller: _scrollController,
                  padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
                  itemCount: paginatedList.length,
                  itemBuilder: (context, index) {
                    final userCareer = paginatedList[index];
                    return _buildCareerCard(userCareer, careerProvider);
                  },
                ),
              ),

              // Pagination
              if (totalPages > 1)
                PremiumPagination(
                  currentPage: _currentPage,
                  totalPages: totalPages,
                  onPageChanged: (page) {
                    setState(() {
                      _currentPage = page;
                    });
                    // Scroll to top when page changes
                    if (_scrollController.hasClients) {
                      _scrollController.animateTo(
                        0,
                        duration: const Duration(milliseconds: 300),
                        curve: Curves.easeOut,
                      );
                    }
                  },
                  isDark: Theme.of(context).brightness == Brightness.dark,
                ),

              const SizedBox(height: 20),
            ],
          );
        },
      ),
    );
  }

  Widget _buildCareerCard(
      Map<String, dynamic> userCareer, CareerProvider careerProvider) {
    // Extract data from flat UserCareerResponse
    final careerId = userCareer['careerId'] as int?;
    final title = userCareer['title'] ?? 'Unknown Career';
    final category = userCareer['category'] ?? 'General';
    final matchScore = userCareer['matchScore'] as int? ?? 0;

    // Get category icon and color
    final categoryData = _getCategoryData(category);

    final isDark = Theme.of(context).brightness == Brightness.dark;
    
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: careerId != null
            ? () => context.push('/career/$careerId')
            : null,
        borderRadius: BorderRadius.circular(20),
        child: Container(
          margin: const EdgeInsets.only(bottom: 16),
          decoration: BoxDecoration(
            gradient: isDark
                ? LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      const Color(0xFF2D2D3A).withValues(alpha: 0.8),
                      const Color(0xFF1F1F2E).withValues(alpha: 0.8),
                    ],
                  )
                : null,
            color: isDark ? null : Colors.white,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: isDark
                  ? Colors.white.withValues(alpha: 0.1)
                  : Colors.grey.withValues(alpha: 0.2),
              width: 1,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: isDark ? 0.2 : 0.05),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Row(
              children: [
            // Career Icon
            Container(
              width: 60,
              height: 60,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: categoryData['gradient'] as List<Color>,
                ),
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: (categoryData['gradient'] as List<Color>)[0]
                        .withValues(alpha: 0.3),
                    blurRadius: 8,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Icon(
                categoryData['icon'] as IconData,
                color: Colors.white,
                size: 30,
              ),
            ),
            const SizedBox(width: 16),

            // Career Info
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: AppFonts.outfit(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Theme.of(context).textTheme.bodyLarge?.color,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    category,
                    style: AppFonts.inter(
                      fontSize: 13,
                      color: Theme.of(context).brightness == Brightness.dark
                          ? Colors.white60
                          : Colors.grey[600],
                    ),
                  ),
                  const SizedBox(height: 8),
                  // Match Score
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: _getMatchScoreGradient(matchScore),
                          ),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(
                              Icons.star,
                              color: Colors.white,
                              size: 16,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              '$matchScore% Match',
                              style: AppFonts.inter(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: Colors.white,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            // Remove Button
            Material(
              color: Colors.transparent,
              child: InkWell(
                onTap: careerId != null &&
                        !careerProvider.isCareerLoading(careerId)
                    ? () => _removeFromDashboard(careerId, careerProvider)
                    : null,
                borderRadius: BorderRadius.circular(8),
                child: Padding(
                  padding: const EdgeInsets.all(8),
                  child: careerProvider.isCareerLoading(careerId ?? 0)
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            valueColor: AlwaysStoppedAnimation<Color>(Colors.red),
                          ),
                        )
                      : const Icon(
                          Icons.delete_outline,
                          color: Colors.red,
                          size: 24,
                        ),
                ),
              ),
            ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _removeFromDashboard(
      int careerId, CareerProvider careerProvider) async {
    // Show confirmation dialog
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          backgroundColor: const Color(0xFF1E293B),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          title: Text(
            'Remove Bookmark?',
            style: AppFonts.outfit(
              fontSize: 18,
              fontWeight: FontWeight.w600,
              color: Colors.white,
            ),
          ),
          content: Text(
            'This career will be removed from your bookmarks.',
            style: AppFonts.inter(
              fontSize: 14,
              color: Colors.white70,
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: Text(
                'Cancel',
                style: AppFonts.inter(
                  fontSize: 14,
                  color: Colors.white70,
                ),
              ),
            ),
            TextButton(
              onPressed: () => Navigator.of(context).pop(true),
              child: Text(
                'Remove',
                style: AppFonts.inter(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: const Color(0xFF6C63FF),
                ),
              ),
            ),
          ],
        );
      },
    );

    // If user didn't confirm, return early
    if (confirmed != true) return;

    try {
      // Unbookmark the career (set isBookmarked = false)
      final success = await careerProvider.bookmarkCareer(careerId, false);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              success
                  ? 'Career removed from Bookmark'
                  : 'Failed to remove career',
              style: AppFonts.inter(),
            ),
            backgroundColor: success ? Colors.green : Colors.red,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10),
            ),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Error: ${e.toString()}',
              style: AppFonts.inter(),
            ),
            backgroundColor: Colors.red,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10),
            ),
          ),
        );
      }
    }
  }

  Map<String, dynamic> _getCategoryData(String category) {
    final categoryLower = category.toLowerCase();

    if (categoryLower.contains('tech') || categoryLower.contains('software')) {
      return {
        'icon': Icons.computer,
        'gradient': [const Color(0xFF6C63FF), const Color(0xFF5A52D5)],
      };
    } else if (categoryLower.contains('business') ||
        categoryLower.contains('management')) {
      return {
        'icon': Icons.business_center,
        'gradient': [const Color(0xFFFF6B6B), const Color(0xFFEE5A6F)],
      };
    } else if (categoryLower.contains('design') ||
        categoryLower.contains('creative')) {
      return {
        'icon': Icons.palette,
        'gradient': [const Color(0xFFFFD93D), const Color(0xFFFFC107)],
      };
    } else if (categoryLower.contains('health') ||
        categoryLower.contains('medical')) {
      return {
        'icon': Icons.local_hospital,
        'gradient': [const Color(0xFF4ECDC4), const Color(0xFF44A08D)],
      };
    } else if (categoryLower.contains('education') ||
        categoryLower.contains('teaching')) {
      return {
        'icon': Icons.school,
        'gradient': [const Color(0xFF95E1D3), const Color(0xFF38B2AC)],
      };
    } else {
      return {
        'icon': Icons.work,
        'gradient': [const Color(0xFF9D84B7), const Color(0xFF7B68A6)],
      };
    }
  }

  List<Color> _getMatchScoreGradient(int score) {
    if (score >= 80) {
      return [const Color(0xFF4CAF50), const Color(0xFF45A049)]; // Green
    } else if (score >= 60) {
      return [const Color(0xFFFFB74D), const Color(0xFFFFA726)]; // Orange
    } else {
      return [const Color(0xFFFF7043), const Color(0xFFFF5722)]; // Red
    }
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }
}
