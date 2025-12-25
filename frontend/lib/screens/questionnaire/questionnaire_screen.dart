import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:go_router/go_router.dart';
import '../../providers/questionnaire_provider.dart';

class QuestionnaireScreen extends StatefulWidget {
  const QuestionnaireScreen({super.key});

  @override
  State<QuestionnaireScreen> createState() => _QuestionnaireScreenState();
}

class _QuestionnaireScreenState extends State<QuestionnaireScreen> {
  // Restored full questionnaire with 10 questions
  final List<Map<String, dynamic>> _questions = [
    {
      'id': 'interests',
      'title': 'What are your main interests?',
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
      'title': 'Which of these work values matter most to you?',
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
      'type': 'single_select',
      'options': [
        'Unpaid / volunteer',
        '<\$30,000',
        '30,000-49,999',
        '50,000-69,999',
        '70,000-99,999',
        '100,000+',
      ],
    },
    {
      'id': 'location',
      'title': 'What location do you prefer?',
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
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.pop(),
        ),
        title: const Text(
          'Career Assessment',
          style: TextStyle(
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      body: SafeArea(
        child: Consumer<QuestionnaireProvider>(
          builder: (context, provider, child) {
            final currentQuestionIndex = provider.currentQuestionIndex;
            final currentQuestion = _questions[currentQuestionIndex];

            return Padding(
              padding: const EdgeInsets.all(24.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Question ${currentQuestionIndex + 1} of ${_questions.length}',
                    style: TextStyle(
                      color: Colors.grey[600],
                      fontSize: 16,
                    ),
                  ),
                  const SizedBox(height: 8),
                  LinearProgressIndicator(
                    value: (currentQuestionIndex + 1) / _questions.length,
                    backgroundColor: Colors.grey[200],
                    valueColor: AlwaysStoppedAnimation<Color>(
                      Theme.of(context).primaryColor,
                    ),
                  ),
                  const SizedBox(height: 32),
                  Text(
                    currentQuestion['title'],
                    style: const TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                    ),
                  ).animate().fadeIn(delay: 100.ms).slideX(),
                  const SizedBox(height: 24),
                  Expanded(
                    child: SingleChildScrollView(
                      child: _buildQuestionOptions(
                        context,
                        provider,
                        currentQuestion['id'],
                        currentQuestion['type'],
                        currentQuestion['options'],
                        provider.answers[currentQuestion['id']],
                      ),
                    ),
                  ),
                  const SizedBox(height: 32),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      if (currentQuestionIndex > 0)
                        TextButton.icon(
                          onPressed: () => provider.previousQuestion(),
                          icon: const Icon(Icons.arrow_back),
                          label: const Text('Previous'),
                        )
                      else
                        const SizedBox.shrink(),
                      FilledButton(
                        onPressed: provider.answers[currentQuestion['id']] !=
                                    null &&
                                (currentQuestion['type'] != 'multi_select' ||
                                    (provider.answers[currentQuestion['id']]
                                                as List?)
                                            ?.isNotEmpty ==
                                        true)
                            ? () {
                                if (currentQuestionIndex <
                                    _questions.length - 1) {
                                  provider.nextQuestion();
                                } else {
                                  provider.submitQuestionnaire();
                                }
                              }
                            : null,
                        style: FilledButton.styleFrom(
                          minimumSize: const Size(120, 48),
                        ),
                        child: Text(
                          currentQuestionIndex < _questions.length - 1
                              ? 'Next'
                              : 'Submit',
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildQuestionOptions(
    BuildContext context,
    QuestionnaireProvider provider,
    String questionId,
    String questionType,
    List<dynamic> options,
    dynamic currentAnswer,
  ) {
    if (questionType == 'single_select') {
      return Column(
        children: options
            .map((option) {
              final isSelected = currentAnswer == option;
              return Container(
                margin: const EdgeInsets.only(bottom: 12),
                child: InkWell(
                  onTap: () => provider.updateAnswer(questionId, option),
                  borderRadius: BorderRadius.circular(12),
                  child: Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: isSelected
                          ? Theme.of(context)
                              .primaryColor
                              .withAlpha((0.1 * 255).round())
                          : Colors.grey[50],
                      border: Border.all(
                        color: isSelected
                            ? Theme.of(context).primaryColor
                            : Colors.grey[300]!,
                        width: 2,
                      ),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 24,
                          height: 24,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: isSelected
                                  ? Theme.of(context).primaryColor
                                  : Colors.grey[400]!,
                              width: 2,
                            ),
                          ),
                          child: Center(
                            child: Container(
                              width: 12,
                              height: 12,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: isSelected
                                    ? Theme.of(context).primaryColor
                                    : Colors.transparent,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            option,
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: isSelected
                                  ? FontWeight.w600
                                  : FontWeight.normal,
                              color: isSelected
                                  ? Theme.of(context).primaryColor
                                  : Colors.grey[800],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            })
            .toList()
            .animate(interval: 50.ms)
            .slideX()
            .fade(),
      );
    } else if (questionType == 'multi_select') {
      return Column(
        children: options
            .map((option) {
              final isSelected =
                  (currentAnswer as List?)?.contains(option) ?? false;
              return Container(
                margin: const EdgeInsets.only(bottom: 12),
                child: InkWell(
                  onTap: () {
                    final currentList = List<String>.from(currentAnswer ?? []);
                    if (isSelected) {
                      currentList.remove(option);
                    } else {
                      currentList.add(option);
                    }
                    provider.updateAnswer(questionId, currentList);
                  },
                  borderRadius: BorderRadius.circular(12),
                  child: Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: isSelected
                          ? Theme.of(context)
                              .primaryColor
                              .withAlpha((0.1 * 255).round())
                          : Colors.grey[50],
                      border: Border.all(
                        color: isSelected
                            ? Theme.of(context).primaryColor
                            : Colors.grey[300]!,
                        width: 2,
                      ),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 24,
                          height: 24,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(6),
                            border: Border.all(
                              color: isSelected
                                  ? Theme.of(context).primaryColor
                                  : Colors.grey[400]!,
                              width: 2,
                            ),
                          ),
                          child: isSelected
                              ? Icon(
                                  Icons.check,
                                  size: 18,
                                  color: Theme.of(context).primaryColor,
                                )
                              : null,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            option,
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: isSelected
                                  ? FontWeight.w600
                                  : FontWeight.normal,
                              color: isSelected
                                  ? Theme.of(context).primaryColor
                                  : Colors.grey[800],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            })
            .toList()
            .animate(interval: 50.ms)
            .slideX()
            .fade(),
      );
    }
    return const SizedBox.shrink();
  }
}
