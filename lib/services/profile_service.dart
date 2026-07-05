import '../config/api_config.dart';
import '../models/user_model.dart';
import 'api_client.dart';
import 'session_manager.dart';

class ProfileService {
  ProfileService._();
  static final ProfileService instance = ProfileService._();

  final ApiClient _client = ApiClient.instance;

  Future<User> updateProfile({
    required String name,
    required String phone,
  }) async {
    final data = await _client.put(
      ApiConfig.profile,
      body: {'name': name, 'phone': phone},
    );
    final user = User.fromJson(data as Map<String, dynamic>);
    await SessionManager.instance.updateUser(user);
    return user;
  }

  Future<void> changePassword({
    required String currentPassword,
    required String newPassword,
    required String newPasswordConfirmation,
  }) async {
    await _client.put(
      ApiConfig.changePassword,
      body: {
        'current_password': currentPassword,
        'new_password': newPassword,
        'new_password_confirmation': newPasswordConfirmation,
      },
    );
  }
}
