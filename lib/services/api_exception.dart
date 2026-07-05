/// Exception khusus untuk error yang berasal dari REST API.
///
/// Dengan exception khusus ini, UI bisa menampilkan pesan yang sesuai
/// (misalnya pesan validasi per-field, atau pesan umum) tanpa perlu
/// parsing ulang response di setiap screen.
class ApiException implements Exception {
  final String message;
  final int? statusCode;
  final Map<String, List<String>>? errors;

  ApiException(this.message, {this.statusCode, this.errors});

  /// Mengambil pesan error pertama dari field tertentu, kalau ada.
  /// Berguna untuk validator di TextFormField.
  String? errorFor(String field) {
    if (errors == null) return null;
    final list = errors![field];
    if (list == null || list.isEmpty) return null;
    return list.first;
  }

  /// Apakah error ini karena token tidak valid / kadaluarsa.
  bool get isUnauthorized => statusCode == 401;

  @override
  String toString() => message;
}

/// Exception untuk masalah koneksi (tidak ada internet, server tidak
/// terjangkau, timeout, dsb) — dibedakan dari ApiException supaya UI
/// bisa menampilkan pesan yang lebih ramah ("Periksa koneksi internet").
class NetworkException implements Exception {
  final String message;
  NetworkException([
    this.message =
        "Tidak dapat terhubung ke server. Periksa koneksi internet Anda.",
  ]);

  @override
  String toString() => message;
}
