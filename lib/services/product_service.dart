import 'package:tubes_dppb/models/product.dart';
import 'package:tubes_dppb/services/api_client.dart';
import 'package:tubes_dppb/utils/api_config.dart';

/// Service CRUD lengkap untuk resource `products` lintas 3 POV
/// (Buyer Katalog, Seller Kelola Produk, Admin Moderasi).
class ProductService {
  ProductService({ApiClient? apiClient})
      : _apiClient = apiClient ?? ApiClient();

  final ApiClient _apiClient;

  /// Mengambil daftar produk katalog publik/disetujui (POV Buyer).
  ///
  /// Default `limit: 20` untuk memenuhi ketentuan minimal 20 item dari API.
  Future<List<Product>> getCatalogProducts({
    String? search,
    int? categoryId,
    String? condition,
    double? minPrice,
    double? maxPrice,
    String? sort,
    int limit = 20,
  }) async {
    final response = await _apiClient.get(
      ApiConfig.products,
      queryParameters: {
        'moderation_status': 'Approved',
        'limit': limit,
        if (search != null && search.trim().isNotEmpty) 'search': search.trim(),
        if (categoryId != null && categoryId > 0) 'category_id': categoryId,
        if (condition != null && condition.trim().isNotEmpty)
          'condition': condition.trim(),
        if (minPrice != null && minPrice >= 0) 'min_price': minPrice,
        if (maxPrice != null && maxPrice > 0) 'max_price': maxPrice,
        if (sort != null && sort.trim().isNotEmpty) 'sort': sort.trim(),
      },
    );

    return _parseProductList(response);
  }

  /// Mengambil daftar produk milik Seller yang sedang login (POV Seller).
  Future<List<Product>> getSellerProducts({int? sellerId}) async {
    final response = await _apiClient.get(
      ApiConfig.products,
      queryParameters: {
        if (sellerId != null && sellerId > 0)
          'id_seller': sellerId
        else
          'mine': 'true',
      },
    );

    return _parseProductList(response);
  }

  /// Mengambil antrean moderasi produk (POV Admin).
  Future<List<Product>> getModerationQueue({String? status}) async {
    final response = await _apiClient.get(
      ApiConfig.products,
      queryParameters: {
        if (status != null && status.trim().isNotEmpty)
          'moderation_status': status.trim(),
      },
    );

    return _parseProductList(response);
  }

  /// Mengambil detail 1 produk berdasarkan [id] (`GET /products/:id`).
  Future<Product> getProductDetail(int id) async {
    final response = await _apiClient.get('${ApiConfig.products}/$id');
    return _parseSingleProduct(response);
  }

  /// Menambahkan produk baru (`POST /products`) — POV Seller.
  Future<Product> createProduct(Product product) async {
    if (product.price <= 0) {
      throw const ApiException(message: 'Harga produk harus lebih dari 0.');
    }
    if (product.stock < 0) {
      throw const ApiException(message: 'Stok produk tidak boleh negatif.');
    }

    final response = await _apiClient.post(
      ApiConfig.products,
      body: product.toJson(),
    );
    return _parseSingleProduct(response);
  }

  /// Memperbarui data produk (`PUT /products/:id`) — POV Seller.
  Future<Product> updateProduct(int id, Product product) async {
    if (product.price <= 0) {
      throw const ApiException(message: 'Harga produk harus lebih dari 0.');
    }
    if (product.stock < 0) {
      throw const ApiException(message: 'Stok produk tidak boleh negatif.');
    }

    final response = await _apiClient.put(
      '${ApiConfig.products}/$id',
      body: product.toJson(),
    );
    return _parseSingleProduct(response);
  }

  /// Memperbarui status moderasi produk (`PATCH /products/:id`) — POV Admin.
  ///
  /// Sesuai BR-48, penolakan (`Rejected`) wajib disertai alasan (`moderationNote`).
  Future<Product> moderateProduct(
    int id, {
    required String status,
    String? moderationNote,
  }) async {
    final normalizedStatus = status.trim();
    final trimmedNote = moderationNote?.trim() ?? '';

    if (normalizedStatus.toLowerCase() == 'rejected' && trimmedNote.isEmpty) {
      throw const ApiException(
        message: 'Alasan penolakan wajib diisi saat menolak produk.',
      );
    }

    final response = await _apiClient.patch(
      '${ApiConfig.products}/$id',
      body: {
        'moderation_status': normalizedStatus,
        if (trimmedNote.isNotEmpty) 'moderation_note': trimmedNote,
      },
    );
    return _parseSingleProduct(response);
  }

  /// Menghapus / menonaktifkan produk (`DELETE /products/:id`) — POV Seller/Admin.
  Future<void> deleteProduct(int id) async {
    await _apiClient.delete('${ApiConfig.products}/$id');
  }

  List<Product> _parseProductList(dynamic response) {
    List<dynamic> rawList = const [];

    if (response is List) {
      rawList = response;
    } else if (response is Map<String, dynamic>) {
      final candidate =
          response['data'] ?? response['products'] ?? response['items'];
      if (candidate is List) {
        rawList = candidate;
      } else if (candidate is Map<String, dynamic> &&
          candidate['data'] is List) {
        rawList = candidate['data'] as List;
      }
    }

    return rawList
        .whereType<Map<String, dynamic>>()
        .map(Product.fromJson)
        .toList();
  }

  Product _parseSingleProduct(dynamic response) {
    if (response is Map<String, dynamic>) {
      final payload = response['data'] is Map<String, dynamic>
          ? response['data'] as Map<String, dynamic>
          : response['product'] is Map<String, dynamic>
              ? response['product'] as Map<String, dynamic>
              : response;
      return Product.fromJson(payload);
    }
    throw const ApiException(message: 'Format data produk dari server tidak valid.');
  }
}
