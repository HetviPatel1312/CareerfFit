import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter/foundation.dart' show kIsWeb, kDebugMode;
import '../models/auth_request.dart';
import '../models/auth_response.dart';
import '../models/user.dart';
import '../models/questionnaire_request.dart';
import '../models/career_recommendation.dart';
import '../utils/smart_network_detector.dart';

class ApiService {
  // Dynamic base URL that works on both web and mobile
  // For web (Chrome): uses localhost
  // For mobile: uses configurable IP address from SharedPreferences
  // Falls back to common local network IPs if not configured
  static Future<String> get baseUrl async {
    if (kIsWeb) {
      return 'http://localhost:8080/api';
    } else {
      // Use smart network detector to automatically find best URL
      try {
        final baseUrl = await SmartNetworkDetector.getBestBackendUrl();
        final finalUrl = baseUrl.endsWith('/api') ? baseUrl : '$baseUrl/api';
        
        if (kDebugMode) {
          print('🌐 API Base URL: $finalUrl');
        }
        
        return finalUrl;
      } catch (e) {
        if (kDebugMode) {
          print('⚠️  Error in smart detection, using fallback: $e');
        }
        // Fallback to default
        return 'http://10.0.2.2:8080/api';
      }
    }
  }
  
  // Helper method to set backend URL (useful for configuration screen)
  static Future<void> setBackendUrl(String url) async {
    final prefs = await SharedPreferences.getInstance();
    // Remove /api suffix if present, we'll add it in baseUrl getter
    String cleanUrl = url;
    if (cleanUrl.endsWith('/api')) {
      cleanUrl = cleanUrl.substring(0, cleanUrl.length - 4);
    }
    await prefs.setString('backend_url', cleanUrl);
  }
  
  // Helper method to get current backend URL without /api suffix
  static Future<String> getBackendBaseUrl() async {
    if (kIsWeb) {
      return 'http://localhost:8080';
    } else {
      // Use smart network detector for automatic detection
      return await SmartNetworkDetector.getBestBackendUrl();
    }
  }
  
  static Future<String> get authUrl async => '${await baseUrl}/auth';
  static Future<String> get questionnaireUrl async => '${await baseUrl}/questionnaire';
  static Future<String> get dashboardUrl async => '${await baseUrl}/dashboard';
  static Future<String> get careersUrl async => '${await baseUrl}/careers';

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
    try {
      final url = await authUrl;
      if (kDebugMode) {
        print('Attempting login to: $url/signin');
      }
      
      final response = await http.post(
        Uri.parse('$url/signin'),
        headers: await _getHeaders(),
        body: jsonEncode(request.toJson()),
      ).timeout(
        const Duration(seconds: 30),
        onTimeout: () {
          throw Exception('Login request timed out. Please check:\n1. Backend server is running\n2. Backend URL is configured correctly\n3. Your phone and computer are on the same Wi-Fi network');
        },
      );

      if (response.statusCode == 200) {
        final authResponse = AuthResponse.fromJson(jsonDecode(response.body));
        await _saveToken(authResponse.token);
        return authResponse;
      } else {
        // Extract error message from response body
        String errorMessage = response.body;
        // Remove "Error: " prefix if present
        if (errorMessage.startsWith('Error: ')) {
          errorMessage = errorMessage.substring(7);
        }
        // Remove quotes if present
        errorMessage = errorMessage.replaceAll('"', '').trim();
        throw Exception(errorMessage);
      }
    } catch (e) {
      if (e.toString().contains('timeout')) {
        rethrow;
      } else if (e.toString().contains('SocketException') || 
                 e.toString().contains('Failed host lookup') ||
                 e.toString().contains('Network is unreachable') ||
                 e.toString().contains('Connection refused')) {
        final baseUrl = await getBackendBaseUrl();
        throw Exception('Cannot connect to server at $baseUrl\n\nPlease check:\n1. Backend server is running: cd backend && mvn spring-boot:run\n2. Backend URL is configured correctly in app settings\n3. Your phone and computer are on the same Wi-Fi network\n4. Firewall is not blocking the connection');
      }
      rethrow;
    }
  }

  static Future<AuthResponse> signup(AuthRequest request) async {
    try {
      final jsonBody = jsonEncode(request.toJson());
      final headers = await _getHeaders();
      final url = await authUrl;
      
      if (kDebugMode) {
        print('Attempting signup to: $url/signup');
      }
      
      final response = await http.post(
        Uri.parse('$url/signup'),
        headers: headers,
        body: jsonBody,
      ).timeout(
        const Duration(seconds: 30),
        onTimeout: () {
          throw Exception('Signup request timed out. Please check:\n1. Backend server is running\n2. Backend URL is configured correctly\n3. Your phone and computer are on the same Wi-Fi network');
        },
      );

      if (response.statusCode == 200) {
        final authResponse = AuthResponse.fromJson(jsonDecode(response.body));
        await _saveToken(authResponse.token);
        return authResponse;
      } else {
        // Extract error message from response body
        String errorMessage = response.body;
        // Remove "Error: " prefix if present
        if (errorMessage.startsWith('Error: ')) {
          errorMessage = errorMessage.substring(7);
        }
        // Remove quotes if present
        errorMessage = errorMessage.replaceAll('"', '').trim();
        throw Exception(errorMessage);
      }
    } catch (e) {
      if (e.toString().contains('timeout')) {
        rethrow;
      } else if (e.toString().contains('SocketException') || 
                 e.toString().contains('Failed host lookup') ||
                 e.toString().contains('Network is unreachable') ||
                 e.toString().contains('Connection refused')) {
        final baseUrl = await getBackendBaseUrl();
        throw Exception('Cannot connect to server at $baseUrl\n\nPlease check:\n1. Backend server is running: cd backend && mvn spring-boot:run\n2. Backend URL is configured correctly in app settings\n3. Your phone and computer are on the same Wi-Fi network\n4. Firewall is not blocking the connection');
      }
      rethrow;
    }
  }

  static Future<User> getCurrentUser() async {
    final response = await http.get(
      Uri.parse('${await authUrl}/me'),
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

  static Future<User> updateProfile(String firstName, String lastName, String email) async {
    try {
      final token = await _getToken();
      if (token == null) {
        throw Exception('Not authenticated. Please login again.');
      }

      // First, try to verify backend is reachable by checking /me endpoint
      try {
        await getCurrentUser().timeout(const Duration(seconds: 3));
      } catch (e) {
        throw Exception('Backend server is not reachable. Please ensure:\n1. Backend is running on port 8080\n2. Run: cd backend && mvn spring-boot:run\n3. Check if PostgreSQL is running');
      }

      final headers = {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      };
      
      final body = jsonEncode({
        'firstName': firstName,
        'lastName': lastName,
        'email': email,
      });

      // Debug: Print the URL being called (remove in production)
      if (kDebugMode) {
        print('Updating profile at: ${await authUrl}/profile');
      }

      final response = await http.put(
        Uri.parse('${await authUrl}/profile'),
        headers: headers,
        body: body,
      ).timeout(
        const Duration(seconds: 15),
        onTimeout: () {
          throw Exception('Request timeout. The server may be unreachable. Please check if the backend is running.');
        },
      );

      if (response.statusCode == 200) {
        try {
          final responseBody = response.body;
          if (responseBody.isEmpty) {
            // If response is empty, fetch fresh user data
            return await getCurrentUser();
          }
          final jsonData = jsonDecode(responseBody);
          return User.fromJson(jsonData);
        } catch (e) {
          // If response body is corrupted but status is 200, fetch fresh user data
          return await getCurrentUser();
        }
      } else if (response.statusCode == 401) {
        throw Exception('Authentication failed. Please login again.');
      } else if (response.statusCode == 400) {
        final errorBody = response.body;
        throw Exception(errorBody.isNotEmpty ? errorBody : 'Invalid request. Please check your input.');
      } else {
        final errorBody = response.body;
        throw Exception('Server error (${response.statusCode}): ${errorBody.isNotEmpty ? errorBody : 'Please try again later.'}');
      }
    } on http.ClientException {
      // Handle network errors more gracefully
      throw Exception('Network error: Unable to connect to server.\n\nPlease check:\n1. Backend server is running (cd backend && mvn spring-boot:run)\n2. Internet connection is active\n3. Server URL is correct: $baseUrl');
    } catch (e) {
      // Re-throw with better error message
      final errorMsg = e.toString();
      if (errorMsg.contains('Backend server is not reachable')) {
        rethrow; // Already has a good message
      } else if (errorMsg.contains('network error') || 
          errorMsg.contains('ClientException') ||
          errorMsg.contains('SocketException') ||
          errorMsg.contains('Failed host lookup') ||
          errorMsg.contains('Connection refused')) {
        final currentUrl = await baseUrl;
        throw Exception('Cannot connect to server at $currentUrl\n\nPlease ensure:\n1. Backend is running: cd backend && mvn spring-boot:run\n2. PostgreSQL is running\n3. Check backend logs for errors\n4. For physical devices, set backend URL in app settings');
      }
      rethrow;
    }
  }

  static Future<void> changePassword(
      String currentPassword, String newPassword) async {
    final response = await http.put(
      Uri.parse('${await authUrl}/password'),
      headers: await _getHeaders(),
      body: jsonEncode({
        'currentPassword': currentPassword,
        'newPassword': newPassword,
      }),
    );

    if (response.statusCode != 200) {
      throw Exception('Failed to change password: ${response.body}');
    }
  }

  // Questionnaire endpoints
  static Future<List<CareerRecommendation>> submitQuestionnaire(
      QuestionnaireRequest request) async {
    final response = await http.post(
      Uri.parse('${await questionnaireUrl}/submit'),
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
      Uri.parse('${await questionnaireUrl}/recommendations'),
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
      Uri.parse('${await dashboardUrl}/careers'),
      headers: await _getHeaders(),
    );

    if (response.statusCode == 200) {
      return List<Map<String, dynamic>>.from(jsonDecode(response.body));
    } else {
      throw Exception('Failed to get user careers: ${response.body}');
    }
  }

  static Future<List<Map<String, dynamic>>> getBookmarkedCareers() async {
    final response = await http.get(
      Uri.parse('${await dashboardUrl}/bookmarked'),
      headers: await _getHeaders(),
    );

    if (response.statusCode == 200) {
      return List<Map<String, dynamic>>.from(jsonDecode(response.body));
    } else {
      throw Exception('Failed to get bookmarked careers: ${response.body}');
    }
  }

  static Future<void> addCareerToDashboard(int careerId, int matchScore) async {
    final response = await http.post(
      Uri.parse('${await dashboardUrl}/careers/$careerId'),
      headers: await _getHeaders(),
      body: jsonEncode({'matchScore': matchScore}),
    );

    if (response.statusCode != 200) {
      throw Exception('Failed to add career to dashboard: ${response.body}');
    }
  }

  static Future<void> removeCareerFromDashboard(int careerId) async {
    final response = await http.delete(
      Uri.parse('${await dashboardUrl}/careers/$careerId'),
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
      Uri.parse('${await dashboardUrl}/careers/$careerId/progress'),
      headers: await _getHeaders(),
      body: jsonEncode({'currentStep': currentStep}),
    );

    if (response.statusCode != 200) {
      throw Exception('Failed to update career progress: ${response.body}');
    }
  }

  static Future<void> bookmarkCareer(int careerId, bool isBookmarked) async {
    final response = await http.put(
      Uri.parse('${await dashboardUrl}/careers/$careerId/bookmark'),
      headers: await _getHeaders(),
      body: jsonEncode({'isBookmarked': isBookmarked}),
    );

    if (response.statusCode != 200) {
      throw Exception('Failed to bookmark career: ${response.body}');
    }
  }

  static Future<CareerRecommendation> getCareerDetails(int careerId) async {
    final response = await http.get(
      Uri.parse('${await careersUrl}/$careerId'),
      headers: await _getHeaders(),
    );

    if (response.statusCode == 200) {
      return CareerRecommendation.fromJson(jsonDecode(response.body));
    } else {
      throw Exception('Failed to get career details: ${response.body}');
    }
  }
}
