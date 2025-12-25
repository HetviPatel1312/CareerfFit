import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:go_router/go_router.dart';
import '../../providers/questionnaire_provider.dart';
import '../../widgets/career_loader.dart';

class QuestionnaireScreen extends StatefulWidget {
  const QuestionnaireScreen({super.key});

  @override
  State<QuestionnaireScreen> createState() => _QuestionnaireScreenState();
}

class _QuestionnaireScreenState extends State<QuestionnaireScreen> {
  final List<Map<String, dynamic>> _questions = [
    {
      'id': 'interests',
      'title': 'What are your main interests?',
      'subtitle': 'Select all that apply',
      'icon': Icons.favorite_outline,
      'type': 'multi_select',
      'options': [
        'Technology & Programming',
        'Design & Creativity',
        'Business & Marketing',
        'Science & Research',
        'Healthcare & Medicine',
        'Education & Teaching',
        'Finance & Economics',
        'Arts & Entertainment',
        'Sports & Fitness',
        'Environment & Sustainability',
      ],
    },
    {
      'id': 'skills',
      'title': 'What skills do you currently have?',
      'subtitle': 'Choose your strongest skills',
      'icon': Icons.stars_outlined,
      'type': 'multi_select',
      'options': [
        'Programming (Python, Java, JavaScript)',
        'Data Analysis',
        'Graphic Design',
        'Project Management',
        'Communication',
        'Problem Solving',
        'Leadership',
        'Writing',
        'Mathematics',
        'Foreign Languages',
      ],
    },
    {
      'id': 'values',
      'title': 'Which work values matter most to you?',
      'subtitle': 'Select your top priorities',
      'icon': Icons.workspace_premium_outlined,
      'type': 'multi_select',
      'options': [
        'Work-life balance',
        'High salary',
        'Career growth',
        'Job security',
        'Helping others',
        'Creativity & autonomy',
        'Prestige',
        'Remote-friendly',
        'Collaborative team',
        'Fast-paced environment',
      ],
    },
    {
      'id': 'work_style',
      'title': 'What is your preferred work style?',
      'subtitle': 'Choose one that fits you best',
      'icon': Icons.work_outline,
      'type': 'single_select',
      'options': [
        'Individual contributor',
        'Team-oriented',
        'Manager / leadership',
        'Client-facing / consulting',
      ],
    },
    {
      'id': 'education',
      'title': 'What is your highest education level?',
      'subtitle': 'Select your current level',
      'icon': Icons.school_outlined,
      'type': 'single_select',
      'options': [
        'High School',
        'Associate Degree',
        'Bachelor\'s Degree',
        'Master\'s Degree',
        'PhD / Doctorate',
        'Professional Certification',
      ],
    },
    {
      'id': 'industry',
      'title': 'Which industries interest you most?',
      'subtitle': 'Select all that appeal to you',
      'icon': Icons.business_outlined,
      'type': 'multi_select',
      'options': [
        'Technology',
        'Healthcare',
        'Education',
        'Finance',
        'Government / Public Sector',
        'Nonprofit',
        'Manufacturing',
        'Media & Entertainment',
        'Retail',
        'Energy & Environment',
      ],
    },
    {
      'id': 'experience',
      'title': 'How many years of professional experience do you have?',
      'subtitle': 'Select your experience level',
      'icon': Icons.timeline_outlined,
      'type': 'single_select',
      'options': [
        '0-1 years',
        '1-3 years',
        '3-5 years',
        '5-10 years',
        '10+ years',
      ],
    },
    {
      'id': 'salary',
      'title': 'What is your target salary range?',
      'subtitle': 'Choose your expected range',
      'icon': Icons.attach_money_outlined,
      'type': 'single_select',
      'options': [
        'Unpaid / volunteer',
        '<\$30,000',
        '\$30,000-49,999',
        '\$50,000-69,999',
        '\$70,000-99,999',
        '\$100,000+',
      ],
    },
    {
      'id': 'location',
      'title': 'What location do you prefer?',
      'subtitle': 'Select your work location preference',
      'icon': Icons.location_on_outlined,
      'type': 'single_select',
      'options': [
        'Remote',
        'Hybrid',
        'On-site / Local',
        'Willing to relocate',
      ],
    },
    {
      'id': 'availability',
      'title': 'When can you start a new role?',
      'subtitle': 'Choose your availability',
      'icon': Icons.calendar_today_outlined,
      'type': 'single_select',
      'options': [
        'Immediately',
        'Within 2 weeks',
        '1 month',
        '2-3 months',
        'More than 3 months',
      ],
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Color(0xFF1E3A8A),
              Color(0xFF3B82F6),
              Color(0xFF8B5CF6),
            ],
          ),
        ),
        child: SafeArea(
          child: Consumer<QuestionnaireProvider>(
            builder: (context, provider, child) {
              final currentQuestionIndex = provider.currentQuestionIndex;
              final currentQuestion = _questions[currentQuestionIndex];
              final progress = (currentQuestionIndex + 1) / _questions.length;

              return Column(
                children: [
                  // Creative circular progress indicator
                  _buildCreativeProgressBar(context, currentQuestionIndex, progress),
                  
                  // Question content - fills remaining space
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 20.0),
                      child: Column(
                        children: [
                          const SizedBox(height: 12),
                          
                          // Question header
                          _buildQuestionHeader(currentQuestion),
                          
                          const SizedBox(height: 16),
                          
                          // Options - fills available space
                          Expanded(
                            child: _buildQuestionOptions(
                              context,
                              provider,
                              currentQuestion['id'],
                              currentQuestion['type'],
                              currentQuestion['options'],
                              provider.answers[currentQuestion['id']],
                            ),
                          ),
                          
                          const SizedBox(height: 12),
                        ],
                      ),
                    ),
                  ),
                  
                  // Navigation buttons
                  _buildNavigationButtons(
                    context,
                    provider,
                    currentQuestionIndex,
                    currentQuestion,
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _buildCreativeProgressBar(BuildContext context, int currentIndex, double progress) {
    return Column(
      children: [
        // Title section with distinct background
        Container(
          width: double.infinity,
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.15),
            border: Border(
              bottom: BorderSide(
                color: Colors.white.withValues(alpha: 0.2),
                width: 1,
              ),
            ),
          ),
          child: Row(
            children: [
              // Back button
              GestureDetector(
                onTap: () {
                  // Check if we can pop, otherwise navigate to dashboard
                  if (Navigator.of(context).canPop()) {
                    Navigator.of(context).pop();
                  } else {
                    context.go('/dashboard');
                  }
                },
                child: Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.25),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(
                    Icons.arrow_back,
                    color: Colors.white,
                    size: 20,
                  ),
                ),
              ).animate().fadeIn(delay: 100.ms),
              
              const SizedBox(width: 12),
              
              // Title section
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Career Assessment',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                        letterSpacing: 0.5,
                      ),
                    ),
                    SizedBox(height: 2),
                    Text(
                      'Discover your perfect career path',
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.white70,
                      ),
                    ),
                  ],
                ),
              ),
              
              const SizedBox(width: 12),
              
              // Progress percentage
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [
                      Color(0xFF10B981),
                      Color(0xFF34D399),
                    ],
                  ),
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFF10B981).withValues(alpha: 0.4),
                      blurRadius: 8,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: Text(
                  '${(progress * 100).toInt()}%',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ).animate().fadeIn(delay: 200.ms),
            ],
          ).animate().fadeIn(delay: 150.ms),
        ),
        
        // Progress bar section
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 14, 20, 12),
          child: Column(
            children: [
              // Segmented progress bar
              Row(
                children: List.generate(_questions.length, (index) {
                  final isCompleted = index < currentIndex;
                  final isCurrent = index == currentIndex;
                  final size = isCurrent ? 14.0 : 10.0;
                  
                  return Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 2),
                      child: Container(
                        height: size,
                        decoration: BoxDecoration(
                          gradient: isCompleted || isCurrent
                              ? const LinearGradient(
                                  colors: [
                                    Color(0xFF10B981),
                                    Color(0xFF34D399),
                                  ],
                                )
                              : null,
                          color: isCompleted || isCurrent
                              ? null
                              : Colors.white.withValues(alpha: 0.3),
                          borderRadius: BorderRadius.circular(8),
                          boxShadow: isCurrent
                              ? [
                                  BoxShadow(
                                    color: const Color(0xFF10B981).withValues(alpha: 0.6),
                                    blurRadius: 8,
                                    spreadRadius: 1,
                                  ),
                                ]
                              : null,
                        ),
                      ).animate(
                        delay: Duration(milliseconds: 100 + (index * 30)),
                      ).scale(),
                    ),
                  );
                }),
              ),
              
              const SizedBox(height: 10),
              
              // Question counter
              Text(
                'Question ${currentIndex + 1} of ${_questions.length}',
                style: TextStyle(
                  fontSize: 13,
                  color: Colors.white.withValues(alpha: 0.9),
                  fontWeight: FontWeight.w500,
                ),
              ).animate().fadeIn(delay: 300.ms),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildQuestionHeader(Map<String, dynamic> question) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            Colors.white.withValues(alpha: 0.95),
            Colors.white.withValues(alpha: 0.9),
          ],
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.1),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [
                  Color(0xFF3B82F6),
                  Color(0xFF8B5CF6),
                ],
              ),
              borderRadius: BorderRadius.circular(14),
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFF3B82F6).withValues(alpha: 0.3),
                  blurRadius: 8,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Icon(
              question['icon'] as IconData,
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
                  question['title'],
                  style: const TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF1F2937),
                    height: 1.3,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  question['subtitle'],
                  style: TextStyle(
                    fontSize: 13,
                    color: Colors.grey[600],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    ).animate().fadeIn(delay: 100.ms).scale();
  }

  Widget _buildQuestionOptions(
    BuildContext context,
    QuestionnaireProvider provider,
    String questionId,
    String questionType,
    List<dynamic> options,
    dynamic currentAnswer,
  ) {
    // Calculate optimal layout based on number of options
    final optionCount = options.length;
    final isGrid = optionCount > 6;
    
    if (isGrid) {
      // Grid layout for many options
      return GridView.builder(
        padding: EdgeInsets.zero,
        physics: const NeverScrollableScrollPhysics(),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          childAspectRatio: 2.5,
          crossAxisSpacing: 10,
          mainAxisSpacing: 10,
        ),
        itemCount: optionCount,
        itemBuilder: (context, index) {
          return _buildOptionTile(
            context,
            provider,
            questionId,
            questionType,
            options[index],
            currentAnswer,
            index,
            true, // isCompact
          );
        },
      );
    } else {
      // List layout for fewer options
      return ListView.builder(
        padding: EdgeInsets.zero,
        physics: const NeverScrollableScrollPhysics(),
        itemCount: optionCount,
        itemBuilder: (context, index) {
          return Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: _buildOptionTile(
              context,
              provider,
              questionId,
              questionType,
              options[index],
              currentAnswer,
              index,
              false, // isCompact
            ),
          );
        },
      );
    }
  }

  Widget _buildOptionTile(
    BuildContext context,
    QuestionnaireProvider provider,
    String questionId,
    String questionType,
    String option,
    dynamic currentAnswer,
    int index,
    bool isCompact,
  ) {
    final isSelected = questionType == 'single_select'
        ? currentAnswer == option
        : (currentAnswer as List?)?.contains(option) ?? false;

    return InkWell(
      onTap: () {
        if (questionType == 'single_select') {
          provider.updateAnswer(questionId, option);
        } else {
          final currentList = List<String>.from(currentAnswer ?? []);
          if (isSelected) {
            currentList.remove(option);
          } else {
            currentList.add(option);
          }
          provider.updateAnswer(questionId, currentList);
        }
      },
      borderRadius: BorderRadius.circular(14),

      child: Container(
        padding: EdgeInsets.symmetric(
          horizontal: isCompact ? 12 : 16,
          vertical: isCompact ? 12 : 16,
        ),
        decoration: BoxDecoration(
          gradient: isSelected
              ? const LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    Color(0xFF06B6D4), // Cyan
                    Color(0xFF3B82F6), // Blue
                  ],
                )
              : null,
          color: isSelected ? null : Colors.white,
          border: Border.all(
            color: isSelected
                ? Colors.white.withValues(alpha: 0.5) // Semi-transparent white border
                : const Color(0xFFE5E7EB),
            width: 2,
          ),
          borderRadius: BorderRadius.circular(14),
          boxShadow: isSelected
              ? [
                  BoxShadow(
                    color: const Color(0xFF06B6D4).withValues(alpha: 0.4),
                    blurRadius: 12,
                    offset: const Offset(0, 4),
                    spreadRadius: 1,
                  ),
                ]
              : [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.08),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ],
        ),
        child: Row(
          children: [
            // Checkbox/Radio indicator
            Container(
              width: 20,
              height: 20,
              decoration: BoxDecoration(
                shape: questionType == 'single_select'
                    ? BoxShape.circle
                    : BoxShape.rectangle,
                borderRadius: questionType == 'multi_select'
                    ? BorderRadius.circular(5)
                    : null,
                color: isSelected ? Colors.white : Colors.transparent,
                border: Border.all(
                  color: isSelected
                      ? Colors.white
                      : const Color(0xFF9CA3AF),
                  width: 2,
                ),
              ),
              child: isSelected
                  ? Center(
                      child: questionType == 'single_select'
                          ? Container(
                              width: 8,
                              height: 8,
                              decoration: const BoxDecoration(
                                shape: BoxShape.circle,
                                gradient: LinearGradient(
                                  colors: [
                                    Color(0xFF06B6D4),
                                    Color(0xFF3B82F6),
                                  ],
                                ),
                              ),
                            )
                          : const Icon(
                              Icons.check,
                              size: 14,
                              color: Color(0xFF06B6D4),
                            ),
                    )
                  : null,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                option,
                style: TextStyle(
                  fontSize: isCompact ? 13 : 15,
                  fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
                  color: isSelected ? Colors.white : const Color(0xFF1F2937),
                  height: 1.2,
                ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ),
    ).animate(delay: Duration(milliseconds: 100 + (index * 40)))
        .fadeIn()
        .slideX(begin: -0.1, end: 0);
  }

  Widget _buildNavigationButtons(
    BuildContext context,
    QuestionnaireProvider provider,
    int currentQuestionIndex,
    Map<String, dynamic> currentQuestion,
  ) {
    final hasAnswer = provider.answers[currentQuestion['id']] != null &&
        (currentQuestion['type'] != 'multi_select' ||
            (provider.answers[currentQuestion['id']] as List?)?.isNotEmpty ==
                true);

    return Container(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Colors.transparent,
            Colors.black.withValues(alpha: 0.1),
          ],
        ),
      ),
      child: Row(
        children: [
          // Previous button
          if (currentQuestionIndex > 0)
            Expanded(
              child: ElevatedButton.icon(
                onPressed: () => provider.previousQuestion(),
                icon: const Icon(Icons.arrow_back, size: 18),
                label: const Text(
                  'Previous',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.white.withValues(alpha: 0.25),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                  elevation: 0,
                ),
              ).animate().fadeIn(delay: 100.ms),
            )
          else
            const SizedBox.shrink(),
          
          if (currentQuestionIndex > 0) const SizedBox(width: 12),
          
          // Next/Submit button
          Expanded(
            flex: currentQuestionIndex > 0 ? 1 : 2,
            child: ElevatedButton(
              onPressed: hasAnswer
                  ? () async {
                      if (currentQuestionIndex < _questions.length - 1) {
                        provider.nextQuestion();
                      } else {
                        // Show loader dialog immediately
                        if (context.mounted) {
                          showDialog(
                            context: context,
                            barrierDismissible: false,
                            builder: (BuildContext dialogContext) => const CareerLoader(),
                          );
                        }

                        // Submit questionnaire
                        final success = await provider.submitQuestionnaire();
                        
                        // Close loader dialog
                        if (context.mounted) {
                          Navigator.of(context).pop();
                        }

                        // Navigate or show error
                        if (success && context.mounted) {
                          context.go('/recommendations');
                        } else if (context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(provider.error ?? 'Submission failed'),
                              backgroundColor: Colors.red,
                            ),
                          );
                        }
                      }
                    }
                  : null,
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.white,
                foregroundColor: const Color(0xFF3B82F6),
                disabledBackgroundColor: Colors.white.withValues(alpha: 0.3),
                disabledForegroundColor: Colors.white.withValues(alpha: 0.5),
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
                elevation: hasAnswer ? 8 : 0,
                shadowColor: Colors.white.withValues(alpha: 0.4),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    currentQuestionIndex < _questions.length - 1
                        ? 'Next Question'
                        : 'Submit & Continue',
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Icon(
                    currentQuestionIndex < _questions.length - 1
                        ? Icons.arrow_forward
                        : Icons.check_circle,
                    size: 20,
                  ),
                ],
              ),
            ).animate().fadeIn(delay: 200.ms).scale(),
          ),
        ],
      ),
    );
  }
}
