import 'dart:async';

import 'package:tubes_dppb/models/auth_response.dart';
import 'package:tubes_dppb/services/api_client.dart';
import 'package:tubes_dppb/services/token_storage.dart';
import 'package:tubes_dppb/utils/api_config.dart';

/// Service autentikasi multi-role (`buyer`, `seller`, `admin`) untuk TELOVED.
///
/// Mengelola login, registrasi publik (khusus Buyer & Seller sesuai BR-05),
/// penyimpanan Bearer Token secara lokal, pengecekan Auto-Login, logout,
/// serta penerusan callback `401 Unauthorized`.
class AuthService {
  factory AuthService({
    ApiClient? apiClient,
    TokenStorage? tokenStorage,
    FutureOr<void> Function()? onUnauthorized,
  }) {
    final storage = tokenStorage ?? TokenStorage();
    return AuthService._(
      tokenStorage: storage,
      apiClient: apiClient ??
          ApiClient(
            tokenStorage: storage,
            onUnauthorized: onUnauthorized,
          ),
    );
  }

  AuthService._({
    required TokenStorage tokenStorage,
    required ApiClient apiClient,
  })  : _tokenStorage = tokenStorage,
        _apiClient = apiClient;

  final TokenStorage _tokenStorage;
  final ApiClient _apiClient;

  /// Role yang diizinkan untuk registrasi publik (BR-05).
  static const Set<String> allowedPublicRoles = {'buyer', 'seller'};

  /// Login ke REST API (`POST /auth/login`) lalu menyimpan `token`, `user_id`,
  /// dan `role` ke local storage.
  Future<AuthResponse> login(String email, String password) async {
    final response = await _apiClient.post(
      ApiConfig.login,
      requiresAuth: false,
      body: {
        'email': email.trim(),
        'password': password,
      },
    );

    if (response is! Map<String, dynamic>) {
      throw const ApiException(
        message: 'Format respons login dari server tidak valid.',
      );
    }

    final authResponse = AuthResponse.fromJson(response);
    if (!authResponse.hasToken) {
      throw const ApiException(
        message: 'Token autentikasi tidak ditemukan pada respons login.',
      );
    }

    await _tokenStorage.saveSession(
      token: authResponse.token,
      role: authResponse.user.role,
      userId: authResponse.user.id > 0 ? authResponse.user.id : null,
    );

    return authResponse;
  }

  /// Registrasi akun baru (`POST /auth/register`) khusus role `buyer` atau `seller`.
  ///
  /// Sesuai aturan bisnis BR-05, role `admin` tidak dapat mendaftar secara publik.
  Future<AuthResponse> register({
    required String name,
    required String email,
    required String password,
    required String role,
  }) async {
    final normalizedRole = role.trim().toLowerCase();
    if (!allowedPublicRoles.contains(normalizedRole)) {
      throw const ApiException(
        message: 'Registrasi publik hanya tersedia untuk role Buyer atau Seller.',
      );
    }

    final response = await _apiClient.post(
      ApiConfig.register,
      requiresAuth: false,
      body: {
        'name': name.trim(),
        'email': email.trim(),
        'password': password,
        'role': normalizedRole,
      },
    );

    if (response is! Map<String, dynamic>) {
      throw const ApiException(
        message: 'Format respons registrasi dari server tidak valid.',
      );
    }

    final authResponse = AuthResponse.fromJson(response);
    if (authResponse.hasToken) {
      await _tokenStorage.saveSession(
        token: authResponse.token,
        role: authResponse.user.role,
        userId: authResponse.user.id > 0 ? authResponse.user.id : null,
      );
    }

    return authResponse;
  }

  /// Mengambil Bearer Token yang tersimpan secara lokal (untuk `ApiClient` & Auto-Login).
  Future<String?> getToken() => _tokenStorage.getToken();

  /// Mengambil role pengguna (`buyer`, `seller`, atau `admin`) dari local storage.
  Future<String?> getUserRole() => _tokenStorage.getRole();

  /// Mengambil ID pengguna yang tersimpan secara lokal.
  Future<int?> getUserId() => _tokenStorage.getUserId();

  /// Mengecek apakah sesi token lokal tersedia untuk Auto-Login.
  Future<bool> hasValidSession() => _tokenStorage.hasValidSession();

  /// Mengambil profil pengguna aktif (`GET /auth/me`) untuk memverifikasi token.
  ///
  /// Jika server mengembalikan `401 Unauthorized`, `ApiClient` otomatis
  /// membersihkan sesi lokal dan memicu callback `onUnauthorized`.
  Future<AuthUser> getCurrentUser() async {
    final response = await _apiClient.get(
      ApiConfig.profile,
      requiresAuth: true,
    );

    if (response is! Map<String, dynamic>) {
      throw const ApiException(
        message: 'Format data profil pengguna tidak valid.',
      );
    }

    final payload = response['data'] is Map<String, dynamic>
        ? response['data'] as Map<String, dynamic>
        : response['user'] is Map<String, dynamic>
            ? response['user'] as Map<String, dynamic>
            : response;

    return AuthUser.fromJson(payload);
  }

  /// Logout dari aplikasi: memanggil endpoint logout API (jika tersedia)
  /// dan selalu menghapus token serta sesi lokal.
  Future<void> logout() async {
    try {
      final hasToken = await _tokenStorage.hasValidSession();
      if (hasToken) {
        await _apiClient.post(
          ApiConfig.logout,
          requiresAuth: true,
        );
      }
    } catch (_) {
      // Tetap lanjutkan pembersihan sesi lokal meskipun server mengembalikan error.
    } finally {
      await _tokenStorage.clearSession();
    }
  }

  /// Membersihkan sesi lokal secara eksplisit (mis. saat menangani `401`).
  Future<void> clearSession() => _tokenStorage.clearSession();
}
