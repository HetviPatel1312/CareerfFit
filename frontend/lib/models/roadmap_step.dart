class RoadmapStep {
  final String title;
  final String description;
  final int order;
  final String difficulty;
  final List<String>? resources;
  final int? estimatedTimeHours;

  RoadmapStep({
    required this.title,
    required this.description,
    required this.order,
    required this.difficulty,
    this.resources,
    this.estimatedTimeHours,
  });

  factory RoadmapStep.fromJson(Map<String, dynamic> json) {
    return RoadmapStep(
      title: json['title'],
      description: json['description'],
      order: json['order'],
      difficulty: json['difficulty'],
      resources: json['resources'] != null 
          ? List<String>.from(json['resources'])
          : null,
      estimatedTimeHours: json['estimatedTimeHours'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'title': title,
      'description': description,
      'order': order,
      'difficulty': difficulty,
      if (resources != null) 'resources': resources,
      if (estimatedTimeHours != null) 'estimatedTimeHours': estimatedTimeHours,
    };
  }
}

