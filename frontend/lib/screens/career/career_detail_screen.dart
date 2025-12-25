import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:go_router/go_router.dart';
import '../../providers/career_provider.dart';
import '../../models/career_recommendation.dart';
import '../../models/roadmap_step.dart';

class CareerDetailScreen extends StatefulWidget {
  final int careerId;

  const CareerDetailScreen({
    super.key,
    required this.careerId,
  });

  @override
  State<CareerDetailScreen> createState() => _CareerDetailScreenState();
}

class _CareerDetailScreenState extends State<CareerDetailScreen> {
  CareerRecommendation? _career;
  bool _isLoading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadCareerDetails();
  }

  Future<void> _loadCareerDetails() async {
    // In a real app, you would fetch career details from API
    // For now, we'll create a mock career
    await Future.delayed(const Duration(seconds: 1));

    setState(() {
      _career = CareerRecommendation(
        careerId: widget.careerId,
        title: 'Data Scientist',
        description:
            'Analyzes complex data to help organizations make informed decisions using statistical methods and machine learning.',
        category: 'Technology',
        averageSalary: 95000.0,
        demandScore: 85,
        requiredSkills: [
          'Python',
          'SQL',
          'Machine Learning',
          'Statistics',
          'R',
          'Data Visualization',
        ],
        learningResources: [
          'Coursera Data Science Course',
          'Kaggle Learn',
          'Python for Data Science',
          'Statistics for Data Science',
        ],
        roadmapSteps: [
          RoadmapStep(
            title: 'Learn Python Basics',
            description:
                'Master Python programming fundamentals including variables, functions, and data structures.',
            order: 1,
            difficulty: 'Beginner',
            resources: ['Python.org tutorial', 'Codecademy Python'],
            estimatedTimeHours: 40,
          ),
          RoadmapStep(
            title: 'Data Analysis with Pandas',
            description:
                'Learn to manipulate and analyze data using pandas library.',
            order: 2,
            difficulty: 'Beginner',
            resources: ['Pandas documentation', 'DataCamp course'],
            estimatedTimeHours: 30,
          ),
          RoadmapStep(
            title: 'Statistics Fundamentals',
            description:
                'Understand statistical concepts and their applications in data science.',
            order: 3,
            difficulty: 'Intermediate',
            resources: ['Khan Academy Statistics', 'Statistics book'],
            estimatedTimeHours: 50,
          ),
          RoadmapStep(
            title: 'Machine Learning',
            description:
                'Learn machine learning algorithms and their implementation.',
            order: 4,
            difficulty: 'Advanced',
            resources: ['Scikit-learn documentation', 'ML course'],
            estimatedTimeHours: 80,
          ),
        ],
        minimumLearningTimeMonths: 12,
        matchScore: 88,
      );
      _isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(
        body: Center(
          child: CircularProgressIndicator(),
        ),
      );
    }

    if (_error != null || _career == null) {
      return Scaffold(
        appBar: AppBar(
          title: const Text('Career Details'),
        ),
        body: Center(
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
                'Error loading career details',
                style: Theme.of(context).textTheme.headlineSmall,
              ),
              const SizedBox(height: 8),
              Text(
                _error ?? 'Career not found',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodyMedium,
              ),
              const SizedBox(height: 24),
              ElevatedButton(
                onPressed: () => context.go('/dashboard'),
                child: const Text('Back to Dashboard'),
              ),
            ],
          ),
        ),
      );
    }

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          // App Bar
          SliverAppBar(
            expandedHeight: 200,
            pinned: true,
            flexibleSpace: FlexibleSpaceBar(
              title: Text(
                _career!.title,
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),
              background: Container(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      Color(0xFF6366F1),
                      Color(0xFF8B5CF6),
                    ],
                  ),
                ),
                child: Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Container(
                        width: 80,
                        height: 80,
                        decoration: BoxDecoration(
                          color: Colors.white.withAlpha((0.2 * 255).round()),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: const Icon(
                          Icons.analytics,
                          size: 40,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(height: 16),
                      Text(
                        _career!.category,
                        style: const TextStyle(
                          color: Colors.white70,
                          fontSize: 16,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),

          // Content
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Description
                  _buildSection(
                    'Description',
                    _career!.description,
                    Icons.description,
                  ),

                  const SizedBox(height: 24),

                  // Stats
                  _buildStatsSection(),

                  const SizedBox(height: 24),

                  // Required Skills
                  _buildSkillsSection(),

                  const SizedBox(height: 24),

                  // Learning Resources
                  _buildResourcesSection(),

                  const SizedBox(height: 24),

                  // Roadmap
                  _buildRoadmapSection(),

                  const SizedBox(height: 24),

                  // Action Buttons
                  _buildActionButtons(),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSection(String title, String content, IconData icon) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(icon, color: Theme.of(context).primaryColor),
            const SizedBox(width: 8),
            Text(
              title,
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Text(
          content,
          style: Theme.of(context).textTheme.bodyMedium,
        ),
      ],
    )
        .animate()
        .fadeIn(duration: 600.ms)
        .slideX(begin: -0.3, end: 0, duration: 600.ms, curve: Curves.easeOut);
  }

  Widget _buildStatsSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(Icons.analytics, color: Theme.of(context).primaryColor),
            const SizedBox(width: 8),
            Text(
              'Career Statistics',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(
              child: _buildStatCard(
                'Average Salary',
                _career!.formattedSalary,
                Icons.attach_money,
                Colors.green,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _buildStatCard(
                'Demand Level',
                _career!.demandLevel,
                Icons.trending_up,
                Colors.blue,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _buildStatCard(
                'Learning Time',
                '${_career!.minimumLearningTimeMonths} months',
                Icons.schedule,
                Colors.orange,
              ),
            ),
          ],
        ),
      ],
    ).animate().fadeIn(delay: 200.ms, duration: 600.ms).slideY(
        begin: 0.3,
        end: 0,
        delay: 200.ms,
        duration: 600.ms,
        curve: Curves.easeOut);
  }

  Widget _buildStatCard(
      String title, String value, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color.withAlpha((0.1 * 255).round()),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: color.withAlpha((0.3 * 255).round()),
          width: 1,
        ),
      ),
      child: Column(
        children: [
          Icon(icon, color: color, size: 24),
          const SizedBox(height: 8),
          Text(
            value,
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: color,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 4),
          Text(
            title,
            style: TextStyle(
              fontSize: 12,
              color: color.withAlpha((0.8 * 255).round()),
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildSkillsSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(Icons.code, color: Theme.of(context).primaryColor),
            const SizedBox(width: 8),
            Text(
              'Required Skills',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: _career!.requiredSkills.map((skill) {
            return Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: Theme.of(context)
                    .primaryColor
                    .withAlpha((0.1 * 255).round()),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: Theme.of(context)
                      .primaryColor
                      .withAlpha((0.3 * 255).round()),
                ),
              ),
              child: Text(
                skill,
                style: TextStyle(
                  color: Theme.of(context).primaryColor,
                  fontWeight: FontWeight.w600,
                ),
              ),
            );
          }).toList(),
        ),
      ],
    ).animate().fadeIn(delay: 400.ms, duration: 600.ms).slideY(
        begin: 0.3,
        end: 0,
        delay: 400.ms,
        duration: 600.ms,
        curve: Curves.easeOut);
  }

  Widget _buildResourcesSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(Icons.library_books, color: Theme.of(context).primaryColor),
            const SizedBox(width: 8),
            Text(
              'Learning Resources',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        ..._career!.learningResources.map((resource) {
          return Container(
            margin: const EdgeInsets.only(bottom: 8),
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.grey[50],
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: Colors.grey[300]!),
            ),
            child: Row(
              children: [
                Icon(Icons.link, size: 16, color: Colors.grey[600]),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    resource,
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                ),
              ],
            ),
          );
        }),
      ],
    ).animate().fadeIn(delay: 600.ms, duration: 600.ms).slideY(
        begin: 0.3,
        end: 0,
        delay: 600.ms,
        duration: 600.ms,
        curve: Curves.easeOut);
  }

  Widget _buildRoadmapSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(Icons.route, color: Theme.of(context).primaryColor),
            const SizedBox(width: 8),
            Text(
              'Learning Roadmap',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        ..._career!.roadmapSteps.asMap().entries.map((entry) {
          final index = entry.key;
          final step = entry.value;
          final isLast = index == _career!.roadmapSteps.length - 1;

          return _buildRoadmapStep(step, index, isLast);
        }),
      ],
    ).animate().fadeIn(delay: 800.ms, duration: 600.ms).slideY(
        begin: 0.3,
        end: 0,
        delay: 800.ms,
        duration: 600.ms,
        curve: Curves.easeOut);
  }

  Widget _buildRoadmapStep(RoadmapStep step, int index, bool isLast) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Timeline indicator
          Column(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: Theme.of(context).primaryColor,
                  shape: BoxShape.circle,
                ),
                child: Center(
                  child: Text(
                    '${step.order}',
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
              if (!isLast)
                Container(
                  width: 2,
                  height: 60,
                  color: Colors.grey[300],
                ),
            ],
          ),

          const SizedBox(width: 16),

          // Step content
          Expanded(
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.grey[300]!),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withAlpha((0.05 * 255).round()),
                    blurRadius: 10,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          step.title,
                          style:
                              Theme.of(context).textTheme.titleMedium?.copyWith(
                                    fontWeight: FontWeight.bold,
                                  ),
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: _getDifficultyColor(step.difficulty)
                              .withAlpha((0.1 * 255).round()),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          step.difficulty,
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: _getDifficultyColor(step.difficulty),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    step.description,
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                  if (step.estimatedTimeHours != null) ...[
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Icon(Icons.schedule, size: 16, color: Colors.grey[600]),
                        const SizedBox(width: 4),
                        Text(
                          '${step.estimatedTimeHours} hours',
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.grey[600],
                          ),
                        ),
                      ],
                    ),
                  ],
                  if (step.resources != null && step.resources!.isNotEmpty) ...[
                    const SizedBox(height: 12),
                    Text(
                      'Resources:',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                    ),
                    const SizedBox(height: 4),
                    ...step.resources!.map((resource) {
                      return Padding(
                        padding: const EdgeInsets.only(left: 8, bottom: 2),
                        child: Row(
                          children: [
                            Icon(Icons.link, size: 12, color: Colors.grey[600]),
                            const SizedBox(width: 4),
                            Expanded(
                              child: Text(
                                resource,
                                style: TextStyle(
                                  fontSize: 12,
                                  color: Colors.grey[600],
                                ),
                              ),
                            ),
                          ],
                        ),
                      );
                    }),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Color _getDifficultyColor(String difficulty) {
    switch (difficulty.toLowerCase()) {
      case 'beginner':
        return Colors.green;
      case 'intermediate':
        return Colors.orange;
      case 'advanced':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }

  Widget _buildActionButtons() {
    return Consumer<CareerProvider>(
      builder: (context, careerProvider, child) {
        return Row(
          children: [
            Expanded(
              child: OutlinedButton.icon(
                onPressed: () => context.go('/dashboard'),
                icon: const Icon(Icons.arrow_back),
                label: const Text('Back to Dashboard'),
                style: OutlinedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: ElevatedButton.icon(
                onPressed: careerProvider.isLoading
                    ? null
                    : () => _addToDashboard(careerProvider),
                icon: const Icon(Icons.add),
                label: const Text('Add to Dashboard'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Theme.of(context).primaryColor,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  elevation: 0,
                ),
              ),
            ),
          ],
        );
      },
    ).animate().fadeIn(delay: 1000.ms, duration: 600.ms).slideY(
        begin: 0.3,
        end: 0,
        delay: 1000.ms,
        duration: 600.ms,
        curve: Curves.easeOut);
  }

  Future<void> _addToDashboard(CareerProvider careerProvider) async {
    if (_career!.careerId != null) {
      final success = await careerProvider.addCareerToDashboard(
        _career!.careerId!,
        _career!.matchScore ?? 0,
      );

      if (success && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('${_career!.title} added to dashboard'),
            backgroundColor: Colors.green,
          ),
        );
      } else if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(careerProvider.error ?? 'Failed to add career'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }
}
