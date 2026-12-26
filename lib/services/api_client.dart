import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;
import 'package:tubes_dppb/services/token_storage.dart';
import 'package:tubes_dppb/utils/api_config.dart';

/// Exception standar untuk error jaringan maupun respons gagal dari REST API.
class ApiException implements Exception {
  const ApiException({
    required this.message,
    this.statusCode,
    this.errors,
  });

  final String message;
  final int? statusCode;
  final Map<String, dynamic>? errors;

  bool get isUnauthorized => statusCode == 401;

  @override
  String toString() => 'ApiException($statusCode): $message';
}

/// HTTP client terpusat untuk seluruh service REST API TELOVED.
///
/// Secara otomatis menyisipkan header `Authorization: Bearer <token>`,
/// menerapkan timeout, parsing JSON, dan menangani error jaringan serta `401`.
class ApiClient {
  ApiClient({
    http.Client? httpClient,
    TokenStorage? tokenStorage,
    this.onUnauthorized,
  })  : _httpClient = httpClient ?? http.Client(),
        _tokenStorage = tokenStorage ?? TokenStorage();

  final http.Client _httpClient;
  final TokenStorage _tokenStorage;

  /// Callback opsional saat server mengembalikan HTTP 401 (token kedaluwarsa),
  /// misalnya untuk mengarahkan pengguna kembali ke halaman Login.
  final FutureOr<void> Function()? onUnauthorized;

  Future<Map<String, String>> _buildHeaders({
    bool requiresAuth = true,
    Map<String, String>? extraHeaders,
  }) async {
    final headers = <String, String>{
      'Accept': 'application/json',
      'Content-Type': 'application/json',
      ...?extraHeaders,
    };

    if (requiresAuth) {
      final token = await _tokenStorage.getToken();
      if (token != null && token.isNotEmpty) {
        headers['Authorization'] = 'Bearer $token';
      }
    }

    return headers;
  }

  Future<dynamic> get(
    String path, {
    Map<String, dynamic>? queryParameters,
    bool requiresAuth = true,
  }) async {
    final uri = ApiConfig.buildUri(path, queryParameters);
    final headers = await _buildHeaders(requiresAuth: requiresAuth);
    return _sendRequest(
      () => _httpClient
          .get(uri, headers: headers)
          .timeout(ApiConfig.requestTimeout),
    );
  }

  Future<dynamic> post(
    String path, {
    Map<String, dynamic>? body,
    bool requiresAuth = true,
  }) async {
    final uri = ApiConfig.buildUri(path);
    final headers = await _buildHeaders(requiresAuth: requiresAuth);
    return _sendRequest(
      () => _httpClient
          .post(
            uri,
            headers: headers,
            body: body != null ? jsonEncode(body) : null,
          )
          .timeout(ApiConfig.requestTimeout),
    );
  }

  Future<dynamic> put(
    String path, {
    Map<String, dynamic>? body,
    bool requiresAuth = true,
  }) async {
    final uri = ApiConfig.buildUri(path);
    final headers = await _buildHeaders(requiresAuth: requiresAuth);
    return _sendRequest(
      () => _httpClient
          .put(
            uri,
            headers: headers,
            body: body != null ? jsonEncode(body) : null,
          )
          .timeout(ApiConfig.requestTimeout),
    );
  }

  Future<dynamic> patch(
    String path, {
    Map<String, dynamic>? body,
    bool requiresAuth = true,
  }) async {
    final uri = ApiConfig.buildUri(path);
    final headers = await _buildHeaders(requiresAuth: requiresAuth);
    return _sendRequest(
      () => _httpClient
          .patch(
            uri,
            headers: headers,
            body: body != null ? jsonEncode(body) : null,
          )
          .timeout(ApiConfig.requestTimeout),
    );
  }

  Future<dynamic> delete(
    String path, {
    Map<String, dynamic>? body,
    bool requiresAuth = true,
  }) async {
    final uri = ApiConfig.buildUri(path);
    final headers = await _buildHeaders(requiresAuth: requiresAuth);
    return _sendRequest(
      () => _httpClient
          .delete(
            uri,
            headers: headers,
            body: body != null ? jsonEncode(body) : null,
          )
          .timeout(ApiConfig.requestTimeout),
    );
  }

  Future<dynamic> _sendRequest(
    Future<http.Response> Function() requestFn,
  ) async {
    try {
      final response = await requestFn();
      return await _handleResponse(response);
    } on SocketException {
      throw const ApiException(
        message: 'Tidak dapat terhubung ke server. Periksa koneksi internet Anda.',
      );
    } on TimeoutException {
      throw const ApiException(
        message: 'Koneksi ke server timeout. Silakan coba lagi.',
      );
    } on http.ClientException {
      throw const ApiException(
        message: 'Terjadi kesalahan jaringan saat menghubungi server.',
      );
    } on FormatException {
      throw const ApiException(
        message: 'Format data dari server tidak valid.',
      );
    }
  }

  Future<dynamic> _handleResponse(http.Response response) async {
    final statusCode = response.statusCode;
    dynamic decoded;

    if (response.body.isNotEmpty) {
      try {
        decoded = jsonDecode(response.body);
      } on FormatException {
        if (statusCode >= 200 && statusCode < 300) {
          throw ApiException(
            message: 'Format data dari server tidak valid.',
            statusCode: statusCode,
          );
        }
        // Respons error non-JSON (mis. halaman HTML 502/504) tetap ditangani
        // di bawah agar statusCode HTTP tetap terbaca.
        decoded = null;
      }
    }

    if (statusCode >= 200 && statusCode < 300) {
      return decoded;
    }

    if (statusCode == 401) {
      await _tokenStorage.clearSession();
      if (onUnauthorized != null) {
        await onUnauthorized!();
      }
    }

    String message = 'Terjadi kesalahan pada server (HTTP $statusCode).';
    Map<String, dynamic>? errors;

    if (decoded is Map<String, dynamic>) {
      if (decoded['message'] is String && (decoded['message'] as String).isNotEmpty) {
        message = decoded['message'] as String;
      } else if (decoded['error'] is String && (decoded['error'] as String).isNotEmpty) {
        message = decoded['error'] as String;
      }
      if (decoded['errors'] is Map<String, dynamic>) {
        errors = decoded['errors'] as Map<String, dynamic>;
      }
    }

    throw ApiException(
      message: message,
      statusCode: statusCode,
      errors: errors,
    );
  }

  void dispose() {
    _httpClient.close();
  }
}
