import 'package:flutter/material.dart';
import '../services/api_service.dart';
import '../models/career_recommendation.dart';

class CareerProvider with ChangeNotifier {
  List<Map<String, dynamic>> _userCareers = [];
  List<Map<String, dynamic>> _bookmarkedCareers = [];
  CareerRecommendation? _selectedCareer;
  bool _isGlobalLoading = false;
  final Set<int> _loadingCareerIds = {};
  String? _error;

  List<Map<String, dynamic>> get userCareers => _userCareers;
  List<Map<String, dynamic>> get bookmarkedCareers => _bookmarkedCareers;
  CareerRecommendation? get selectedCareer => _selectedCareer;
  bool get isGlobalLoading => _isGlobalLoading;
  String? get error => _error;

  // Use this for global loading states (like fetching full lists)
  bool get isLoading => _isGlobalLoading; 

  bool isCareerLoading(int careerId) => _loadingCareerIds.contains(careerId);

  void _setGlobalLoading(bool loading) {
    _isGlobalLoading = loading;
    notifyListeners();
  }

  void _setCareerLoading(int careerId, bool loading) {
    if (loading) {
      _loadingCareerIds.add(careerId);
    } else {
      _loadingCareerIds.remove(careerId);
    }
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

  void _setBookmarkedCareers(List<Map<String, dynamic>> careers) {
    _bookmarkedCareers = careers;
    notifyListeners();
  }

  Future<void> loadUserCareers() async {
    try {
      _setGlobalLoading(true);
      _setError(null);
      final careers = await ApiService.getUserCareers();
      _setUserCareers(careers);
    } catch (e) {
      _setError(e.toString());
    } finally {
      _setGlobalLoading(false);
    }
  }

  Future<void> loadBookmarkedCareers() async {
    try {
      _setGlobalLoading(true);
      _setError(null);
      final careers = await ApiService.getBookmarkedCareers();
      _setBookmarkedCareers(careers);
    } catch (e) {
      _setError(e.toString());
    } finally {
      _setGlobalLoading(false);
    }
  }

  Future<bool> addCareerToDashboard(int careerId, int matchScore) async {
    try {
      _setCareerLoading(careerId, true);
      await ApiService.addCareerToDashboard(careerId, matchScore);
      // Determine if we need to refresh the whole list. 
      // For now, yes, to keep Tab 3 in sync.
      // We skip setting global loading inside this subsequent call? 
      // loadUserCareers sets it. It's fine.
      await loadUserCareers(); 
      return true;
    } catch (e) {
      _setError(e.toString());
      return false;
    } finally {
      _setCareerLoading(careerId, false);
    }
  }

  Future<bool> removeCareerFromDashboard(int careerId) async {
    try {
      _setCareerLoading(careerId, true);
      await ApiService.removeCareerFromDashboard(careerId);
      await loadUserCareers(); 
      return true;
    } catch (e) {
      _setError(e.toString());
      return false;
    } finally {
      _setCareerLoading(careerId, false);
    }
  }

  Future<bool> updateCareerProgress(int careerId, int currentStep) async {
    try {
      _setCareerLoading(careerId, true);
      await ApiService.updateCareerProgress(careerId, currentStep);
      await loadUserCareers(); 
      return true;
    } catch (e) {
      _setError(e.toString());
      return false;
    } finally {
      _setCareerLoading(careerId, false);
    }
  }

  Future<bool> bookmarkCareer(int careerId, bool isBookmarked) async {
    try {
      _setCareerLoading(careerId, true);
      await ApiService.bookmarkCareer(careerId, isBookmarked);
      await refreshBookmarkedCareers(); // Silent refresh
      return true;
    } catch (e) {
      _setError(e.toString());
      return false;
    } finally {
      _setCareerLoading(careerId, false);
    }
  }

  Future<void> refreshBookmarkedCareers() async {
    try {
      final careers = await ApiService.getBookmarkedCareers();
      _setBookmarkedCareers(careers);
    } catch (e) {
      // Error refreshing bookmarks: $e
    }
  }

  void clearError() {
    _setError(null);
  }

  Future<void> fetchCareerDetails(int careerId) async {
    try {
      _setGlobalLoading(true);
      _setError(null);
      _selectedCareer = null;
      final career = await ApiService.getCareerDetails(careerId);
      _selectedCareer = career;
      notifyListeners();
    } catch (e) {
      _setError(e.toString());
    } finally {
      _setGlobalLoading(false);
    }
  }

  void clearSelectedCareer() {
    _selectedCareer = null;
    notifyListeners();
  }
}
