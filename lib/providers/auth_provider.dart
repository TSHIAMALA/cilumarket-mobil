import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/user_model.dart';
import '../services/api_service.dart';

enum AuthStatus { unknown, authenticated, unauthenticated, loading }

class AuthProvider extends ChangeNotifier {
  final ApiService _apiService = ApiService();

  AuthStatus _status = AuthStatus.unknown;
  UserModel? _user;
  String? _email;
  String? _password;
  String _errorMessage = '';

  AuthStatus get status => _status;
  UserModel? get user => _user;
  String? get email => _email;
  String? get password => _password;
  String get errorMessage => _errorMessage;
  bool get isAuthenticated => _status == AuthStatus.authenticated;

  AuthProvider() {
    _tryAutoLogin();
  }

  /// Tente de se reconnecter automatiquement
  Future<void> _tryAutoLogin() async {
    final prefs = await SharedPreferences.getInstance();
    final savedEmail = prefs.getString('user_email');
    final savedPassword = prefs.getString('user_password');

    if (savedEmail != null && savedPassword != null) {
      await login(savedEmail, savedPassword, rememberMe: true);
    } else {
      _status = AuthStatus.unauthenticated;
      notifyListeners();
    }
  }

  /// Connexion utilisateur
  Future<bool> login(String email, String password, {bool rememberMe = false}) async {
    _status = AuthStatus.loading;
    _errorMessage = '';
    notifyListeners();

    final response = await _apiService.authenticate(email, password);

    if (response.isSuccess && response.data != null) {
      final userData = response.data;
      debugPrint('=== LOGIN DEBUG ===');
      debugPrint('Login: $email');
      debugPrint('API Response data: $userData');
      debugPrint('userType from API: ${userData['userType']}');
      debugPrint('===================');
      if (userData is Map<String, dynamic> && userData['id'] != null && userData['id'] != '') {
        _user = UserModel.fromJson(userData);
        debugPrint('Parsed UserModel userType: ${_user!.userType}');
        _email = email;
        _password = password;
        _status = AuthStatus.authenticated;

        if (rememberMe) {
          final prefs = await SharedPreferences.getInstance();
          await prefs.setString('user_email', email);
          await prefs.setString('user_password', password);
        }

        notifyListeners();
        return true;
      } else {
        _errorMessage = response.message;
        _status = AuthStatus.unauthenticated;
        notifyListeners();
        return false;
      }
    } else {
      _errorMessage = response.message;
      _status = AuthStatus.unauthenticated;
      notifyListeners();
      return false;
    }
  }

  /// Déconnexion
  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('user_email');
    await prefs.remove('user_password');

    _user = null;
    _email = null;
    _password = null;
    _status = AuthStatus.unauthenticated;
    _errorMessage = '';
    notifyListeners();
  }

  @override
  void dispose() {
    _apiService.dispose();
    super.dispose();
  }
}
