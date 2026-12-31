/// Model data galeri foto produk TELOVED sesuai PRD Bab 13.3 & Issue #9.
class ProductImage {
  const ProductImage({
    required this.id,
    required this.productId,
    required this.imageUrl,
    this.isPrimary = false,
    this.sortOrder = 0,
  });

  final int id;
  final int productId;
  final String imageUrl;
  final bool isPrimary;
  final int sortOrder;

  factory ProductImage.fromJson(Map<String, dynamic> json) {
    return ProductImage(
      id: _parseInt(json['id'] ?? json['image_id']),
      productId: _parseInt(json['product_id'] ?? json['id_product']),
      imageUrl: (json['image_url'] ?? json['url'] ?? '').toString().trim(),
      isPrimary: json['is_primary'] == true ||
          json['is_primary'] == 1 ||
          json['is_primary']?.toString().toLowerCase() == 'true',
      sortOrder: _parseInt(json['sort_order'] ?? json['order']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      if (id > 0) 'id': id,
      'product_id': productId,
      'image_url': imageUrl.trim(),
      'is_primary': isPrimary,
      'sort_order': sortOrder,
    };
  }

  ProductImage copyWith({
    int? id,
    int? productId,
    String? imageUrl,
    bool? isPrimary,
    int? sortOrder,
  }) {
    return ProductImage(
      id: id ?? this.id,
      productId: productId ?? this.productId,
      imageUrl: imageUrl ?? this.imageUrl,
      isPrimary: isPrimary ?? this.isPrimary,
      sortOrder: sortOrder ?? this.sortOrder,
    );
  }

  static int _parseInt(dynamic value) {
    if (value is int) return value;
    if (value is num) return value.toInt();
    return int.tryParse(value?.toString() ?? '') ?? 0;
  }
}
