import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import '../../providers/career_provider.dart';
import '../../providers/auth_provider.dart';
import '../../providers/theme_provider.dart';
import '../../providers/questionnaire_provider.dart';
import '../../design/premium_design_system.dart';
import '../../widgets/premium/premium_dashboard_background.dart';
import '../../widgets/premium/premium_hero_banner.dart';
import '../../widgets/premium/premium_stat_card.dart';
import '../../widgets/premium/premium_skills_section.dart';
import '../../widgets/premium/premium_action_button.dart';
import '../../widgets/premium/premium_recommendations_carousel.dart';
import '../../models/career_recommendation.dart';
import '../../models/roadmap_step.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final careerProvider =
          Provider.of<CareerProvider>(context, listen: false);
      careerProvider.loadUserCareers();
      careerProvider.loadBookmarkedCareers();
    });
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bgColor = isDark 
      ? PremiumDesignSystem.darkBackgroundPrimary 
      : PremiumDesignSystem.lightBackgroundPrimary;
    
    return Scaffold(
      backgroundColor: bgColor,
      body: PremiumDashboardBackground(
        child: SafeArea(
          child: Consumer3<CareerProvider, AuthProvider, ThemeProvider>(
        builder: (context, careerProvider, authProvider, themeProvider, child) {
          return SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                    const SizedBox(height: PremiumDesignSystem.spacingMD),

                    // Hero Banner
                    PremiumHeroBanner(
                      quotes: const [
                        "Your career journey starts here",
                        "Discover your potential",
                        "Build your future",
                        "Navigate your path to success",
                        "Unlock new opportunities",
                      ],
                    ),
                    
                    const SizedBox(height: PremiumDesignSystem.spacing2XL),
                    
                    // Stats Grid
                    Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: PremiumDesignSystem.spacingLG,
        ),
        child: Row(
          children: [
                          Expanded(
                            child: PremiumStatCard(
                              title: 'Recommended',
                              value: '${careerProvider.userCareers.length}',
                              icon: Icons.star_rounded,
                              gradientColors: [
                                PremiumDesignSystem.accentPrimary,
                                PremiumDesignSystem.accentSecondary,
                              ],
                              animationDelay: 0,
              ),
            ),
                          const SizedBox(width: PremiumDesignSystem.spacingMD),
            Expanded(
                            child: PremiumStatCard(
                              title: 'Bookmarked',
                              value: '${careerProvider.bookmarkedCareers.length}',
                              icon: Icons.bookmark_rounded,
                              gradientColors: [
                                PremiumDesignSystem.accentBlue,
                                PremiumDesignSystem.accentBlueDark,
                              ],
                              animationDelay: 1,
              ),
            ),
          ],
        ),
      ),
                    
                    const SizedBox(height: PremiumDesignSystem.spacing3XL),
                    
                    // Skills Section
                    PremiumSkillsSection(
                      skills: const [
      'Problem Solving',
      'Communication',
      'Leadership',
      'Teamwork',
      'Creativity',
      'Time Management',
                      ],
          ),
                    
                    const SizedBox(height: PremiumDesignSystem.spacing3XL),
                    
                    // Action Buttons
                    Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: PremiumDesignSystem.spacingLG,
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: PremiumActionButton(
                              label: 'Explore',
                              icon: Icons.explore_rounded,
                              onTap: () => context.go('/recommendations'),
                              gradientColors: [
                                PremiumDesignSystem.accentPrimary,
                                PremiumDesignSystem.accentSecondary,
                              ],
                              animationDelay: 0,
                            ),
                          ),
                          const SizedBox(width: PremiumDesignSystem.spacingMD),
                          Expanded(
                            child: PremiumActionButton(
                              label: 'Bookmarks',
                              icon: Icons.bookmark_rounded,
                              onTap: () => context.go('/saved-careers'),
                              gradientColors: [
                                PremiumDesignSystem.accentBlue,
                                PremiumDesignSystem.accentBlueDark,
      ],
                              animationDelay: 1,
                            ),
                          ),
                          const SizedBox(width: PremiumDesignSystem.spacingMD),
                          Expanded(
                            child: PremiumActionButton(
                              label: 'Retake',
                              icon: Icons.refresh_rounded,
                              onTap: () {
                                // Reset questionnaire to start from question 1
                                final questionnaireProvider = Provider.of<QuestionnaireProvider>(context, listen: false);
                                questionnaireProvider.resetQuestionnaire();
                                context.go('/questionnaire');
                              },
                              gradientColors: [
                                PremiumDesignSystem.accentEmerald,
                                PremiumDesignSystem.accentEmeraldDark,
                              ],
                              animationDelay: 2,
                            ),
            ),
                        ],
                      ),
                    ),
                    
                    const SizedBox(height: PremiumDesignSystem.spacing3XL),
                    
                    // Recommendations Carousel
                    PremiumRecommendationsCarousel(
                      recommendations: _convertToRecommendations(careerProvider.userCareers),
                      onViewAll: () => context.go('/recommendations'),
              ),
                    
                    const SizedBox(height: PremiumDesignSystem.spacing5XL),
                  ],
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  List<CareerRecommendation> _convertToRecommendations(List<dynamic> userCareers) {
    // Convert user careers to CareerRecommendation objects
    // This is a simplified conversion - adjust based on your actual data structure
    return userCareers.take(5).map((career) {
      if (career is Map<String, dynamic>) {
        // Parse roadmap steps if they exist
        List<RoadmapStep> roadmapSteps = [];
        if (career['roadmapSteps'] != null) {
          final steps = career['roadmapSteps'];
          if (steps is List) {
            roadmapSteps = steps.map((step) {
              if (step is Map<String, dynamic>) {
                return RoadmapStep.fromJson(step);
              }
              return RoadmapStep(
                title: step.toString(),
                description: '',
                order: 0,
                difficulty: 'Beginner',
              );
            }).toList();
          }
        }
        
        return CareerRecommendation(
          title: career['title'] ?? career['career']?['title'] ?? 'Career',
          description: career['description'] ?? career['career']?['description'] ?? 'Description',
          category: career['category'] ?? career['career']?['category'] ?? 'General',
          requiredSkills: (career['requiredSkills'] as List?)?.cast<String>() ?? [],
          learningResources: (career['learningResources'] as List?)?.cast<String>() ?? [],
          roadmapSteps: roadmapSteps,
          matchScore: career['matchScore'] ?? 85,
        );
      }
      return CareerRecommendation(
        title: 'Career',
        description: 'Description',
        category: 'General',
        requiredSkills: [],
        learningResources: [],
        roadmapSteps: [],
        matchScore: 85,
      );
    }).toList();
  }
}
