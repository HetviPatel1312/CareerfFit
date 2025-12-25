// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:go_router/go_router.dart';
import 'package:career_pathway/utils/app_fonts.dart';
import '../../providers/questionnaire_provider.dart';
import '../../providers/career_provider.dart';
import '../../models/career_recommendation.dart';
import '../../widgets/premium/premium_pagination.dart';

class CareersScreen extends StatefulWidget {
  const CareersScreen({super.key});

  @override
  State<CareersScreen> createState() => _CareersScreenState();
}

class _CareersScreenState extends State<CareersScreen> {
  String _currentSort = 'newest'; // 'newest', 'oldest', 'az'
  int _currentPage = 0;
  static const int _itemsPerPage = 10;
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final provider =
          Provider.of<QuestionnaireProvider>(context, listen: false);
      // Always reload to ensure data matches the current user
      provider.loadRecommendations();
    });
  }

  @override
  Widget build(BuildContext context) {
    // Determine theme colors
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final primaryColor = const Color(0xFF6366F1);

    return Scaffold(
      backgroundColor: Colors.transparent, // Handled by MainLayout
      body: Consumer2<QuestionnaireProvider, CareerProvider>(
        builder: (context, questionnaireProvider, careerProvider, child) {
          if (questionnaireProvider.isLoading) {
            return Center(
              child: CircularProgressIndicator(
                valueColor: AlwaysStoppedAnimation<Color>(primaryColor),
              ),
            );
          }

          if (questionnaireProvider.error != null) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                   Icon(
                    Icons.error_outline,
                    size: 64,
                    color: Colors.red.withValues(alpha: 0.8),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Error loading career suggestions',
                    style: AppFonts.outfit(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: isDark ? Colors.white : Colors.black87,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    questionnaireProvider.error!,
                    textAlign: TextAlign.center,
                    style: AppFonts.inter(
                      fontSize: 14,
                      color: isDark ? Colors.white70 : Colors.grey[600],
                    ),
                  ),
                  const SizedBox(height: 24),
                  ElevatedButton(
                    onPressed: () {
                      questionnaireProvider.clearError();
                      questionnaireProvider.loadRecommendations();
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: primaryColor,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                    ),
                    child: const Text('Retry'),
                  ),
                ],
              ),
            );
          }

          if (questionnaireProvider.recommendations.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.search_off,
                    size: 64,
                    color: isDark ? Colors.grey : Colors.grey[400],
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'No career suggestions available',
                    style: AppFonts.outfit(
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                      color: isDark ? Colors.white70 : Colors.grey[700],
                    ),
                  ),
                ],
              ),
            );
          }

          // Create a copy of the list to sort
          var sortedList = List<CareerRecommendation>.from(questionnaireProvider.recommendations);
          
          // Apply Sorting
          if (_currentSort == 'az') {
            sortedList.sort((a, b) => a.title.toLowerCase().compareTo(b.title.toLowerCase()));
          } else if (_currentSort == 'oldest') {
             sortedList = sortedList.reversed.toList();
          }

          // Pagination calculation
          final totalPages = (sortedList.length / _itemsPerPage).ceil();
          final startIndex = _currentPage * _itemsPerPage;
          final endIndex = (startIndex + _itemsPerPage).clamp(0, sortedList.length);
          final paginatedList = sortedList.sublist(startIndex, endIndex);

          // Reset to page 0 if current page is out of bounds
          if (_currentPage >= totalPages && totalPages > 0) {
            WidgetsBinding.instance.addPostFrameCallback((_) {
              setState(() => _currentPage = 0);
            });
          }

          return CustomScrollView(
            controller: _scrollController,
            slivers: [
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    children: [
                      Text(
                        'Your Career Matches',
                        style: AppFonts.outfit(
                              fontSize: 28,
                              fontWeight: FontWeight.bold,
                              color: isDark ? Colors.white : Colors.black87,
                            ),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Discover the paths best suited for you.',
                        style: AppFonts.inter(
                              color: isDark ? Colors.white70 : Colors.grey[600],
                              fontSize: 15,
                            ),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 24),
                      
                      // Sorting Controls
                      Container(
                        height: 48,
                        decoration: BoxDecoration(
                          color: isDark ? Colors.white.withValues(alpha: 0.05) : Colors.grey[100],
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                            color: isDark ? Colors.white.withValues(alpha: 0.05) : Colors.grey.withValues(alpha: 0.2),
                          ),
                        ),
                        child: Row(
                          children: [
                            _buildSortOption('Newest', 'newest'),
                            _buildSortIndicator(),
                            _buildSortOption('Oldest', 'oldest'),
                            _buildSortIndicator(),
                            _buildSortOption('A-Z', 'az'),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              SliverPadding(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
                sliver: SliverList(
                  delegate: SliverChildBuilderDelegate(
                    (context, index) {
                      final recommendation = paginatedList[index];
                      return _buildPremiumCareerCard(
                          context, recommendation, careerProvider, index);
                    },
                    childCount: paginatedList.length,
                  ),
                ),
              ),

              // Pagination
              if (totalPages > 1)
                SliverToBoxAdapter(
                  child: PremiumPagination(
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
                    isDark: isDark,
                  ),
                ),

              const SliverToBoxAdapter(
                child: SizedBox(height: 20),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildSortIndicator() {
    return Container(
      width: 1,
      height: 20,
      color: Theme.of(context).brightness == Brightness.dark 
          ? Colors.white10 
          : Colors.grey.withValues(alpha: 0.2),
    );
  }

  Widget _buildSortOption(String label, String value) {
    final isSelected = _currentSort == value;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final primaryColor = const Color(0xFF6366F1);

    return Expanded(
      child: GestureDetector(
        onTap: () {
          setState(() {
            _currentSort = value;
            _currentPage = 0; // Reset to first page when sorting changes
          });
        },
        child: Container(
          decoration: BoxDecoration(
            color: isSelected 
                ? (isDark ? primaryColor.withValues(alpha: 0.2) : primaryColor.withValues(alpha: 0.1))
                : Colors.transparent,
            borderRadius: BorderRadius.circular(16),
          ),
          alignment: Alignment.center,
          child: Text(
            label,
            style: AppFonts.inter(
              fontSize: 13,
              fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
              color: isSelected 
                  ? primaryColor
                  : (isDark ? Colors.white70 : Colors.grey[600]),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildPremiumCareerCard(
      BuildContext context,
      CareerRecommendation recommendation,
      CareerProvider careerProvider,
      int index) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final primaryColor = const Color(0xFF6366F1);
    final secondaryColor = const Color(0xFF8B5CF6);

    return Container(
      margin: const EdgeInsets.only(bottom: 20),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () {
            if (recommendation.careerId != null) {
              context.go('/career/${recommendation.careerId}');
            }
          },
          borderRadius: BorderRadius.circular(24),
          child: Ink(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: isDark
                  ? LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        const Color(0xFF1E293B).withValues(alpha: 0.95),
                        const Color(0xFF0F172A).withValues(alpha: 0.98),
                      ],
                    )
                  : const LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        Colors.white,
                        Color(0xFFF8FAFC),
                      ],
                    ),
              borderRadius: BorderRadius.circular(24),
              border: Border.all(
                color: isDark 
                    ? Colors.white.withValues(alpha: 0.08) 
                    : Colors.grey.withValues(alpha: 0.15),
              ),
              boxShadow: [
                BoxShadow(
                  color: isDark 
                      ? Colors.black.withValues(alpha: 0.3) 
                      : const Color(0xFF6366F1).withValues(alpha: 0.08),
                  blurRadius: 20,
                  offset: const Offset(0, 10),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header: Icon + Title + Match Score
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Icon Container
                    Container(
                      width: 52,
                      height: 52,
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [primaryColor, secondaryColor],
                        ),
                        borderRadius: BorderRadius.circular(16),
                        boxShadow: [
                          BoxShadow(
                            color: primaryColor.withValues(alpha: 0.4),
                            blurRadius: 12,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: Icon(
                        _getCareerIcon(recommendation.category),
                        color: Colors.white,
                        size: 26,
                      ),
                    ),
                    const SizedBox(width: 16),
                    
                    // Title and Category
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            recommendation.title,
                            style: AppFonts.outfit(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: isDark ? Colors.white : const Color(0xFF1E293B),
                              height: 1.2,
                            ),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 4),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                            decoration: BoxDecoration(
                              color: isDark ? Colors.white.withValues(alpha: 0.05) : Colors.grey[100],
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              recommendation.category,
                              style: AppFonts.inter(
                                fontSize: 11,
                                fontWeight: FontWeight.w500,
                                color: isDark ? Colors.white70 : Colors.grey[600],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),

                    // Match Badge
                    Container(
                      padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 10),
                      decoration: BoxDecoration(
                        color: _getMatchScoreColor(recommendation.matchScore ?? 0).withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: _getMatchScoreColor(recommendation.matchScore ?? 0).withValues(alpha: 0.3),
                          width: 1,
                        ),
                      ),
                      child: Column(
                        children: [
                          Text(
                            '${recommendation.matchScore ?? 0}%',
                            style: AppFonts.outfit(
                              fontSize: 14,
                              fontWeight: FontWeight.bold,
                              color: _getMatchScoreColor(recommendation.matchScore ?? 0),
                            ),
                          ),
                          Text(
                            'Match',
                            style: AppFonts.inter(
                              fontSize: 10,
                              color: _getMatchScoreColor(recommendation.matchScore ?? 0),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 20),

                // Stats Grid
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: isDark ? Colors.white.withValues(alpha: 0.03) : Colors.grey[50],
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: isDark ? Colors.white.withValues(alpha: 0.05) : Colors.grey.withValues(alpha: 0.1),
                    ),
                  ),
                  child: Row(
                    children: [
                      _buildMiniStat(
                        context,
                        Icons.payments_outlined,
                        recommendation.formattedSalary,
                        'Salary',
                        const Color(0xFF10B981),
                      ),
                      Container(
                        width: 1,
                        height: 30,
                        color: isDark ? Colors.white10 : Colors.grey.withValues(alpha: 0.2),
                      ),
                      _buildMiniStat(
                        context,
                        Icons.trending_up,
                        recommendation.demandLevel,
                        'Demand',
                        const Color(0xFF3B82F6),
                      ),
                      Container(
                        width: 1,
                        height: 30,
                        color: isDark ? Colors.white10 : Colors.grey.withValues(alpha: 0.2),
                      ),
                      _buildMiniStat(
                        context,
                        Icons.schedule,
                        '${recommendation.minimumLearningTimeMonths ?? 0}m',
                        'Duration',
                        const Color(0xFFF59E0B),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 20),

                // Button
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton(
                    onPressed: () {
                      if (recommendation.careerId != null) {
                        context.go('/career/${recommendation.careerId}');
                      }
                    },
                    style: OutlinedButton.styleFrom(
                      foregroundColor: primaryColor,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      side: BorderSide(
                        color: primaryColor.withValues(alpha: 0.3),
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          'View Career Path',
                          style: AppFonts.inter(
                            fontWeight: FontWeight.w600,
                            fontSize: 14,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Icon(Icons.arrow_forward_rounded, size: 16),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    ).animate().fadeIn(duration: 400.ms).slideY(begin: 0.1, end: 0);
  }

  Widget _buildMiniStat(BuildContext context, IconData icon, String value, String label, Color color) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    
    return Expanded(
      child: Column(
        children: [
          Icon(icon, size: 20, color: color),
          const SizedBox(height: 4),
          Text(
            value,
            textAlign: TextAlign.center,
            style: AppFonts.outfit(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: isDark ? Colors.white.withValues(alpha: 0.9) : const Color(0xFF1E293B),
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          Text(
            label,
            style: AppFonts.inter(
              fontSize: 10,
              color: isDark ? Colors.white54 : Colors.grey[500],
            ),
          ),
        ],
      ),
    );
  }

  IconData _getCareerIcon(String category) {
    final categoryLower = category.toLowerCase();
    
    if (categoryLower.contains('technology') || categoryLower.contains('software') || 
        categoryLower.contains('it') || categoryLower.contains('computer')) {
      return Icons.computer;
    }
    if (categoryLower.contains('design') || categoryLower.contains('graphic') || 
        categoryLower.contains('creative') || categoryLower.contains('art')) {
      return Icons.palette;
    }
    if (categoryLower.contains('marketing') || categoryLower.contains('sales')) {
      return Icons.campaign;
    }
    if (categoryLower.contains('health') || categoryLower.contains('medical')) {
      return Icons.medical_services;
    }
    if (categoryLower.contains('science') || categoryLower.contains('research')) {
      return Icons.science;
    }
    if (categoryLower.contains('education') || categoryLower.contains('teaching')) {
      return Icons.school;
    }
    if (categoryLower.contains('finance') || categoryLower.contains('accounting')) {
      return Icons.account_balance;
    }
    if (categoryLower.contains('business') || categoryLower.contains('management')) {
      return Icons.business_center;
    }
    if (categoryLower.contains('engineering')) {
      return Icons.engineering;
    }
    if (categoryLower.contains('data') || categoryLower.contains('analytics')) {
      return Icons.analytics;
    }
    if (categoryLower.contains('media') || categoryLower.contains('communication')) {
      return Icons.article;
    }
    if (categoryLower.contains('law') || categoryLower.contains('legal')) {
      return Icons.gavel;
    }
    if (categoryLower.contains('construction') || categoryLower.contains('architecture')) {
      return Icons.architecture;
    }
    return Icons.work;
  }

  Color _getMatchScoreColor(int score) {
    if (score >= 80) return const Color(0xFF10B981); // Green
    if (score >= 60) return const Color(0xFFF59E0B); // Amber
    return const Color(0xFFEF4444); // Red
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }
}
