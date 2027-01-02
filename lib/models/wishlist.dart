import 'package:tubes_dppb/models/product.dart';

/// Model data item Wishlist Buyer TELOVED sesuai PRD Bab 13 & Issue #11.
class Wishlist {
  const Wishlist({
    required this.id,
    required this.userId,
    required this.productId,
    this.note,
    this.product,
    this.createdAt,
  });

  final int id;
  final int userId;
  final int productId;
  final String? note;
  final Product? product;
  final DateTime? createdAt;

  factory Wishlist.fromJson(Map<String, dynamic> json) {
    final productMap = json['product'] is Map<String, dynamic>
        ? json['product'] as Map<String, dynamic>
        : null;

    return Wishlist(
      id: _parseInt(json['id'] ?? json['wishlist_id']),
      userId: _parseInt(json['user_id'] ?? json['id_user']),
      productId: _parseInt(
        json['product_id'] ?? json['id_product'] ?? productMap?['id'],
      ),
      note: json['note']?.toString().trim(),
      product: productMap != null ? Product.fromJson(productMap) : null,
      createdAt: json['created_at'] != null
          ? DateTime.tryParse(json['created_at'].toString())
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      if (id > 0) 'id': id,
      if (userId > 0) 'user_id': userId,
      'product_id': productId,
      if (note != null && note!.trim().isNotEmpty) 'note': note!.trim(),
    };
  }

  Wishlist copyWith({
    int? id,
    int? userId,
    int? productId,
    String? note,
    Product? product,
    DateTime? createdAt,
  }) {
    return Wishlist(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      productId: productId ?? this.productId,
      note: note ?? this.note,
      product: product ?? this.product,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  static int _parseInt(dynamic value) {
    if (value is int) return value;
    if (value is num) return value.toInt();
    return int.tryParse(value?.toString() ?? '') ?? 0;
  }
}
