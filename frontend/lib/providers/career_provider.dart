import 'package:flutter/material.dart';
import '../services/api_service.dart';

class CareerProvider with ChangeNotifier {
  List<Map<String, dynamic>> _userCareers = [];
  bool _isLoading = false;
  String? _error;

  List<Map<String, dynamic>> get userCareers => _userCareers;
  bool get isLoading => _isLoading;
  String? get error => _error;

  void _setLoading(bool loading) {
    _isLoading = loading;
    notifyListeners();
  }

  void _setError(String? error) {
    _error = error;
    notifyListeners();
  }

  void _setUserCareers(List<Map<String, dynamic>> careers) {
    _userCareers = careers;
    notifyListeners();
  }

  Future<void> loadUserCareers() async {
    try {
      _setLoading(true);
      _setError(null);
      final careers = await ApiService.getUserCareers();
      _setUserCareers(careers);
    } catch (e) {
      _setError(e.toString());
    } finally {
      _setLoading(false);
    }
  }

  Future<bool> addCareerToDashboard(int careerId, int matchScore) async {
    try {
      _setLoading(true);
      await ApiService.addCareerToDashboard(careerId, matchScore);
      await loadUserCareers(); // Refresh the list
      return true;
    } catch (e) {
      _setError(e.toString());
      return false;
    } finally {
      _setLoading(false);
    }
  }

  Future<bool> removeCareerFromDashboard(int careerId) async {
    try {
      _setLoading(true);
      await ApiService.removeCareerFromDashboard(careerId);
      await loadUserCareers(); // Refresh the list
      return true;
    } catch (e) {
      _setError(e.toString());
      return false;
    } finally {
      _setLoading(false);
    }
  }

  Future<bool> updateCareerProgress(int careerId, int currentStep) async {
    try {
      _setLoading(true);
      await ApiService.updateCareerProgress(careerId, currentStep);
      await loadUserCareers(); // Refresh the list
      return true;
    } catch (e) {
      _setError(e.toString());
      return false;
    } finally {
      _setLoading(false);
    }
  }

  Future<bool> bookmarkCareer(int careerId, bool isBookmarked) async {
    try {
      _setLoading(true);
      await ApiService.bookmarkCareer(careerId, isBookmarked);
      await loadUserCareers(); // Refresh the list
      return true;
    } catch (e) {
      _setError(e.toString());
      return false;
    } finally {
      _setLoading(false);
    }
  }

  void clearError() {
    _setError(null);
  }
}

