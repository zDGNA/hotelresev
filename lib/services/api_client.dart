import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import '../config/api_config.dart';
import 'api_exception.dart';
import 'session_manager.dart';

/// Wrapper tipis di atas package:http yang menangani hal-hal berulang:
/// - menambahkan base URL & header standar
/// - menyisipkan Bearer token otomatis kalau ada sesi login
/// - parsing body JSON & melempar [ApiException] / [NetworkException]
///   dengan pesan yang konsisten, supaya tiap service tidak perlu
///   menulis ulang try-catch yang sama.
class ApiClient {
  ApiClient._();
  static final ApiClient instance = ApiClient._();

  Future<Map<String, String>> _headers({bool withAuth = true}) async {
    final headers = {
      'Accept': 'application/json',
      'Content-Type': 'application/json',
    };
    if (withAuth) {
      final token = await SessionManager.instance.getToken();
      if (token != null) {
        headers['Authorization'] = 'Bearer $token';
      }
    }
    return headers;
  }

  Uri _uri(String path, [Map<String, dynamic>? query]) {
    final cleanQuery = query?.map((k, v) => MapEntry(k, v?.toString()));
    cleanQuery?.removeWhere((k, v) => v == null);
    return Uri.parse('${ApiConfig.baseUrl}$path').replace(
      queryParameters: (cleanQuery != null && cleanQuery.isNotEmpty)
          ? cleanQuery.cast<String, String>()
          : null,
    );
  }

  Future<dynamic> get(
    String path, {
    Map<String, dynamic>? query,
    bool withAuth = true,
  }) async {
    return _send(() async {
      final res = await http
          .get(_uri(path, query), headers: await _headers(withAuth: withAuth))
          .timeout(ApiConfig.timeoutDuration);
      return res;
    });
  }

  Future<dynamic> post(
    String path, {
    Map<String, dynamic>? body,
    bool withAuth = true,
  }) async {
    return _send(() async {
      final res = await http
          .post(
            _uri(path),
            headers: await _headers(withAuth: withAuth),
            body: jsonEncode(body ?? {}),
          )
          .timeout(ApiConfig.timeoutDuration);
      return res;
    });
  }

  Future<dynamic> put(
    String path, {
    Map<String, dynamic>? body,
    bool withAuth = true,
  }) async {
    return _send(() async {
      final res = await http
          .put(
            _uri(path),
            headers: await _headers(withAuth: withAuth),
            body: jsonEncode(body ?? {}),
          )
          .timeout(ApiConfig.timeoutDuration);
      return res;
    });
  }

  Future<dynamic> delete(String path, {bool withAuth = true}) async {
    return _send(() async {
      final res = await http
          .delete(_uri(path), headers: await _headers(withAuth: withAuth))
          .timeout(ApiConfig.timeoutDuration);
      return res;
    });
  }

  /// Membungkus eksekusi request, menangani error koneksi, lalu
  /// mendelegasikan parsing response ke [_parseResponse].
  Future<dynamic> _send(Future<http.Response> Function() request) async {
    try {
      final res = await request();
      return _parseResponse(res);
    } on SocketException {
      throw NetworkException();
    } on HttpException {
      throw NetworkException();
    } on FormatException {
      throw ApiException("Format respons server tidak valid.");
    } catch (e) {
      if (e is ApiException || e is NetworkException) rethrow;
      throw NetworkException(
        "Permintaan gagal: batas waktu habis atau jaringan bermasalah.",
      );
    }
  }

  dynamic _parseResponse(http.Response res) {
    Map<String, dynamic> decoded = {};
    try {
      if (res.body.isNotEmpty) {
        decoded = jsonDecode(res.body) as Map<String, dynamic>;
      }
    } catch (_) {
      // Body bukan JSON valid (misalnya server mengembalikan halaman HTML error).
      if (res.statusCode >= 200 && res.statusCode < 300) {
        return null;
      }
      throw ApiException(
        "Terjadi kesalahan pada server (${res.statusCode}).",
        statusCode: res.statusCode,
      );
    }

    final success = decoded['success'] == true;
    final message = decoded['message'] as String? ?? '';

    if (res.statusCode >= 200 && res.statusCode < 300 && success) {
      final data = decoded['data'];
      return data;
    }

    Map<String, List<String>>? parsedErrors;
    if (decoded['errors'] is Map) {
      parsedErrors = (decoded['errors'] as Map).map(
        (key, value) => MapEntry(
          key.toString(),
          value is List
              ? value.map((e) => e.toString()).toList()
              : [value.toString()],
        ),
      );
    }

    throw ApiException(
      message.isNotEmpty ? message : "Terjadi kesalahan. Silakan coba lagi.",
      statusCode: res.statusCode,
      errors: parsedErrors,
    );
  }
}
