// lib/providers/auth_provider.dart
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../services/api_service.dart';

class AuthProvider extends ChangeNotifier {
  bool _isLoading = false;
  String? _errorMessage;
  bool _isAuthenticated = false;
  String? _userRole;
  String? _userToken;
  String? _userName;

  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  bool get isAuthenticated => _isAuthenticated;
  String? get userRole => _userRole;
  String? get userToken => _userToken;
  String? get userName => _userName;

  Future<bool> checkAuthStatus() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('user_token');
    if (token != null && token.isNotEmpty) {
      _isAuthenticated = true;
      _userToken = token;
      _userRole = prefs.getString('user_role');
      _userName = prefs.getString('user_name');
      notifyListeners();
      return true;
    }
    return false;
  }

  // Login avec mot de passe
  Future<bool> login(String phoneNumber, String password) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    final data = await ApiService.login(
      phoneNumber: phoneNumber,
      password: password,
    );

    _isLoading = false;

    if (data != null) {
      _isAuthenticated = true;
      _userToken = data['access'];
      _userRole = data['role'];
      _userName = data['full_name'];
      notifyListeners();
      return true;
    } else {
      _errorMessage = "Numero ou mot de passe incorrect";
      notifyListeners();
      return false;
    }
  }

  // Inscription
  Future<bool> signup({
    required String fullName,
    required String phoneNumber,
    required String password,
    required String role,
    String? nomAtelier,
    String? ville,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    final data = await ApiService.signup(
      fullName: fullName,
      phoneNumber: phoneNumber,
      password: password,
      role: role,
      nomAtelier: nomAtelier,
      ville: ville,
    );

    _isLoading = false;

    if (data != null) {
      _isAuthenticated = true;
      _userToken = data['access'];
      _userRole = data['role'];
      _userName = data['full_name'];
      notifyListeners();
      return true;
    } else {
      _errorMessage = "Erreur lors de l'inscription";
      notifyListeners();
      return false;
    }
  }

  // Completer le profil apres OTP
  Future<bool> completeProfile({
    required String phoneNumber,
    required String fullName,
    required String password,
    required String role,
    String? nomAtelier,
    String? ville,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    final data = await ApiService.completeProfile(
      phoneNumber: phoneNumber,
      fullName: fullName,
      password: password,
      role: role,
      nomAtelier: nomAtelier,
      ville: ville,
    );

    _isLoading = false;

    if (data != null) {
      _isAuthenticated = true;
      _userToken = data['access'];
      _userRole = data['role'];
      _userName = data['full_name'];
      notifyListeners();
      return true;
    } else {
      _errorMessage = "Erreur lors de la finalisation du profil";
      notifyListeners();
      return false;
    }
  }

  // OTP
  Future<bool> sendOTP(String phoneNumber) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();
    final success = await ApiService.requestOTP(phoneNumber);
    _isLoading = false;
    if (!success) {
      _errorMessage = "Erreur d'envoi du code";
    }
    notifyListeners();
    return success;
  }

  Future<Map<String, dynamic>?> verifyOTP(
    String phoneNumber,
    String otp,
  ) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();
    final data = await ApiService.verifyOTP(phoneNumber, otp);
    _isLoading = false;
    if (data != null) {
      _isAuthenticated = true;
      _userToken = data['access'];
      _userRole = data['role'];
      _userName = data['full_name'];
      notifyListeners();
      return data;
    } else {
      _errorMessage = "Code invalide";
      notifyListeners();
      return null;
    }
  }

  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();
    _isAuthenticated = false;
    _userToken = null;
    _userRole = null;
    _userName = null;
    _errorMessage = null;
    notifyListeners();
  }

  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }
}
