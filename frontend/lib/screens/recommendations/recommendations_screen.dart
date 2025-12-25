import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:go_router/go_router.dart';
import '../../providers/questionnaire_provider.dart';
import '../../providers/career_provider.dart';
import '../../models/career_recommendation.dart';

class RecommendationsScreen extends StatefulWidget {
  const RecommendationsScreen({super.key});

  @override
  State<RecommendationsScreen> createState() => _RecommendationsScreenState();
}

class _RecommendationsScreenState extends State<RecommendationsScreen> {
  String _selectedCategory = 'All';
  final List<String> _categories = [
    'All',
    'Technology',
    'Business',
    'Finance',
    'Design',
    'Health'
  ];
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final provider =
          Provider.of<QuestionnaireProvider>(context, listen: false);
      if (provider.recommendations.isEmpty) {
        provider.loadRecommendations();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final textColor = Theme.of(context).textTheme.bodyLarge?.color ?? Colors.black;
    
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        title: Text(
          'Recommendations',
          style: TextStyle(
            color: textColor,
            fontWeight: FontWeight.bold,
          ),
        ),
        centerTitle: true,
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: textColor),
          onPressed: () {
            if (Navigator.of(context).canPop()) {
              Navigator.of(context).pop();
            } else {
              context.go('/dashboard');
            }
          },
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          if (Navigator.of(context).canPop()) {
            Navigator.of(context).pop();
          } else {
            context.go('/dashboard');
          }
        },
        backgroundColor: const Color(0xFF6366F1),
        icon: const Icon(Icons.dashboard, color: Colors.white),
        label: const Text('Dashboard', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
      body: Consumer2<QuestionnaireProvider, CareerProvider>(
        builder: (context, questionnaireProvider, careerProvider, child) {
          if (questionnaireProvider.isLoading) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          }

          if (questionnaireProvider.error != null) {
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
                    'Error loading recommendations',
                    style: Theme.of(context).textTheme.headlineSmall,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    questionnaireProvider.error!,
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                  const SizedBox(height: 24),
                  ElevatedButton(
                    onPressed: () {
                      questionnaireProvider.clearError();
                      questionnaireProvider.loadRecommendations();
                    },
                    child: const Text('Retry'),
                  ),
                ],
              ),
            );
          }

          if (questionnaireProvider.recommendations.isEmpty) {
            return const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.search_off,
                    size: 64,
                    color: Colors.grey,
                  ),
                  SizedBox(height: 16),
                  Text(
                    'No recommendations available',
                    style: TextStyle(fontSize: 18),
                  ),
                ],
              ),
            );
          }

          return SingleChildScrollView(
            child: Column(
              children: [
                // Header
                Container(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    children: [
                      const SizedBox(height: 8),
                      Text(
                        'Based on your assessment',
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                              color: Theme.of(context).brightness == Brightness.dark
                                  ? Colors.white.withValues(alpha: 0.6)
                                  : Colors.grey[600],
                            ),
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                ),

                // Filters
                Container(
                  height: 50,
                  margin: const EdgeInsets.only(bottom: 20),
                  child: ListView.separated(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    scrollDirection: Axis.horizontal,
                    itemCount: _categories.length,
                    separatorBuilder: (_, __) => const SizedBox(width: 8),
                    itemBuilder: (context, index) {
                      final category = _categories[index];
                      final isSelected = _selectedCategory == category;
                      final isDark = Theme.of(context).brightness == Brightness.dark;
                      
                      return ChoiceChip(
                        label: Text(category),
                        selected: isSelected,
                        onSelected: (selected) {
                          setState(() => _selectedCategory = category);
                        },
                        backgroundColor: isDark 
                            ? const Color(0xFF1E293B)
                            : Colors.grey[200],
                        selectedColor: Theme.of(context).colorScheme.primary,
                        labelStyle: TextStyle(
                          color: isSelected 
                              ? Colors.white 
                              : (isDark ? Colors.white70 : Colors.grey[700]),
                          fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(20),
                          side: BorderSide(
                            color: isSelected 
                                ? Colors.transparent 
                                : (isDark ? Colors.white10 : Colors.grey.withValues(alpha: 0.3)),
                          ),
                        ),
                      );
                    },
                  ),
                ),

                // Recommendations List
                ListView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  itemCount: questionnaireProvider.recommendations.length,
                  itemBuilder: (context, index) {
                    final recommendation = questionnaireProvider.recommendations[index];
                    // Filter Logic
                    if (_selectedCategory != 'All' && 
                        !recommendation.category.contains(_selectedCategory) &&
                        !recommendation.title.contains(_selectedCategory)) {
                       return const SizedBox.shrink(); 
                    }
                    
                    return _buildRecommendationCard(
                        recommendation, careerProvider, questionnaireProvider);
                  },
                ),
                const SizedBox(height: 80),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildRecommendationCard(
      CareerRecommendation recommendation,
      CareerProvider careerProvider,
      QuestionnaireProvider questionnaireProvider) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      child: Card(
        elevation: 4,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header Row - Title and Match Score
              Row(
                children: [
                  // Career Icon
                  Container(
                    width: 56,
                    height: 56,
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [
                          Color(0xFF6366F1),
                          Color(0xFF8B5CF6),
                        ],
                      ),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Icon(
                      _getCareerIcon(recommendation.category),
                      size: 28,
                      color: Colors.white,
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
                          style: Theme.of(context)
                              .textTheme
                              .titleLarge
                              ?.copyWith(
                                fontWeight: FontWeight.bold,
                              ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          recommendation.category,
                          style: Theme.of(context)
                              .textTheme
                              .bodyMedium
                              ?.copyWith(
                                color: Colors.grey[600],
                              ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(width: 12),

                  // Match Score Badge
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 14, vertical: 8),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          _getMatchScoreColor(recommendation.matchScore ?? 0),
                          _getMatchScoreColor(recommendation.matchScore ?? 0)
                              .withValues(alpha:  0.8),
                        ],
                      ),
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: [
                        BoxShadow(
                          color: _getMatchScoreColor(
                                  recommendation.matchScore ?? 0)
                              .withValues(alpha:  0.3),
                          blurRadius: 8,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: Text(
                      '${recommendation.matchScore ?? 0}%',
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 14,
                      ),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 20),

              // Stats Row - Salary, Demand, Duration
              Row(
                children: [
                  Expanded(
                    child: _buildStatChip(
                      Icons.attach_money,
                      recommendation.formattedSalary,
                      const Color(0xFF10B981),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _buildStatChip(
                      Icons.trending_up,
                      recommendation.demandLevel,
                      const Color(0xFF3B82F6),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _buildStatChip(
                      Icons.schedule,
                      '${recommendation.minimumLearningTimeMonths ?? 0} ${(recommendation.minimumLearningTimeMonths ?? 0) == 1 ? 'month' : 'months'}',
                      const Color(0xFFF59E0B),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 20),

              // Action Buttons
              Row(
                children: [
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: () {
                        if (recommendation.careerId != null) {
                          context.go('/career/${recommendation.careerId}');
                        } else {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('Career details not available'),
                              backgroundColor: Colors.orange,
                            ),
                          );
                        }
                      },
                      icon: const Icon(Icons.info_outline, size: 18),
                      label: const Text('View Details'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF1E293B),
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(20),
                          side: BorderSide(
                            color: Colors.white.withValues(alpha: 0.1),
                          ),
                        ),
                        elevation: 0,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: careerProvider.isCareerLoading(recommendation.careerId!)
                          ? null
                          : () =>
                              _addToDashboard(recommendation, careerProvider),
                      icon: careerProvider.isCareerLoading(recommendation.careerId!)
                          ? const SizedBox(
                              width: 16,
                              height: 16,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                valueColor: AlwaysStoppedAnimation<Color>(
                                    Colors.white),
                              ),
                            )
                          : const Icon(Icons.add, size: 18),
                      label: Text(careerProvider.isCareerLoading(recommendation.careerId!)
                          ? 'Adding...'
                          : 'Add to Bookmark'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF6366F1),
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(20),
                        ),
                        elevation: 0,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    )
        .animate()
        .fadeIn(
          delay: Duration(
              milliseconds: 100 *
                  questionnaireProvider.recommendations
                      .indexOf(recommendation)
                      .toInt()),
          duration: 600.ms,
        )
        .slideY(
          begin: 0.3,
          end: 0,
          delay: Duration(
              milliseconds: 100 *
                  questionnaireProvider.recommendations
                      .indexOf(recommendation)
                      .toInt()),
          duration: 600.ms,
          curve: Curves.easeOut,
        );
  }

  Widget _buildStatChip(IconData icon, String text, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
      decoration: BoxDecoration(
        color: color.withValues(alpha:  0.1),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: color.withValues(alpha:  0.3),
          width: 1,
        ),
      ),
      child: Column(
        children: [
          Icon(icon, size: 20, color: color),
          const SizedBox(height: 4),
          Text(
            text,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: color,
            ),
            textAlign: TextAlign.center,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }

  IconData _getCareerIcon(String category) {
    final categoryLower = category.toLowerCase();
    
    // Technology & IT
    if (categoryLower.contains('technology') || categoryLower.contains('software') || 
        categoryLower.contains('it') || categoryLower.contains('computer')) {
      return Icons.computer;
    }
    // Design & Creative
    if (categoryLower.contains('design') || categoryLower.contains('graphic') || 
        categoryLower.contains('creative') || categoryLower.contains('art')) {
      return Icons.palette;
    }
    // Marketing & Sales
    if (categoryLower.contains('marketing') || categoryLower.contains('sales') || 
        categoryLower.contains('advertising')) {
      return Icons.campaign;
    }
    // Healthcare & Medical
    if (categoryLower.contains('healthcare') || categoryLower.contains('medical') || 
        categoryLower.contains('health') || categoryLower.contains('clinical')) {
      return Icons.medical_services;
    }
    // Science & Research
    if (categoryLower.contains('science') || categoryLower.contains('research') || 
        categoryLower.contains('scientific')) {
      return Icons.science;
    }
    // Education & Teaching
    if (categoryLower.contains('education') || categoryLower.contains('teaching') || 
        categoryLower.contains('academic')) {
      return Icons.school;
    }
    // Finance & Accounting
    if (categoryLower.contains('finance') || categoryLower.contains('accounting') || 
        categoryLower.contains('banking')) {
      return Icons.account_balance;
    }
    // Business & Management
    if (categoryLower.contains('business') || categoryLower.contains('management') || 
        categoryLower.contains('executive')) {
      return Icons.business_center;
    }
    // Engineering
    if (categoryLower.contains('engineering') || categoryLower.contains('engineer')) {
      return Icons.engineering;
    }
    // Data & Analytics
    if (categoryLower.contains('data') || categoryLower.contains('analytics') || 
        categoryLower.contains('analyst')) {
      return Icons.analytics;
    }
    // Media & Communication
    if (categoryLower.contains('media') || categoryLower.contains('communication') || 
        categoryLower.contains('journalism')) {
      return Icons.article;
    }
    // Law & Legal
    if (categoryLower.contains('law') || categoryLower.contains('legal') || 
        categoryLower.contains('attorney')) {
      return Icons.gavel;
    }
    // Construction & Architecture
    if (categoryLower.contains('construction') || categoryLower.contains('architecture') || 
        categoryLower.contains('building')) {
      return Icons.architecture;
    }
    // Default
    return Icons.work;
  }

  Color _getMatchScoreColor(int score) {
    if (score >= 80) return Colors.green;
    if (score >= 60) return Colors.orange;
    return Colors.red;
  }

  Future<void> _addToDashboard(CareerRecommendation recommendation,
      CareerProvider careerProvider) async {
    if (recommendation.careerId == null) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Career ID not available'),
            backgroundColor: Colors.orange,
          ),
        );
      }
      return;
    }

    try {
      // Bookmark the career (backend will create UserCareer if needed)
      final bookmarked = await careerProvider.bookmarkCareer(
        recommendation.careerId!,
        true,
      );

      if (mounted && bookmarked) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Row(
              children: [
                const Icon(Icons.check_circle, color: Colors.white),
                const SizedBox(width: 8),
                Expanded(
                  child: Text('Added in Bookmark'),
                ),
              ],
            ),
            backgroundColor: Colors.green,
            duration: const Duration(seconds: 3),
          ),
        );
      } else if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Row(
              children: [
                const Icon(Icons.error, color: Colors.white),
                const SizedBox(width: 8),
                Expanded(
                  child: Text('Failed to add ${recommendation.title}'),
                ),
              ],
            ),
            backgroundColor: Colors.red,
            duration: const Duration(seconds: 3),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Row(
              children: [
                const Icon(Icons.error, color: Colors.white),
                const SizedBox(width: 8),
                Expanded(
                  child: Text('Error: ${e.toString()}'),
                ),
              ],
            ),
            backgroundColor: Colors.red,
            duration: const Duration(seconds: 3),
          ),
        );
      }
    }
  }
}
