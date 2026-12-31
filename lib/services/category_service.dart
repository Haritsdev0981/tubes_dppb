import 'package:tubes_dppb/models/category.dart';
import 'package:tubes_dppb/services/api_client.dart';
import 'package:tubes_dppb/utils/api_config.dart';

/// Service CRUD lengkap untuk resource `categories` (`GET`, `POST`, `PUT`, `DELETE`).
class CategoryService {
  CategoryService({ApiClient? apiClient})
      : _apiClient = apiClient ?? ApiClient();

  final ApiClient _apiClient;

  /// Mengambil seluruh daftar kategori (`GET /categories`).
  Future<List<Category>> getCategories() async {
    final response = await _apiClient.get(ApiConfig.categories);
    return _parseCategoryList(response);
  }

  /// Mengambil detail 1 kategori (`GET /categories/:id`).
  Future<Category> getCategoryDetail(int id) async {
    final response = await _apiClient.get('${ApiConfig.categories}/$id');
    return _parseSingleCategory(response);
  }

  /// Menambahkan kategori baru (`POST /categories`) — POV Admin.
  ///
  /// Validasi nama wajib diisi; keunikan nama (BR-11) juga divalidasi oleh server.
  Future<Category> createCategory({
    required String name,
    String? description,
  }) async {
    final trimmedName = name.trim();
    if (trimmedName.isEmpty) {
      throw const ApiException(message: 'Nama kategori wajib diisi.');
    }

    final response = await _apiClient.post(
      ApiConfig.categories,
      body: {
        'name': trimmedName,
        if (description != null && description.trim().isNotEmpty)
          'description': description.trim(),
      },
    );

    return _parseSingleCategory(response);
  }

  /// Memperbarui nama/deskripsi kategori (`PUT /categories/:id`) — POV Admin.
  Future<Category> updateCategory(
    int id, {
    required String name,
    String? description,
  }) async {
    final trimmedName = name.trim();
    if (trimmedName.isEmpty) {
      throw const ApiException(message: 'Nama kategori wajib diisi.');
    }

    final response = await _apiClient.put(
      '${ApiConfig.categories}/$id',
      body: {
        'name': trimmedName,
        'description': description?.trim() ?? '',
      },
    );

    return _parseSingleCategory(response);
  }

  /// Menghapus kategori (`DELETE /categories/:id`) — POV Admin.
  ///
  /// Sesuai BR-19, kategori yang masih memiliki relasi produk tidak boleh dihapus;
  /// pesan error dari API akan dilempar melalui [ApiException].
  Future<void> deleteCategory(int id) async {
    await _apiClient.delete('${ApiConfig.categories}/$id');
  }

  List<Category> _parseCategoryList(dynamic response) {
    List<dynamic> rawList = const [];

    if (response is List) {
      rawList = response;
    } else if (response is Map<String, dynamic>) {
      final candidate =
          response['data'] ?? response['categories'] ?? response['items'];
      if (candidate is List) {
        rawList = candidate;
      } else if (candidate is Map<String, dynamic> &&
          candidate['data'] is List) {
        rawList = candidate['data'] as List;
      }
    }

    return rawList
        .whereType<Map<String, dynamic>>()
        .map(Category.fromJson)
        .toList();
  }

  Category _parseSingleCategory(dynamic response) {
    if (response is Map<String, dynamic>) {
      final payload = response['data'] is Map<String, dynamic>
          ? response['data'] as Map<String, dynamic>
          : response['category'] is Map<String, dynamic>
              ? response['category'] as Map<String, dynamic>
              : response;
      return Category.fromJson(payload);
    }
    throw const ApiException(
      message: 'Format data kategori dari server tidak valid.',
    );
  }
}
