import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../config/api_config.dart';
import '../models/user_model.dart';

/// Menyimpan & mengambil sesi login (token + data user) secara lokal,
/// supaya user tidak perlu login ulang setiap buka aplikasi.
class SessionManager {
  SessionManager._();
  static final SessionManager instance = SessionManager._();

  String? _cachedToken;
  User? _cachedUser;

  Future<void> saveSession({required String token, required User user}) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(StorageKeys.authToken, token);
    await prefs.setString(StorageKeys.userData, jsonEncode(user.toJson()));
    _cachedToken = token;
    _cachedUser = user;
  }

  Future<String?> getToken() async {
    if (_cachedToken != null) return _cachedToken;
    final prefs = await SharedPreferences.getInstance();
    _cachedToken = prefs.getString(StorageKeys.authToken);
    return _cachedToken;
  }

  Future<User?> getUser() async {
    if (_cachedUser != null) return _cachedUser;
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(StorageKeys.userData);
    if (raw == null) return null;
    _cachedUser = User.fromJson(jsonDecode(raw));
    return _cachedUser;
  }

  Future<void> updateUser(User user) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(StorageKeys.userData, jsonEncode(user.toJson()));
    _cachedUser = user;
  }

  Future<bool> isLoggedIn() async {
    final token = await getToken();
    return token != null && token.isNotEmpty;
  }

  Future<void> clearSession() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(StorageKeys.authToken);
    await prefs.remove(StorageKeys.userData);
    _cachedToken = null;
    _cachedUser = null;
  }
}
