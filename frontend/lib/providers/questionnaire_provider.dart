import 'dart:convert';

import 'package:flutter/material.dart';
import '../models/career_recommendation.dart';
import '../models/questionnaire_request.dart';
import '../services/api_service.dart';

class QuestionnaireProvider with ChangeNotifier {
  List<CareerRecommendation> _recommendations = [];
  bool _isLoading = false;
  String? _error;
  int _currentQuestionIndex = 0;
  final Map<String, dynamic> _answers = {};

  List<CareerRecommendation> get recommendations => _recommendations;
  bool get isLoading => _isLoading;
  String? get error => _error;
  int get currentQuestionIndex => _currentQuestionIndex;
  Map<String, dynamic> get answers => _answers;
  int get progressPercentage =>
      ((_currentQuestionIndex + 1) / 10 * 100).round();

  void _setLoading(bool loading) {
    _isLoading = loading;
    notifyListeners();
  }

  void _setError(String? error) {
    _error = error;
    notifyListeners();
  }

  void _setRecommendations(List<CareerRecommendation> recommendations) {
    _recommendations = recommendations;
    notifyListeners();
  }

  void updateAnswer(String questionId, dynamic answer) {
    _answers[questionId] = answer;
    notifyListeners();
  }

  void nextQuestion() {
    if (_currentQuestionIndex < 9) {
      _currentQuestionIndex++;
      notifyListeners();
    }
  }

  void previousQuestion() {
    if (_currentQuestionIndex > 0) {
      _currentQuestionIndex--;
      notifyListeners();
    }
  }

  void goToQuestion(int index) {
    if (index >= 0 && index < 10) {
      _currentQuestionIndex = index;
      notifyListeners();
    }
  }

  Future<bool> submitQuestionnaire() async {
    try {
      _setLoading(true);
      _setError(null);

      // Encode answers as JSON so downstream services (including Gemini)
      // receive structured data.
      final request = QuestionnaireRequest(
        answers: jsonEncode(_answers),
        completionPercentage: 100,
      );

      // Submit to backend to save questionnaire and get recommendations
      // The backend will also automatically add these careers to the user's dashboard
      final recommendations = await ApiService.submitQuestionnaire(request);
      _setRecommendations(recommendations);

      return true;
    } catch (e) {
      _setError(e.toString());
      return false;
    } finally {
      _setLoading(false);
    }
  }

  Future<void> loadRecommendations() async {
    try {
      _setLoading(true);
      final recommendations = await ApiService.getRecommendations();
      _setRecommendations(recommendations);
    } catch (e) {
      _setError(e.toString());
    } finally {
      _setLoading(false);
    }
  }

  void resetQuestionnaire() {
    _currentQuestionIndex = 0;
    _answers.clear();
    _recommendations.clear();
    _setError(null);
    notifyListeners();
  }

  void clearError() {
    _setError(null);
  }
}
