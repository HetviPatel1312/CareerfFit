class QuestionnaireRequest {
  final String answers;
  final int completionPercentage;

  QuestionnaireRequest({
    required this.answers,
    required this.completionPercentage,
  });

  Map<String, dynamic> toJson() {
    return {
      'answers': answers,
      'completionPercentage': completionPercentage,
    };
  }
}

