import '../config/api_config.dart';
import '../models/user_model.dart';
import 'api_client.dart';
import 'api_exception.dart';
import 'session_manager.dart';

class AuthService {
  AuthService._();
  static final AuthService instance = AuthService._();

  final ApiClient _client = ApiClient.instance;

  Future<User> login({required String email, required String password}) async {
    final data = await _client.post(
      ApiConfig.login,
      withAuth: false,
      body: {'email': email, 'password': password},
    );
    return _saveSessionFromAuthResponse(data);
  }

  Future<User> register({
    required String name,
    required String email,
    required String phone,
    required String password,
    required String passwordConfirmation,
  }) async {
    final data = await _client.post(
      ApiConfig.register,
      withAuth: false,
      body: {
        'name': name,
        'email': email,
        'phone': phone,
        'password': password,
        'password_confirmation': passwordConfirmation,
      },
    );
    return _saveSessionFromAuthResponse(data);
  }

  Future<void> logout() async {
    try {
      await _client.post(ApiConfig.logout);
    } on ApiException {
      // Tetap hapus sesi lokal walau request logout ke server gagal
      // (misal token sudah expired di server) — pengalaman user tetap logout.
    } finally {
      await SessionManager.instance.clearSession();
    }
  }

  /// Memvalidasi apakah token tersimpan masih berlaku, dipanggil saat app start.
  Future<User?> validateSession() async {
    final loggedIn = await SessionManager.instance.isLoggedIn();
    if (!loggedIn) return null;
    try {
      final data = await _client.get(ApiConfig.me);
      final user = User.fromJson(data as Map<String, dynamic>);
      await SessionManager.instance.updateUser(user);
      return user;
    } on ApiException catch (e) {
      if (e.isUnauthorized) {
        await SessionManager.instance.clearSession();
      }
      return null;
    } catch (_) {
      // Masalah jaringan saat startup: jangan logout paksa, biarkan user
      // tetap memakai data sesi lokal yang tersimpan agar tetap bisa pakai app.
      return SessionManager.instance.getUser();
    }
  }

  Future<User> _saveSessionFromAuthResponse(dynamic data) async {
    if (data == null) {
      throw ApiException('Response tidak valid dari server.');
    }
    final map = data as Map<String, dynamic>;

    if (map['user'] == null) {
      throw ApiException('Data user tidak ditemukan dalam response.');
    }
    if (map['token'] == null) {
      throw ApiException('Token tidak ditemukan dalam response.');
    }

    final user = User.fromJson(map['user'] as Map<String, dynamic>);
    final token = map['token'].toString();
    await SessionManager.instance.saveSession(token: token, user: user);
    return user;
  }
}
