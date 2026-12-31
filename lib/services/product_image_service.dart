import 'package:tubes_dppb/models/product_image.dart';
import 'package:tubes_dppb/services/api_client.dart';
import 'package:tubes_dppb/utils/api_config.dart';

/// Service CRUD lengkap untuk resource `product_images`
/// (`GET`, `POST`, `PATCH`, `DELETE`).
class ProductImageService {
  ProductImageService({ApiClient? apiClient})
      : _apiClient = apiClient ?? ApiClient();

  final ApiClient _apiClient;

  /// Mengambil daftar foto untuk 1 produk berdasarkan [productId]
  /// (`GET /product-images?product_id=:productId`).
  Future<List<ProductImage>> getProductImages(int productId) async {
    final response = await _apiClient.get(
      ApiConfig.productImages,
      queryParameters: {'product_id': productId},
    );

    final images = _parseImageList(response);
    images.sort((a, b) {
      if (a.isPrimary != b.isPrimary) {
        return a.isPrimary ? -1 : 1;
      }
      return a.sortOrder.compareTo(b.sortOrder);
    });
    return images;
  }

  /// Menambahkan foto baru untuk produk (`POST /product-images`) — POV Seller.
  Future<ProductImage> createProductImage({
    required int productId,
    required String imageUrl,
    bool isPrimary = false,
    int sortOrder = 0,
  }) async {
    final trimmedUrl = imageUrl.trim();
    if (trimmedUrl.isEmpty) {
      throw const ApiException(message: 'URL foto produk wajib diisi.');
    }

    final response = await _apiClient.post(
      ApiConfig.productImages,
      body: {
        'product_id': productId,
        'image_url': trimmedUrl,
        'is_primary': isPrimary,
        'sort_order': sortOrder,
      },
    );

    return _parseSingleImage(response);
  }

  /// Memperbarui foto produk (`PATCH /product-images/:id`) — POV Seller
  /// (ubah URL, `sort_order`, atau jadikan foto utama `is_primary`).
  Future<ProductImage> updateProductImage(
    int id, {
    String? imageUrl,
    bool? isPrimary,
    int? sortOrder,
  }) async {
    final body = <String, dynamic>{
      if (imageUrl != null && imageUrl.trim().isNotEmpty)
        'image_url': imageUrl.trim(),
      'is_primary': ?isPrimary,
      'sort_order': ?sortOrder,
    };

    final response = await _apiClient.patch(
      '${ApiConfig.productImages}/$id',
      body: body,
    );

    return _parseSingleImage(response);
  }

  /// Menghapus foto produk (`DELETE /product-images/:id`) — POV Seller.
  Future<void> deleteProductImage(int id) async {
    await _apiClient.delete('${ApiConfig.productImages}/$id');
  }

  List<ProductImage> _parseImageList(dynamic response) {
    List<dynamic> rawList = const [];

    if (response is List) {
      rawList = response;
    } else if (response is Map<String, dynamic>) {
      final candidate =
          response['data'] ?? response['images'] ?? response['product_images'];
      if (candidate is List) {
        rawList = candidate;
      } else if (candidate is Map<String, dynamic> &&
          candidate['data'] is List) {
        rawList = candidate['data'] as List;
      }
    }

    return rawList
        .whereType<Map<String, dynamic>>()
        .map(ProductImage.fromJson)
        .toList();
  }

  ProductImage _parseSingleImage(dynamic response) {
    if (response is Map<String, dynamic>) {
      final payload = response['data'] is Map<String, dynamic>
          ? response['data'] as Map<String, dynamic>
          : response['image'] is Map<String, dynamic>
              ? response['image'] as Map<String, dynamic>
              : response;
      return ProductImage.fromJson(payload);
    }
    throw const ApiException(
      message: 'Format data foto produk dari server tidak valid.',
    );
  }
}
