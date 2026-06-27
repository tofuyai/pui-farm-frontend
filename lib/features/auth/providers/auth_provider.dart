import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../core/network/api_service.dart';
import '../../../core/constants/api_endpoints.dart';
import '../../../core/services/notification_service.dart';
import '../data/user_model.dart';

class AuthProvider extends ChangeNotifier {
  final ApiService _apiService = apiService;

  bool _isLoading = false;
  String? _token;
  User? _user;
  String? _errorMessage;

  bool get isLoading => _isLoading;
  bool get isAuthenticated => _token != null && _user != null;
  User? get user => _user;
  String? get errorMessage => _errorMessage;
  String get userRole => _user?.role ?? 'karyawan';
  bool get isAdmin => _user?.isAdmin ?? false;
  bool get isKaryawan => _user?.isKaryawan ?? true;

  // Check for existing token and auto-login
  Future<void> tryAutoLogin() async {
    final prefs = await SharedPreferences.getInstance();
    final savedToken = prefs.getString('auth_token');

    if (savedToken == null || savedToken.isEmpty) {
      return;
    }

    _token = savedToken;
    notifyListeners();

    try {
      final response = await _apiService.get(ApiEndpoints.profile);
      if (response.data['success'] == true) {
        _user = User.fromJson(response.data['data']);
        notifyListeners();
        _syncFcmToken();
      } else {
        await _clearAuth();
      }
    } catch (e) {
      // Token might be expired or invalid
      await _clearAuth();
    }
  }

  // Login function
  Future<bool> login(String email, String password) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final response = await _apiService.post(
        ApiEndpoints.login,
        data: {
          'email': email,
          'password': password,
        },
      );

      if (response.data['success'] == true) {
        final data = response.data['data'];
        _token = data['token'] as String;
        _user = User.fromJson(data['user']);

        // Save token to local storage
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString('auth_token', _token!);

        _isLoading = false;
        notifyListeners();
        _syncFcmToken();
        return true;
      } else {
        _errorMessage = response.data['message'] ?? 'Login gagal';
        _isLoading = false;
        notifyListeners();
        return false;
      }
    } catch (e) {
      _errorMessage = _getErrorMessage(e);
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  // Logout function
  Future<void> logout() async {
    _isLoading = true;
    notifyListeners();

    try {
      await _apiService.post(ApiEndpoints.logout);
    } catch (_) {
      // Ignore errors on logout
    }

    await _clearAuth();
    _isLoading = false;
    notifyListeners();
  }

  Future<void> _clearAuth() async {
    _token = null;
    _user = null;
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('auth_token');
    notifyListeners();
  }

  String _getErrorMessage(dynamic error) {
    if (error.toString().contains('SocketException')) {
      return 'Tidak dapat terhubung ke server. Periksa koneksi internet Anda.';
    }
    if (error.toString().contains('connection timeout')) {
      return 'Koneksi timeout. Server tidak merespons.';
    }
    return 'Terjadi kesalahan. Silakan coba lagi.';
  }

  // Update FCM Token
  Future<void> updateFcmToken(String token) async {
    try {
      await _apiService.put(
        ApiEndpoints.updateFcmToken,
        data: {'fcm_token': token},
      );
    } catch (e) {
      debugPrint('Failed to update FCM token: $e');
    }
  }

  // Sync FCM token
  Future<void> _syncFcmToken() async {
    try {
      final token = await NotificationService().getToken();
      if (token != null) {
        await updateFcmToken(token);
      }
    } catch (e) {
      debugPrint('Failed to sync FCM token: $e');
    }
  }

  // Refresh user profile
  Future<void> refreshProfile() async {
    if (_token == null) return;

    try {
      final response = await _apiService.get(ApiEndpoints.profile);
      if (response.data['success'] == true) {
        _user = User.fromJson(response.data['data']);
        notifyListeners();
      }
    } catch (e) {
      debugPrint('Failed to refresh profile: $e');
    }
  }
}