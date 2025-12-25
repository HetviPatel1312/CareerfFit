import 'roadmap_step.dart';

class CareerRecommendation {
  final int? careerId;
  final String title;
  final String description;
  final String category;
  final double? averageSalary;
  final String salaryCurrency;
  final int? demandScore;
  final List<String> requiredSkills;
  final List<String> learningResources;
  final List<RoadmapStep> roadmapSteps;
  final int? minimumLearningTimeMonths;
  final String? iconUrl;
  final String? imageUrl;
  final int? matchScore;

  CareerRecommendation({
    this.careerId,
    required this.title,
    required this.description,
    required this.category,
    this.averageSalary,
    this.salaryCurrency = 'USD',
    this.demandScore,
    required this.requiredSkills,
    required this.learningResources,
    required this.roadmapSteps,
    this.minimumLearningTimeMonths,
    this.iconUrl,
    this.imageUrl,
    this.matchScore,
  });

  factory CareerRecommendation.fromJson(Map<String, dynamic> json) {
    return CareerRecommendation(
      careerId: json['careerId'],
      title: json['title'],
      description: json['description'],
      category: json['category'],
      averageSalary: json['averageSalary']?.toDouble(),
      salaryCurrency: json['salaryCurrency'] ?? 'USD',
      demandScore: json['demandScore'],
      requiredSkills: List<String>.from(json['requiredSkills'] ?? []),
      learningResources: List<String>.from(json['learningResources'] ?? []),
      roadmapSteps: (json['roadmapSteps'] as List?)
          ?.map((step) => RoadmapStep.fromJson(step))
          .toList() ?? [],
      minimumLearningTimeMonths: json['minimumLearningTimeMonths'],
      iconUrl: json['iconUrl'],
      imageUrl: json['imageUrl'],
      matchScore: json['matchScore'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      if (careerId != null) 'careerId': careerId,
      'title': title,
      'description': description,
      'category': category,
      if (averageSalary != null) 'averageSalary': averageSalary,
      'salaryCurrency': salaryCurrency,
      if (demandScore != null) 'demandScore': demandScore,
      'requiredSkills': requiredSkills,
      'learningResources': learningResources,
      'roadmapSteps': roadmapSteps.map((step) => step.toJson()).toList(),
      if (minimumLearningTimeMonths != null) 'minimumLearningTimeMonths': minimumLearningTimeMonths,
      if (iconUrl != null) 'iconUrl': iconUrl,
      if (imageUrl != null) 'imageUrl': imageUrl,
      if (matchScore != null) 'matchScore': matchScore,
    };
  }

  String get formattedSalary {
    if (averageSalary == null) return 'Not specified';
    
    // Format with thousand separators
    final formatter = RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))');
    final salaryStr = averageSalary!.toStringAsFixed(0);
    final formatted = salaryStr.replaceAllMapped(formatter, (Match m) => '${m[1]},');
    
    return '\$$formatted';
  }

  String get demandLevel {
    if (demandScore == null) return 'Unknown';
    if (demandScore! >= 80) return 'High';
    if (demandScore! >= 60) return 'Medium';
    return 'Low';
  }
}

