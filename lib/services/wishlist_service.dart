import 'package:tubes_dppb/models/wishlist.dart';
import 'package:tubes_dppb/services/api_client.dart';
import 'package:tubes_dppb/utils/api_config.dart';

/// Service CRUD lengkap untuk resource `wishlists` POV Buyer
/// (`GET`, `POST`, `PATCH`, `DELETE`) sesuai PRD FR-13 s/d FR-15 & BR-21 s/d BR-23.
class WishlistService {
  WishlistService({ApiClient? apiClient})
      : _apiClient = apiClient ?? ApiClient();

  final ApiClient _apiClient;

  /// Mengambil daftar seluruh wishlist milik Buyer yang sedang login (`GET /wishlists`).
  Future<List<Wishlist>> getWishlists() async {
    final response = await _apiClient.get(ApiConfig.wishlists);
    return _parseWishlistList(response);
  }

  /// Mengambil detail 1 item wishlist (`GET /wishlists/:id`).
  Future<Wishlist> getWishlistDetail(int id) async {
    final response = await _apiClient.get('${ApiConfig.wishlists}/$id');
    return _parseSingleWishlist(response);
  }

  /// Menambahkan produk ke wishlist (`POST /wishlists`).
  ///
  /// Sesuai BR-23, mencegah duplikasi pasangan user-produk.
  Future<Wishlist> addToWishlist({
    required int productId,
    String? note,
  }) async {
    if (productId <= 0) {
      throw const ApiException(message: 'ID produk tidak valid.');
    }

    final response = await _apiClient.post(
      ApiConfig.wishlists,
      body: {
        'product_id': productId,
        if (note != null && note.trim().isNotEmpty) 'note': note.trim(),
      },
    );

    return _parseSingleWishlist(response);
  }

  /// Memperbarui catatan/prioritas item wishlist (`PATCH /wishlists/:id`).
  Future<Wishlist> updateWishlistNote(
    int id, {
    String? note,
  }) async {
    final response = await _apiClient.patch(
      '${ApiConfig.wishlists}/$id',
      body: {'note': note?.trim() ?? ''},
    );

    return _parseSingleWishlist(response);
  }

  /// Menghapus produk dari wishlist (`DELETE /wishlists/:id`).
  Future<void> removeFromWishlist(int id) async {
    await _apiClient.delete('${ApiConfig.wishlists}/$id');
  }

  List<Wishlist> _parseWishlistList(dynamic response) {
    List<dynamic> rawList = const [];

    if (response is List) {
      rawList = response;
    } else if (response is Map<String, dynamic>) {
      final candidate =
          response['data'] ?? response['wishlists'] ?? response['items'];
      if (candidate is List) {
        rawList = candidate;
      } else if (candidate is Map<String, dynamic> &&
          candidate['data'] is List) {
        rawList = candidate['data'] as List;
      }
    }

    return rawList
        .whereType<Map<String, dynamic>>()
        .map(Wishlist.fromJson)
        .toList();
  }

  Wishlist _parseSingleWishlist(dynamic response) {
    if (response is Map<String, dynamic>) {
      final payload = response['data'] is Map<String, dynamic>
          ? response['data'] as Map<String, dynamic>
          : response['wishlist'] is Map<String, dynamic>
              ? response['wishlist'] as Map<String, dynamic>
              : response;
      return Wishlist.fromJson(payload);
    }
    throw const ApiException(
      message: 'Format data wishlist dari server tidak valid.',
    );
  }
}
