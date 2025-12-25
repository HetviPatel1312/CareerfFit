import 'package:flutter/material.dart';
import '../models/user.dart';
import '../models/auth_request.dart';
import '../services/api_service.dart';

class AuthProvider with ChangeNotifier {
  User? _user;
  bool _isLoading = false;
  String? _error;

  User? get user => _user;
  bool get isLoading => _isLoading;
  String? get error => _error;
  bool get isAuthenticated => _user != null;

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

      return true;
    } catch (e) {
      _setError(e.toString());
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

      return true;
    } catch (e) {
      _setError(e.toString());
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
  }

  Future<void> loadUser() async {
    try {
      _setLoading(true);
      final user = await ApiService.getCurrentUser();
      _setUser(user);
    } catch (e) {
      _setError(e.toString());
      _setUser(null);
    } finally {
      _setLoading(false);
    }
  }

  void clearError() {
    _setError(null);
  }
}
