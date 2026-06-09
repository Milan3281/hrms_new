import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/user.dart';
import '../services/api_service.dart';
import '../utils/logger.dart';

class AuthProvider extends ChangeNotifier {
  AuthUser? _user;
  bool _isLoading = false;
  String? _errorMessage;
  final ApiService _apiService = ApiService();

  AuthUser? get user => _user;
  bool get isLoading => _isLoading;
  bool get isAuthenticated => _user != null;
  String? get errorMessage => _errorMessage;

  Future<bool> login(String email, String password) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    final result = await _apiService.login(email, password);

    _isLoading = false;

    if (result['success'] == true && result['user'] != null) {
      _user = result['user'] as AuthUser;
      notifyListeners();
      return true;
    }

    _errorMessage = result['message'] as String?;
    notifyListeners();
    return false;
  }

  Future<void> logout() async {
    await _apiService.logout();
    _user = null;
    notifyListeners();
  }

  /// Call on app start to restore session from stored token.
  Future<void> checkAuth() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('access_token');
    final userJson = prefs.getString('auth_user');

    if (token != null && userJson != null) {
      try {
        _user = AuthUser.fromJson(jsonDecode(userJson));
        notifyListeners();
      } catch (e) {
        appLogger.e('Error restoring session: $e');
        await logout();
      }
    } else {
      // Incomplete session found, clear it.
      await logout();
    }
  }
}
