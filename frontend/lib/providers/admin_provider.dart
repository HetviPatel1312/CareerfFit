import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart' show kDebugMode, kIsWeb;
import 'package:http/http.dart' as http;
import 'dart:async';
import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import 'auth_provider.dart';
import '../utils/smart_network_detector.dart';

class AdminProvider with ChangeNotifier {
  final AuthProvider _authProvider;
  
  AdminProvider(this._authProvider);

  // Dashboard stats
  Map<String, dynamic>? _dashboardStats;
  Map<String, dynamic>? get dashboardStats => _dashboardStats;

  // Users
  List<dynamic> _users = [];
  List<dynamic> get users => _users;

  // Careers
  List<dynamic> _careers = [];
  List<dynamic> get careers => _careers;

  // Analytics
  List<dynamic> _topCareers = [];
  List<dynamic> get topCareers => _topCareers;

  List<dynamic> _userGrowth = [];
  List<dynamic> get userGrowth => _userGrowth;

  // Loading states
  bool _isLoading = false;
  bool get isLoading => _isLoading;

  String? _error;
  String? get error => _error;

  // Get dynamic base URL (same logic as ApiService)
  Future<String> get baseUrl async {
    if (kIsWeb) {
      return 'http://localhost:8080/api';
    } else {
      // Use smart network detector to automatically find best URL
      try {
        final baseUrl = await SmartNetworkDetector.getBestBackendUrl();
        final finalUrl = baseUrl.endsWith('/api') ? baseUrl : '$baseUrl/api';
        
        if (kDebugMode) {
          print('🌐 AdminProvider Base URL: $finalUrl');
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

  // Fetch dashboard statistics
  Future<void> fetchDashboardStats() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final token = _authProvider.token;
      if (token == null) {
        throw Exception('No authentication token');
      }

      final response = await http.get(
        Uri.parse('${await baseUrl}/admin/stats'),
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
      ).timeout(
        const Duration(seconds: 10),
        onTimeout: () {
          throw TimeoutException('Request timeout. The server may be unreachable.');
        },
      );

      if (response.statusCode == 200) {
        _dashboardStats = json.decode(response.body);
        _error = null;
      } else {
        _error = 'Failed to load dashboard stats (${response.statusCode})';
      }
    } on TimeoutException catch (e) {
      _error = 'Request timeout: ${e.message}';
      if (kDebugMode) {
        print('⏱️  Dashboard stats timeout: ${e.message}');
      }
    } catch (e) {
      _error = 'Error loading dashboard stats: ${e.toString()}';
      if (kDebugMode) {
        print('❌ Dashboard stats error: $e');
      }
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Fetch all users
  Future<void> fetchUsers() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final token = _authProvider.token;
      if (token == null) {
        throw Exception('No authentication token');
      }

      final response = await http.get(
        Uri.parse('${await baseUrl}/admin/users'),
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
      ).timeout(
        const Duration(seconds: 10),
        onTimeout: () {
          throw TimeoutException('Request timeout. The server may be unreachable.');
        },
      );

      if (response.statusCode == 200) {
        _users = json.decode(response.body);
        _error = null;
      } else {
        _error = 'Failed to load users (${response.statusCode})';
      }
    } on TimeoutException catch (e) {
      _error = 'Request timeout: ${e.message}';
      if (kDebugMode) {
        print('⏱️  Users fetch timeout: ${e.message}');
      }
    } catch (e) {
      _error = 'Error loading users: ${e.toString()}';
      if (kDebugMode) {
        print('❌ Users fetch error: $e');
      }
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Update user
  Future<bool> updateUser(int userId, Map<String, dynamic> userData) async {
    try {
      final token = _authProvider.token;
      if (token == null) {
        throw Exception('No authentication token');
      }

      final response = await http.put(
        Uri.parse('${await baseUrl}/admin/users/$userId'),
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
        body: json.encode(userData),
      ).timeout(
        const Duration(seconds: 10),
        onTimeout: () {
          throw TimeoutException('Request timeout. The server may be unreachable.');
        },
      );

      if (response.statusCode == 200) {
        await fetchUsers(); // Refresh users list
        return true;
      }
      return false;
    } on TimeoutException catch (e) {
      _error = 'Request timeout: ${e.message}';
      notifyListeners();
      return false;
    } catch (e) {
      _error = 'Error updating user: $e';
      notifyListeners();
      return false;
    }
  }

  // Delete user
  Future<bool> deleteUser(int userId) async {
    try {
      final token = _authProvider.token;
      if (token == null) {
        throw Exception('No authentication token');
      }

      final response = await http.delete(
        Uri.parse('${await baseUrl}/admin/users/$userId'),
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
      ).timeout(
        const Duration(seconds: 10),
        onTimeout: () {
          throw TimeoutException('Request timeout. The server may be unreachable.');
        },
      );

      if (response.statusCode == 200) {
        await fetchUsers(); // Refresh users list
        await fetchDashboardStats(); // Refresh dashboard stats
        return true;
      }
      return false;
    } on TimeoutException catch (e) {
      _error = 'Request timeout: ${e.message}';
      notifyListeners();
      return false;
    } catch (e) {
      _error = 'Error deleting user: $e';
      notifyListeners();
      return false;
    }
  }

    // Create admin user
    Future<bool> createAdmin({
      required String firstName,
      required String lastName,
      required String email,
      required String password,
    }) async {
      try {
        _isLoading = true;
        _error = null;
        notifyListeners();

        // Check if current user has ADMIN role (skip refresh to avoid blocking)
        final currentUser = _authProvider.user;
        if (currentUser == null) {
          _error = 'No user session found. Please login again.';
          _isLoading = false;
          notifyListeners();
          return false;
        }

        if (currentUser.role != 'ADMIN') {
          _error = 'Access denied. Admin privileges required to create admin users. Current role: ${currentUser.role}';
          _isLoading = false;
          notifyListeners();
          return false;
        }

        // Try to get token from AuthProvider, fallback to SharedPreferences
        String? token = _authProvider.token;
        if (token == null || token.isEmpty) {
          // Try to load from SharedPreferences as fallback
          final prefs = await SharedPreferences.getInstance();
          token = prefs.getString('auth_token');
        }
        
        if (token == null || token.isEmpty) {
          _error = 'No authentication token. Please login again.';
          _isLoading = false;
          notifyListeners();
          return false;
        }

      final requestBody = {
        'firstName': firstName.trim(),
        'lastName': lastName.trim(),
        'email': email.trim(),
        'password': password,
      };

      if (kDebugMode) {
        print('Creating admin with token: ${token.substring(0, 20)}...');
        print('Request URL: ${await baseUrl}/admin/users');
        print('Request body: ${json.encode(requestBody)}');
      }

      http.Response response;
      try {
        response = await http.post(
          Uri.parse('${await baseUrl}/admin/users'),
          headers: {
            'Authorization': 'Bearer $token',
            'Content-Type': 'application/json',
            'Accept': 'application/json',
          },
          body: json.encode(requestBody),
        ).timeout(
          const Duration(seconds: 10),
          onTimeout: () {
            throw TimeoutException('Request timeout after 10 seconds. Please check your connection and try again.');
          },
        );
      } on TimeoutException catch (e) {
        _error = e.message ?? 'Request timeout. Please check your connection.';
        _isLoading = false;
        notifyListeners();
        return false;
      } catch (e) {
        _error = 'Network error: ${e.toString()}. Please check your connection and ensure the backend is running.';
        _isLoading = false;
        notifyListeners();
        return false;
      }

      if (kDebugMode) {
        print('Response status: ${response.statusCode}');
        print('Response body: ${response.body}');
      }

      // Handle successful response
      if (response.statusCode == 200 || response.statusCode == 201) {
        // Try to parse response to verify the user was created with ADMIN role
        try {
          if (response.body.isNotEmpty) {
            final responseData = json.decode(response.body);
            if (kDebugMode) {
              print('Admin user created: ${responseData['email']} with role: ${responseData['role']}');
            }
            // Verify the role is ADMIN
            final role = responseData['role']?.toString() ?? '';
            if (role != 'ADMIN') {
              _error = 'User was created but role is not ADMIN. Role: $role';
              _isLoading = false;
              notifyListeners();
              return false;
            }
            
            if (kDebugMode) {
              print('✓ Verified: Admin user created with ADMIN role');
            }
          }
        } catch (e) {
          // Response might be empty, which is okay for 201 Created
          if (response.statusCode != 201) {
            throw Exception('Invalid response from server');
          }
        }

        _error = null;
        _isLoading = false;
        notifyListeners();
        
        // Refresh data to show the new admin user (don't await to avoid blocking)
        fetchUsers().catchError((e) {
          if (kDebugMode) {
            print('Error refreshing users: $e');
          }
        });
        fetchDashboardStats().catchError((e) {
          if (kDebugMode) {
            print('Error refreshing stats: $e');
          }
        });
        
        if (kDebugMode) {
          print('Admin user created successfully with ADMIN role');
        }
        
        return true;
      } else if (response.statusCode == 401) {
        // Unauthorized - token might be invalid or expired
        String errorMessage = 'Authentication failed. Your session may have expired. Please login again.';
        try {
          if (response.body.isNotEmpty) {
            final errorBody = json.decode(response.body);
            if (errorBody is Map) {
              errorMessage = errorBody['message'] ?? errorBody['error'] ?? errorMessage;
            } else if (errorBody is String) {
              errorMessage = errorBody;
            }
          }
        } catch (e) {
          // If JSON parsing fails, use default message
        }
        _error = errorMessage;
        return false;
      } else {
        // Handle error response
        String errorMessage = 'Failed to create admin user';
        try {
          if (response.body.isNotEmpty) {
            final errorBody = json.decode(response.body);
            if (errorBody is Map && errorBody.containsKey('message')) {
              errorMessage = errorBody['message'].toString();
            } else if (errorBody is String) {
              errorMessage = errorBody;
            }
          } else {
            errorMessage = 'Server returned an error (${response.statusCode})';
          }
        } catch (e) {
          // If JSON parsing fails, use status code message
          errorMessage = 'Server error: ${response.statusCode} - ${response.reasonPhrase ?? "Unknown error"}';
          if (response.body.isNotEmpty) {
            errorMessage += '\nResponse: ${response.body.substring(0, response.body.length > 100 ? 100 : response.body.length)}';
          }
        }
        _error = errorMessage;
        return false;
      }
    } on http.ClientException catch (e) {
      _error = 'Network error: ${e.message}. Please check your connection.';
      return false;
    } on FormatException catch (e) {
      _error = 'Invalid response from server: ${e.message}';
      return false;
    } catch (e) {
      _error = 'Error creating admin: ${e.toString()}';
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Fetch all careers
  Future<void> fetchCareers() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final token = _authProvider.token;
      if (token == null) {
        throw Exception('No authentication token');
      }

      final response = await http.get(
        Uri.parse('${await baseUrl}/admin/careers'),
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
      ).timeout(
        const Duration(seconds: 10),
        onTimeout: () {
          throw TimeoutException('Request timeout. The server may be unreachable.');
        },
      );

      if (response.statusCode == 200) {
        _careers = json.decode(response.body);
        _error = null;
      } else {
        _error = 'Failed to load careers (${response.statusCode})';
      }
    } on TimeoutException catch (e) {
      _error = 'Request timeout: ${e.message}';
      if (kDebugMode) {
        print('⏱️  Careers fetch timeout: ${e.message}');
      }
    } catch (e) {
      _error = 'Error loading careers: ${e.toString()}';
      if (kDebugMode) {
        print('❌ Careers fetch error: $e');
      }
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Create career
  Future<bool> createCareer(Map<String, dynamic> careerData) async {
    try {
      final token = _authProvider.token;
      if (token == null) {
        throw Exception('No authentication token');
      }

      final response = await http.post(
        Uri.parse('${await baseUrl}/admin/careers'),
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
        body: json.encode(careerData),
      ).timeout(
        const Duration(seconds: 10),
        onTimeout: () {
          throw TimeoutException('Request timeout. The server may be unreachable.');
        },
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        await fetchCareers(); // Refresh careers list
        await fetchDashboardStats(); // Refresh dashboard stats
        return true;
      }
      return false;
    } on TimeoutException catch (e) {
      _error = 'Request timeout: ${e.message}';
      notifyListeners();
      return false;
    } catch (e) {
      _error = 'Error creating career: $e';
      notifyListeners();
      return false;
    }
  }

  // Update career
  Future<bool> updateCareer(int careerId, Map<String, dynamic> careerData) async {
    try {
      final token = _authProvider.token;
      if (token == null) {
        throw Exception('No authentication token');
      }

      final response = await http.put(
        Uri.parse('${await baseUrl}/admin/careers/$careerId'),
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
        body: json.encode(careerData),
      ).timeout(
        const Duration(seconds: 10),
        onTimeout: () {
          throw TimeoutException('Request timeout. The server may be unreachable.');
        },
      );

      if (response.statusCode == 200) {
        await fetchCareers(); // Refresh careers list
        return true;
      }
      return false;
    } on TimeoutException catch (e) {
      _error = 'Request timeout: ${e.message}';
      notifyListeners();
      return false;
    } catch (e) {
      _error = 'Error updating career: $e';
      notifyListeners();
      return false;
    }
  }

  // Delete career
  Future<bool> deleteCareer(int careerId) async {
    try {
      final token = _authProvider.token;
      if (token == null) {
        throw Exception('No authentication token');
      }

      final response = await http.delete(
        Uri.parse('${await baseUrl}/admin/careers/$careerId'),
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
      ).timeout(
        const Duration(seconds: 10),
        onTimeout: () {
          throw TimeoutException('Request timeout. The server may be unreachable.');
        },
      );

      if (response.statusCode == 200) {
        await fetchCareers(); // Refresh careers list
        await fetchDashboardStats(); // Refresh dashboard stats
        return true;
      }
      return false;
    } on TimeoutException catch (e) {
      _error = 'Request timeout: ${e.message}';
      notifyListeners();
      return false;
    } catch (e) {
      _error = 'Error deleting career: $e';
      notifyListeners();
      return false;
    }
  }

  // Fetch top careers analytics
  Future<void> fetchTopCareers() async {
    try {
      final token = _authProvider.token;
      if (token == null) {
        throw Exception('No authentication token');
      }

      final response = await http.get(
        Uri.parse('${await baseUrl}/admin/analytics/top-careers'),
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
      ).timeout(
        const Duration(seconds: 10),
        onTimeout: () {
          throw TimeoutException('Request timeout. The server may be unreachable.');
        },
      );

      if (response.statusCode == 200) {
        _topCareers = json.decode(response.body);
        notifyListeners();
      }
    } on TimeoutException catch (e) {
      if (kDebugMode) {
        print('⏱️  Top careers fetch timeout: ${e.message}');
      }
    } catch (e) {
      if (kDebugMode) {
        print('❌ Top careers fetch error: $e');
      }
    }
  }

  // Fetch user growth analytics
  Future<void> fetchUserGrowth() async {
    try {
      final token = _authProvider.token;
      if (token == null) {
        throw Exception('No authentication token');
      }

      final response = await http.get(
        Uri.parse('${await baseUrl}/admin/analytics/user-growth'),
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
      ).timeout(
        const Duration(seconds: 10),
        onTimeout: () {
          throw TimeoutException('Request timeout. The server may be unreachable.');
        },
      );

      if (response.statusCode == 200) {
        _userGrowth = json.decode(response.body);
        notifyListeners();
      }
    } on TimeoutException catch (e) {
      if (kDebugMode) {
        print('⏱️  User growth fetch timeout: ${e.message}');
      }
    } catch (e) {
      if (kDebugMode) {
        print('❌ User growth fetch error: $e');
      }
    }
  }

  // Clear error
  void clearError() {
    _error = null;
    notifyListeners();
  }
}
