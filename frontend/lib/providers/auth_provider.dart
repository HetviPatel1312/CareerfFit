import 'package:flutter/material.dart';
import '../models/user.dart';
import '../models/auth_request.dart';
import '../services/api_service.dart';
import '../utils/error_messages.dart';
import '../utils/smart_network_detector.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AuthProvider with ChangeNotifier {
  User? _user;
  bool _isLoading = false;
  String? _error;
  String? _token;

  User? get user => _user;
  bool get isLoading => _isLoading;
  String? get error => _error;
  bool get isAuthenticated => _user != null;
  String? get token => _token;

  void _setLoading(bool loading) {
    _isLoading = loading;
    notifyListeners();
  }

  void _setError(String? error) {
    _error = error;
    notifyListeners();
  }

  void _setUser(User? user) {
    _user = user;
    notifyListeners();
  }

  Future<bool> login(String email, String password,
      {bool isAdmin = false}) async {
    try {
      _setLoading(true);
      _setError(null);

      final request = AuthRequest(email: email, password: password);
      final response = await ApiService.login(request);
      _setUser(response.toUser());
      _token = response.token;
      
      // Save token to SharedPreferences
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('auth_token', response.token);

      return true;
    } catch (e) {
      final errorMsg = e.toString();
      debugPrint('Login error: $errorMsg');
      _setError(ErrorMessages.getUserFriendlyMessage(errorMsg));
      return false;
    } finally {
      _setLoading(false);
    }
  }

  Future<bool> signup(
      String email, String password, String firstName, String lastName) async {
    try {
      _setLoading(true);
      _setError(null);

      final request = AuthRequest(
        email: email,
        password: password,
        firstName: firstName,
        lastName: lastName,
      );
      final response = await ApiService.signup(request);
      _setUser(response.toUser());
      _token = response.token;
      
      // Save token to SharedPreferences
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('auth_token', response.token);

      return true;
    } catch (e) {
      final errorMsg = e.toString();
      debugPrint('Signup error: $errorMsg');
      _setError(ErrorMessages.getUserFriendlyMessage(errorMsg));
      return false;
    } finally {
      _setLoading(false);
    }
  }

  // Convenience wrapper used by some screens that expect a `register` method.
  // Accepts username, email and password and delegates to `signup` by splitting
  // the username into first/last name when possible.
  Future<bool> register(String username, String email, String password) async {
    // Try to derive first and last name from username (best-effort).
    final parts = username.trim().split(RegExp(r'\s+'));
    final firstName = parts.isNotEmpty ? parts.first : '';
    final lastName = parts.length > 1 ? parts.sublist(1).join(' ') : '';
    return await signup(email, password, firstName, lastName);
  }

  Future<void> logout() async {
    await ApiService.logout();
    _setUser(null);
    _setError(null);
    _token = null;
    
    // Clear token from SharedPreferences
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('auth_token');
  }

  Future<bool> updateProfile(String firstName, String lastName, String email) async {
    try {
      _setLoading(true);
      _setError(null);
      final updatedUser = await ApiService.updateProfile(firstName, lastName, email);
      _setUser(updatedUser);
      _setError(null);
      // Force a refresh to ensure all listeners get the update
      notifyListeners();
      return true;
    } catch (e) {
      _setError(ErrorMessages.getUserFriendlyMessage(e.toString()));
      return false;
    } finally {
      _setLoading(false);
    }
  }

  Future<bool> changePassword(String currentPassword, String newPassword) async {
    try {
      _setLoading(true);
      await ApiService.changePassword(currentPassword, newPassword);
      return true;
    } catch (e) {
      _setError(ErrorMessages.getUserFriendlyMessage(e.toString()));
      return false;
    } finally {
      _setLoading(false);
    }
  }

  Future<void> loadUser({bool retryWithDetection = true}) async {
    try {
      _setLoading(true);
      // Load token from SharedPreferences
      final prefs = await SharedPreferences.getInstance();
      _token = prefs.getString('auth_token');
      
      if (_token != null && _token!.isNotEmpty) {
        try {
          final user = await ApiService.getCurrentUser();
          _setUser(user);
          // Token is valid, keep it
        } catch (e) {
          // Check if it's a network/connection error
          final errorStr = e.toString().toLowerCase();
          final isNetworkError = errorStr.contains('timeout') || 
                                 errorStr.contains('socketexception') ||
                                 errorStr.contains('failed host lookup') ||
                                 errorStr.contains('connection refused') ||
                                 errorStr.contains('network is unreachable');
          
          // If network error and retry is enabled, try auto-detection
          if (isNetworkError && retryWithDetection) {
            debugPrint('🔄 Network error detected. Attempting auto-detection...');
            try {
              // Force network detection to find working backend
              await SmartNetworkDetector.clearAutoDetection();
              final detectedUrl = await SmartNetworkDetector.getBestBackendUrl(forceDetection: true);
              debugPrint('✅ Auto-detected backend: $detectedUrl');
              
              // Retry loading user with new URL
              final user = await ApiService.getCurrentUser();
              _setUser(user);
              return; // Success!
            } catch (retryError) {
              debugPrint('⚠️ Auto-detection failed: $retryError');
              // Fall through to clear token
            }
          }
          
          // Token might be expired or invalid, clear it
          _setError(null); // Don't show error on load
          _setUser(null);
          _token = null;
          await prefs.remove('auth_token');
        }
      } else {
        _setUser(null);
        _token = null;
      }
    } catch (e) {
      _setError(null); // Don't show error on load
      _setUser(null);
      _token = null;
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove('auth_token');
    } finally {
      _setLoading(false);
    }
  }

  /// Refresh user data from the server to ensure token is valid
  Future<void> refreshUser() async {
    try {
      // Load token from SharedPreferences if not already loaded
      if (_token == null || _token!.isEmpty) {
        final prefs = await SharedPreferences.getInstance();
        _token = prefs.getString('auth_token');
      }
      
      if (_token != null && _token!.isNotEmpty) {
        try {
          final user = await ApiService.getCurrentUser();
          _setUser(user);
          // Token is valid, keep it
        } catch (e) {
          // Token might be expired or invalid
          _setUser(null);
          _token = null;
          final prefs = await SharedPreferences.getInstance();
          await prefs.remove('auth_token');
          throw Exception('Session expired. Please login again.');
        }
      } else {
        throw Exception('No authentication token found.');
      }
    } catch (e) {
      _setUser(null);
      _token = null;
      rethrow;
    }
  }

  void clearError() {
    _setError(null);
  }
}
