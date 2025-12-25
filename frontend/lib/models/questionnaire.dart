class QuestionnaireQuestion {
  final int id;
  final String title;
  final String description;
  final QuestionType type;
  final List<String>? options;
  final bool isRequired;
  final int sortOrder;

  QuestionnaireQuestion({
    required this.id,
    required this.title,
    required this.description,
    required this.type,
    this.options,
    this.isRequired = true,
    required this.sortOrder,
  });

  factory QuestionnaireQuestion.fromJson(Map<String, dynamic> json) {
    return QuestionnaireQuestion(
      id: json['id'],
      title: json['title'],
      description: json['description'],
      type: QuestionType.values.firstWhere(
        (e) => e.toString().split('.').last == json['type'],
        orElse: () => QuestionType.multipleChoice,
      ),
      options:
          json['options'] != null ? List<String>.from(json['options']) : null,
      isRequired: json['isRequired'] ?? true,
      sortOrder: json['sortOrder'],
    );
  }
}

enum QuestionType {
  multipleChoice,
  slider,
  textInput,
  multiSelect,
  emojiRating,
  toggle,
}

class QuestionnaireResponse {
  final int questionId;
  final String responseValue;
  final String? responseData;

  QuestionnaireResponse({
    required this.questionId,
    required this.responseValue,
    this.responseData,
  });

  Map<String, dynamic> toJson() {
    return {
      'questionId': questionId,
      'responseValue': responseValue,
      'responseData': responseData,
    };
  }
}
