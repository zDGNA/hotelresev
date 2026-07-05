/// Konfigurasi terkait koneksi ke REST API Laravel.
///
/// CATATAN PENTING:
/// - Saat menjalankan di Android Emulator, `localhost` milik komputer host
///   diakses lewat alias `10.0.2.2`, BUKAN `localhost` atau `127.0.0.1`.
/// - Saat menjalankan di device fisik (HP asli), gunakan IP lokal komputer
///   kamu di jaringan yang sama, contoh: `http://192.168.1.10:8000/api`.
/// - Saat menjalankan di iOS Simulator atau Chrome (flutter run -d chrome),
///   `localhost` biasanya berfungsi normal.
class ApiConfig {
  ApiConfig._();

  /// Ganti sesuai environment kamu. Lihat catatan di atas.
  static const String baseUrl = "http://10.0.2.2:8000/api";

  static const Duration timeoutDuration = Duration(seconds: 15);

  // Endpoints
  static const String login = "/auth/login";
  static const String register = "/auth/register";
  static const String logout = "/auth/logout";
  static const String me = "/auth/me";

  static const String rooms = "/rooms";
  static String roomDetail(String id) => "/rooms/$id";
  static String roomAvailability(String id) => "/rooms/$id/availability";

  static const String bookings = "/bookings";
  static String bookingDetail(String id) => "/bookings/$id";
  static String bookingCancel(String id) => "/bookings/$id/cancel";

  static const String transactions = "/transactions";

  static const String profile = "/profile";
  static const String changePassword = "/profile/password";
}

/// Key-key yang dipakai untuk menyimpan data lokal (SharedPreferences).
class StorageKeys {
  StorageKeys._();

  static const String authToken = "auth_token";
  static const String userData = "user_data";
}
