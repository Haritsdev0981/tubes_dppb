import 'package:tubes_dppb/models/user.dart';
import 'package:tubes_dppb/services/api_client.dart';
import 'package:tubes_dppb/utils/api_config.dart';

/// Service CRUD lengkap untuk resource `users` lintas 3 POV
/// (`GET`, `POST`, `PUT`/`PATCH`, `DELETE`).
class UserService {
  UserService({ApiClient? apiClient}) : _apiClient = apiClient ?? ApiClient();

  final ApiClient _apiClient;

  /// Mengambil profil pengguna yang sedang login (`GET /auth/me`).
  Future<User> getMyProfile() async {
    final response = await _apiClient.get(ApiConfig.profile);
    return _parseSingleUser(response);
  }

  /// Mengambil daftar seluruh pengguna (`GET /users`) — POV Admin.
  Future<List<User>> getUsers({
    String? role,
    String? search,
  }) async {
    final response = await _apiClient.get(
      ApiConfig.users,
      queryParameters: {
        if (role != null && role.trim().isNotEmpty)
          'role': role.trim().toLowerCase(),
        if (search != null && search.trim().isNotEmpty)
          'search': search.trim(),
      },
    );

    return _parseUserList(response);
  }

  /// Mengambil detail 1 pengguna (`GET /users/:id`) — POV Admin.
  Future<User> getUserDetail(int id) async {
    final response = await _apiClient.get('${ApiConfig.users}/$id');
    return _parseSingleUser(response);
  }

  /// Menambahkan akun pengguna baru (`POST /users`) — POV Admin.
  Future<User> createUser({
    required String name,
    required String email,
    required String password,
    required String role,
    String? phone,
    String? address,
  }) async {
    final trimmedName = name.trim();
    final trimmedEmail = email.trim();
    if (trimmedName.isEmpty || trimmedEmail.isEmpty) {
      throw const ApiException(message: 'Nama dan email wajib diisi.');
    }

    final response = await _apiClient.post(
      ApiConfig.users,
      body: {
        'name': trimmedName,
        'email': trimmedEmail,
        'password': password,
        'role': role.trim().toLowerCase(),
        if (phone != null && phone.trim().isNotEmpty) 'phone': phone.trim(),
        if (address != null && address.trim().isNotEmpty)
          'address': address.trim(),
      },
    );

    return _parseSingleUser(response);
  }

  /// Memperbarui profil pengguna sendiri (`PUT /users/:id`).
  Future<User> updateMyProfile(
    int userId, {
    required String name,
    String? phone,
    String? address,
  }) async {
    final trimmedName = name.trim();
    if (trimmedName.isEmpty) {
      throw const ApiException(message: 'Nama wajib diisi.');
    }

    final response = await _apiClient.put(
      '${ApiConfig.users}/$userId',
      body: {
        'name': trimmedName,
        'phone': phone?.trim() ?? '',
        'address': address?.trim() ?? '',
      },
    );

    return _parseSingleUser(response);
  }

  /// Mengajukan verifikasi mahasiswa (`PATCH /users/:id`) — POV Buyer/Seller.
  Future<User> requestVerification(
    int userId, {
    String? nim,
  }) async {
    final response = await _apiClient.patch(
      '${ApiConfig.users}/$userId',
      body: {
        'verification_status': 'Pending',
        if (nim != null && nim.trim().isNotEmpty) 'nim': nim.trim(),
      },
    );

    return _parseSingleUser(response);
  }

  /// Memperbarui status verifikasi akun (`PATCH /users/:id`) — POV Admin.
  Future<User> updateVerificationStatus(
    int userId, {
    required String status,
  }) async {
    final response = await _apiClient.patch(
      '${ApiConfig.users}/$userId',
      body: {'verification_status': status.trim()},
    );

    return _parseSingleUser(response);
  }

  /// Memblokir atau mengaktifkan kembali akun pengguna (`PATCH /users/:id`) — POV Admin.
  Future<User> setUserActive(
    int userId, {
    required bool isActive,
  }) async {
    final response = await _apiClient.patch(
      '${ApiConfig.users}/$userId',
      body: {'is_active': isActive},
    );

    return _parseSingleUser(response);
  }

  /// Menghapus akun pengguna (`DELETE /users/:id`) — POV Admin.
  Future<void> deleteUser(int id) async {
    await _apiClient.delete('${ApiConfig.users}/$id');
  }

  List<User> _parseUserList(dynamic response) {
    List<dynamic> rawList = const [];

    if (response is List) {
      rawList = response;
    } else if (response is Map<String, dynamic>) {
      final candidate =
          response['data'] ?? response['users'] ?? response['items'];
      if (candidate is List) {
        rawList = candidate;
      } else if (candidate is Map<String, dynamic> &&
          candidate['data'] is List) {
        rawList = candidate['data'] as List;
      }
    }

    return rawList.whereType<Map<String, dynamic>>().map(User.fromJson).toList();
  }

  User _parseSingleUser(dynamic response) {
    if (response is Map<String, dynamic>) {
      final payload = response['data'] is Map<String, dynamic>
          ? response['data'] as Map<String, dynamic>
          : response['user'] is Map<String, dynamic>
              ? response['user'] as Map<String, dynamic>
              : response;
      return User.fromJson(payload);
    }
    throw const ApiException(
      message: 'Format data pengguna dari server tidak valid.',
    );
  }
}
