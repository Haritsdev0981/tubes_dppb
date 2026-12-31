/// Model data kategori produk TELOVED sesuai PRD Bab 13 & Issue #8.
class Category {
  const Category({
    required this.id,
    required this.name,
    this.description,
    this.productsCount,
    this.createdAt,
  });

  final int id;
  final String name;
  final String? description;
  final int? productsCount;
  final DateTime? createdAt;

  factory Category.fromJson(Map<String, dynamic> json) {
    final rawId = json['id'] ?? json['category_id'] ?? 0;
    final parsedId = rawId is int ? rawId : int.tryParse(rawId.toString()) ?? 0;

    final rawCount = json['products_count'];
    final parsedCount = rawCount is int
        ? rawCount
        : int.tryParse(rawCount?.toString() ?? '');

    return Category(
      id: parsedId,
      name: (json['name'] ?? '').toString().trim(),
      description: json['description']?.toString().trim(),
      productsCount: parsedCount,
      createdAt: json['created_at'] != null
          ? DateTime.tryParse(json['created_at'].toString())
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      if (id > 0) 'id': id,
      'name': name.trim(),
      if (description != null && description!.trim().isNotEmpty)
        'description': description!.trim(),
    };
  }

  Category copyWith({
    int? id,
    String? name,
    String? description,
    int? productsCount,
    DateTime? createdAt,
  }) {
    return Category(
      id: id ?? this.id,
      name: name ?? this.name,
      description: description ?? this.description,
      productsCount: productsCount ?? this.productsCount,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
