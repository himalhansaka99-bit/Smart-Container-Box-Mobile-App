import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class AuthService {
  // Firebase Auth REST API key (from smart-container-box project)
  static const String _apiKey = 'AIzaSyDef8K4wDlgpFykiz4UDSBiGJgjccUNfzg';
  static const String _baseUrl =
      'https://identitytoolkit.googleapis.com/v1/accounts';
  static const String _tokenKey = 'auth_token';
  static const String _emailKey = 'auth_email';

  // ─── Register ───────────────────────────────────────────────────────────────
  static Future<Map<String, dynamic>> register({
    required String email,
    required String password,
  }) async {
    final uri = Uri.parse('$_baseUrl:signUp?key=$_apiKey');
    final res = await http.post(
      uri,
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'email': email,
        'password': password,
        'returnSecureToken': true,
      }),
    ).timeout(const Duration(seconds: 10));

    final data = jsonDecode(res.body) as Map<String, dynamic>;
    if (data.containsKey('error')) {
      throw _parseError(data['error']['message'] as String);
    }
    return data;
  }

  // ─── Login ───────────────────────────────────────────────────────────────────
  static Future<Map<String, dynamic>> login({
    required String email,
    required String password,
  }) async {
    final uri = Uri.parse('$_baseUrl:signInWithPassword?key=$_apiKey');
    final res = await http.post(
      uri,
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'email': email,
        'password': password,
        'returnSecureToken': true,
      }),
    ).timeout(const Duration(seconds: 10));

    final data = jsonDecode(res.body) as Map<String, dynamic>;
    if (data.containsKey('error')) {
      throw _parseError(data['error']['message'] as String);
    }

    // Save token & email
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_tokenKey, data['idToken'] as String);
    await prefs.setString(_emailKey, email);
    return data;
  }

  // ─── Logout ──────────────────────────────────────────────────────────────────
  static Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_tokenKey);
    await prefs.remove(_emailKey);
  }

  // ─── Check login ─────────────────────────────────────────────────────────────
  static Future<bool> isLoggedIn() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.containsKey(_tokenKey);
  }

  static Future<String?> getEmail() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_emailKey);
  }

  // ─── Error parser ────────────────────────────────────────────────────────────
  static String _parseError(String code) {
    switch (code) {
      case 'EMAIL_EXISTS':
        return 'This email is already registered.';
      case 'INVALID_EMAIL':
        return 'Please enter a valid email address.';
      case 'WEAK_PASSWORD':
        return 'Password must be at least 6 characters.';
      case 'EMAIL_NOT_FOUND':
      case 'INVALID_LOGIN_CREDENTIALS':
      case 'INVALID_PASSWORD':
        return 'Invalid email or password.';
      case 'USER_DISABLED':
        return 'This account has been disabled.';
      case 'TOO_MANY_ATTEMPTS_TRY_LATER':
        return 'Too many failed attempts. Please try again later.';
      default:
        return 'Something went wrong. Please try again.';
    }
  }
}
