class ProductModel {
  const ProductModel({
    required this.id,
    required this.name,
    required this.description,
    required this.price,
    required this.originalPrice,
    required this.categoryId,
    required this.imageUrls,
    required this.sizes,
    required this.colors,
    required this.stock,
    required this.isFeatured,
    required this.createdAt,
  });

  final String id;
  final String name;
  final String description;
  final double price;
  final double originalPrice;
  final String categoryId;
  final List<String> imageUrls;
  final List<String> sizes;
  final List<String> colors;
  final int stock;
  final bool isFeatured;
  final DateTime? createdAt;

  bool get hasDiscount => originalPrice > price;

  double get discountPercent {
    if (!hasDiscount || originalPrice <= 0) {
      return 0;
    }

    return ((originalPrice - price) / originalPrice) * 100;
  }

  String get primaryImageUrl => imageUrls.isEmpty ? '' : imageUrls.first;

  factory ProductModel.fromMap(Map<String, dynamic> data) {
    return ProductModel(
      id: (data['id'] as String?)?.trim() ?? '',
      name: (data['name'] as String?)?.trim() ?? '',
      description: (data['description'] as String?)?.trim() ?? '',
      price: _parseDouble(data['price']),
      originalPrice: _parseDouble(data['originalPrice']),
      categoryId: (data['categoryId'] as String?)?.trim() ?? '',
      imageUrls: _parseStringList(data['imageUrls']),
      sizes: _parseStringList(data['sizes']),
      colors: _parseStringList(data['colors']),
      stock: _parseInt(data['stock']),
      isFeatured: data['isFeatured'] == true,
      createdAt: _parseDateTime(data['createdAt']),
    );
  }

  Map<String, dynamic> toMap() {
    return <String, dynamic>{
      'id': id,
      'name': name,
      'description': description,
      'price': price,
      'originalPrice': originalPrice,
      'categoryId': categoryId,
      'imageUrls': imageUrls,
      'sizes': sizes,
      'colors': colors,
      'stock': stock,
      'isFeatured': isFeatured,
      'createdAt': createdAt?.toIso8601String(),
    };
  }

  ProductModel copyWith({
    String? id,
    String? name,
    String? description,
    double? price,
    double? originalPrice,
    String? categoryId,
    List<String>? imageUrls,
    List<String>? sizes,
    List<String>? colors,
    int? stock,
    bool? isFeatured,
    DateTime? createdAt,
  }) {
    return ProductModel(
      id: id ?? this.id,
      name: name ?? this.name,
      description: description ?? this.description,
      price: price ?? this.price,
      originalPrice: originalPrice ?? this.originalPrice,
      categoryId: categoryId ?? this.categoryId,
      imageUrls: imageUrls ?? this.imageUrls,
      sizes: sizes ?? this.sizes,
      colors: colors ?? this.colors,
      stock: stock ?? this.stock,
      isFeatured: isFeatured ?? this.isFeatured,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  static List<String> _parseStringList(Object? rawValue) {
    if (rawValue is! List<dynamic>) {
      return const <String>[];
    }

    return rawValue
        .whereType<String>()
        .map((String value) => value.trim())
        .where((String value) => value.isNotEmpty)
        .toList();
  }

  static double _parseDouble(Object? rawValue) {
    if (rawValue is num) {
      return rawValue.toDouble();
    }

    return 0;
  }

  static int _parseInt(Object? rawValue) {
    if (rawValue is int) {
      return rawValue;
    }

    if (rawValue is num) {
      return rawValue.toInt();
    }

    return 0;
  }

  static DateTime? _parseDateTime(Object? rawValue) {
    if (rawValue is DateTime) {
      return rawValue;
    }

    if (rawValue is String) {
      return DateTime.tryParse(rawValue);
    }

    return null;
  }
}
