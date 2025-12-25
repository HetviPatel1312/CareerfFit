import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../models/auth_request.dart';
import '../models/auth_response.dart';
import '../models/user.dart';
import '../models/questionnaire_request.dart';
import '../models/career_recommendation.dart';

class ApiService {
  static const String baseUrl = 'http://localhost:8081/api';
  static const String authUrl = '$baseUrl/auth';
  static const String questionnaireUrl = '$baseUrl/questionnaire';
  static const String dashboardUrl = '$baseUrl/dashboard';

  static Future<String?> _getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('auth_token');
  }

  static Future<void> _saveToken(String token) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('auth_token', token);
  }

  static Future<void> _removeToken() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('auth_token');
  }

  static Future<Map<String, String>> _getHeaders() async {
    final token = await _getToken();
    return {
      'Content-Type': 'application/json',
      if (token != null) 'Authorization': 'Bearer $token',
    };
  }

  // Auth endpoints
  static Future<AuthResponse> login(AuthRequest request) async {
    final response = await http.post(
      Uri.parse('$authUrl/signin'),
      headers: await _getHeaders(),
      body: jsonEncode(request.toJson()),
    );

    if (response.statusCode == 200) {
      final authResponse = AuthResponse.fromJson(jsonDecode(response.body));
      await _saveToken(authResponse.token);
      return authResponse;
    } else {
      throw Exception('Login failed: ${response.body}');
    }
  }

  static Future<AuthResponse> signup(AuthRequest request) async {
    final response = await http.post(
      Uri.parse('$authUrl/signup'),
      headers: await _getHeaders(),
      body: jsonEncode(request.toJson()),
    );

    if (response.statusCode == 200) {
      final authResponse = AuthResponse.fromJson(jsonDecode(response.body));
      await _saveToken(authResponse.token);
      return authResponse;
    } else {
      throw Exception('Signup failed: ${response.body}');
    }
  }

  static Future<User> getCurrentUser() async {
    final response = await http.get(
      Uri.parse('$authUrl/me'),
      headers: await _getHeaders(),
    );

    if (response.statusCode == 200) {
      return User.fromJson(jsonDecode(response.body));
    } else {
      throw Exception('Failed to get user: ${response.body}');
    }
  }

  static Future<void> logout() async {
    await _removeToken();
  }

  // Questionnaire endpoints
  static Future<List<CareerRecommendation>> submitQuestionnaire(
      QuestionnaireRequest request) async {
    final response = await http.post(
      Uri.parse('$questionnaireUrl/submit'),
      headers: await _getHeaders(),
      body: jsonEncode(request.toJson()),
    );

    if (response.statusCode == 200) {
      final List<dynamic> jsonList = jsonDecode(response.body);
      return jsonList
          .map((json) => CareerRecommendation.fromJson(json))
          .toList();
    } else {
      throw Exception('Questionnaire submission failed: ${response.body}');
    }
  }

  // Direct Gemini / AI endpoint integration (optional).
  // If a GEMINI API key is stored under 'gemini_api_key' in SharedPreferences
  // and `geminiUrl` is set, this will attempt to call it and parse a
  // simple list of career recommendations in JSON. If the key or endpoint
  // is missing, this method will return a lightweight mock response so the
  // UI can continue working during development.
  static const String geminiUrl = 'https://api.example.com/v1/gemini/interpret';

  static Future<List<CareerRecommendation>> submitToGemini(
      QuestionnaireRequest request) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final apiKey = prefs.getString('gemini_api_key');

      if (apiKey == null || apiKey.isEmpty) {
        // Return mocked recommendations derived from the answers string.
        // Keep the mock small and deterministic so the UI can display results.
        final List<CareerRecommendation> mock = [
          CareerRecommendation(
            title: 'Software Engineer',
            description:
                'Designs and builds software solutions. Strong fit for technology and programming interests.',
            category: 'Technology',
            requiredSkills: ['Programming', 'Problem Solving'],
            learningResources: ['Online courses', 'Books'],
            roadmapSteps: [],
            matchScore: 85,
          ),
          CareerRecommendation(
            title: 'Data Analyst',
            description:
                'Analyzes data to help organizations make informed decisions.',
            category: 'Data',
            requiredSkills: ['Data Analysis', 'Statistics'],
            learningResources: ['Data bootcamps', 'Kaggle'],
            roadmapSteps: [],
            matchScore: 75,
          ),
        ];
        return mock;
      }

      final headers = {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $apiKey',
      };

      final body = jsonEncode({
        'type': 'career_recommendation',
        'payload': {
          'answers': request.answers,
          'completionPercentage': request.completionPercentage,
        }
      });

      final response = await http.post(
        Uri.parse(geminiUrl),
        headers: headers,
        body: body,
      );

      if (response.statusCode == 200) {
        final parsed = jsonDecode(response.body);
        // Expecting parsed to be a list of simple career objects; adapt if
        // your real Gemini response structure differs.
        if (parsed is List) {
          return parsed
              .map((json) => CareerRecommendation.fromJson(json))
              .toList();
        } else if (parsed is Map && parsed['recommendations'] is List) {
          return (parsed['recommendations'] as List)
              .map((j) => CareerRecommendation.fromJson(j))
              .toList();
        } else {
          throw Exception('Unexpected Gemini response format');
        }
      } else {
        throw Exception(
            'Gemini request failed: ${response.statusCode} ${response.body}');
      }
    } catch (e) {
      // Bubble up the error to callers — they can decide to show a message
      // or fallback further.
      throw Exception('Gemini error: $e');
    }
  }

  static Future<List<CareerRecommendation>> getRecommendations() async {
    final response = await http.get(
      Uri.parse('$questionnaireUrl/recommendations'),
      headers: await _getHeaders(),
    );

    if (response.statusCode == 200) {
      final List<dynamic> jsonList = jsonDecode(response.body);
      return jsonList
          .map((json) => CareerRecommendation.fromJson(json))
          .toList();
    } else {
      throw Exception('Failed to get recommendations: ${response.body}');
    }
  }

  // Dashboard endpoints
  static Future<List<Map<String, dynamic>>> getUserCareers() async {
    final response = await http.get(
      Uri.parse('$dashboardUrl/careers'),
      headers: await _getHeaders(),
    );

    if (response.statusCode == 200) {
      return List<Map<String, dynamic>>.from(jsonDecode(response.body));
    } else {
      throw Exception('Failed to get user careers: ${response.body}');
    }
  }

  static Future<void> addCareerToDashboard(int careerId, int matchScore) async {
    final response = await http.post(
      Uri.parse('$dashboardUrl/careers/$careerId'),
      headers: await _getHeaders(),
      body: jsonEncode({'matchScore': matchScore}),
    );

    if (response.statusCode != 200) {
      throw Exception('Failed to add career to dashboard: ${response.body}');
    }
  }

  static Future<void> removeCareerFromDashboard(int careerId) async {
    final response = await http.delete(
      Uri.parse('$dashboardUrl/careers/$careerId'),
      headers: await _getHeaders(),
    );

    if (response.statusCode != 200) {
      throw Exception(
          'Failed to remove career from dashboard: ${response.body}');
    }
  }

  static Future<void> updateCareerProgress(
      int careerId, int currentStep) async {
    final response = await http.put(
      Uri.parse('$dashboardUrl/careers/$careerId/progress'),
      headers: await _getHeaders(),
      body: jsonEncode({'currentStep': currentStep}),
    );

    if (response.statusCode != 200) {
      throw Exception('Failed to update career progress: ${response.body}');
    }
  }

  static Future<void> bookmarkCareer(int careerId, bool isBookmarked) async {
    final response = await http.put(
      Uri.parse('$dashboardUrl/careers/$careerId/bookmark'),
      headers: await _getHeaders(),
      body: jsonEncode({'isBookmarked': isBookmarked}),
    );

    if (response.statusCode != 200) {
      throw Exception('Failed to bookmark career: ${response.body}');
    }
  }
}
