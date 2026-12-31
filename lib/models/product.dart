/// Model data produk preloved TELOVED sesuai PRD Bab 13 & Issue #7.
class Product {
  const Product({
    required this.id,
    required this.idSeller,
    required this.categoryId,
    required this.name,
    required this.price,
    required this.stock,
    required this.condition,
    required this.availability,
    required this.description,
    required this.moderationStatus,
    this.moderationNote,
    this.imageUrl,
    this.sellerName,
    this.categoryName,
    this.createdAt,
  });

  final int id;
  final int idSeller;
  final int categoryId;
  final String name;
  final double price;
  final int stock;

  /// Kondisi produk sesuai BR-14: `Like New`, `Good`, atau `Fair`.
  final String condition;

  /// Ketersediaan produk sesuai BR-15: `Available` atau `Sold`.
  final String availability;

  final String description;

  /// Status moderasi produk: `Pending`, `Approved`, `Rejected`, atau `Inactive`.
  final String moderationStatus;

  final String? moderationNote;
  final String? imageUrl;
  final String? sellerName;
  final String? categoryName;
  final DateTime? createdAt;

  static const List<String> allowedConditions = ['Like New', 'Good', 'Fair'];
  static const List<String> allowedAvailabilities = ['Available', 'Sold'];
  static const List<String> allowedModerationStatuses = [
    'Pending',
    'Approved',
    'Rejected',
    'Inactive',
  ];

  bool get isAvailable =>
      availability.trim().toLowerCase() == 'available' && stock > 0;

  factory Product.fromJson(Map<String, dynamic> json) {
    final sellerMap = json['seller'] is Map<String, dynamic>
        ? json['seller'] as Map<String, dynamic>
        : null;
    final categoryMap = json['category'] is Map<String, dynamic>
        ? json['category'] as Map<String, dynamic>
        : null;

    String? resolvedImage =
        (json['image_url'] ?? json['primary_image_url'] ?? json['image'])
            ?.toString();
    if ((resolvedImage == null || resolvedImage.trim().isEmpty) &&
        json['images'] is List &&
        (json['images'] as List).isNotEmpty) {
      final first = (json['images'] as List).first;
      if (first is Map<String, dynamic>) {
        resolvedImage = (first['image_url'] ?? first['url'])?.toString();
      } else if (first is String) {
        resolvedImage = first;
      }
    }

    return Product(
      id: _parseInt(json['id'] ?? json['product_id']),
      idSeller: _parseInt(
        json['id_seller'] ?? json['seller_id'] ?? sellerMap?['id'],
      ),
      categoryId: _parseInt(
        json['category_id'] ?? json['id_category'] ?? categoryMap?['id'],
      ),
      name: (json['name'] ?? json['title'] ?? '').toString(),
      price: _parseDouble(json['price']),
      stock: _parseInt(json['stock']),
      condition: _normalizeCondition((json['condition'] ?? 'Good').toString()),
      availability:
          _normalizeAvailability((json['availability'] ?? 'Available').toString()),
      description: (json['description'] ?? '').toString(),
      moderationStatus: _normalizeModerationStatus(
        (json['moderation_status'] ?? 'Pending').toString(),
      ),
      moderationNote: json['moderation_note']?.toString(),
      imageUrl: resolvedImage?.trim().isNotEmpty == true
          ? resolvedImage!.trim()
          : null,
      sellerName:
          (json['seller_name'] ?? sellerMap?['name'])?.toString().trim(),
      categoryName:
          (json['category_name'] ?? categoryMap?['name'])?.toString().trim(),
      createdAt: json['created_at'] != null
          ? DateTime.tryParse(json['created_at'].toString())
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      if (id > 0) 'id': id,
      if (idSeller > 0) 'id_seller': idSeller,
      'category_id': categoryId,
      'name': name.trim(),
      'price': price,
      'stock': stock,
      'condition': condition,
      'availability': availability,
      'description': description.trim(),
      'moderation_status': moderationStatus,
      if (moderationNote != null && moderationNote!.trim().isNotEmpty)
        'moderation_note': moderationNote!.trim(),
      if (imageUrl != null && imageUrl!.trim().isNotEmpty)
        'image_url': imageUrl!.trim(),
    };
  }

  Product copyWith({
    int? id,
    int? idSeller,
    int? categoryId,
    String? name,
    double? price,
    int? stock,
    String? condition,
    String? availability,
    String? description,
    String? moderationStatus,
    String? moderationNote,
    String? imageUrl,
    String? sellerName,
    String? categoryName,
    DateTime? createdAt,
  }) {
    return Product(
      id: id ?? this.id,
      idSeller: idSeller ?? this.idSeller,
      categoryId: categoryId ?? this.categoryId,
      name: name ?? this.name,
      price: price ?? this.price,
      stock: stock ?? this.stock,
      condition: condition ?? this.condition,
      availability: availability ?? this.availability,
      description: description ?? this.description,
      moderationStatus: moderationStatus ?? this.moderationStatus,
      moderationNote: moderationNote ?? this.moderationNote,
      imageUrl: imageUrl ?? this.imageUrl,
      sellerName: sellerName ?? this.sellerName,
      categoryName: categoryName ?? this.categoryName,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  static int _parseInt(dynamic value) {
    if (value is int) return value;
    if (value is num) return value.toInt();
    return int.tryParse(value?.toString() ?? '') ?? 0;
  }

  static double _parseDouble(dynamic value) {
    if (value is double) return value;
    if (value is num) return value.toDouble();
    return double.tryParse(value?.toString() ?? '') ?? 0;
  }

  static String _normalizeCondition(String raw) {
    switch (raw.trim().toLowerCase()) {
      case 'like new':
      case 'like_new':
        return 'Like New';
      case 'fair':
        return 'Fair';
      case 'good':
      default:
        return 'Good';
    }
  }

  static String _normalizeAvailability(String raw) {
    switch (raw.trim().toLowerCase()) {
      case 'sold':
        return 'Sold';
      case 'available':
      default:
        return 'Available';
    }
  }

  static String _normalizeModerationStatus(String raw) {
    switch (raw.trim().toLowerCase()) {
      case 'approved':
        return 'Approved';
      case 'rejected':
        return 'Rejected';
      case 'inactive':
        return 'Inactive';
      case 'pending':
      default:
        return 'Pending';
    }
  }
}
