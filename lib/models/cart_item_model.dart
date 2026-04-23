class CartItemModel {
  const CartItemModel({
    required this.id,
    required this.productId,
    required this.name,
    required this.imageUrl,
    required this.price,
    required this.size,
    required this.color,
    required this.quantity,
  });

  final String id;
  final String productId;
  final String name;
  final String imageUrl;
  final double price;
  final String size;
  final String color;
  final int quantity;

  factory CartItemModel.fromMap(Map<String, dynamic> data) {
    return CartItemModel(
      id: (data['id'] as String?)?.trim() ?? '',
      productId: (data['productId'] as String?)?.trim() ?? '',
      name: (data['name'] as String?)?.trim() ?? '',
      imageUrl: (data['imageUrl'] as String?)?.trim() ?? '',
      price: _parseDouble(data['price']),
      size: (data['size'] as String?)?.trim() ?? '',
      color: (data['color'] as String?)?.trim() ?? '',
      quantity: _parseInt(data['quantity']),
    );
  }

  Map<String, dynamic> toMap() {
    return <String, dynamic>{
      'id': id,
      'productId': productId,
      'name': name,
      'imageUrl': imageUrl,
      'price': price,
      'size': size,
      'color': color,
      'quantity': quantity,
    };
  }

  CartItemModel copyWith({
    String? id,
    String? productId,
    String? name,
    String? imageUrl,
    double? price,
    String? size,
    String? color,
    int? quantity,
  }) {
    return CartItemModel(
      id: id ?? this.id,
      productId: productId ?? this.productId,
      name: name ?? this.name,
      imageUrl: imageUrl ?? this.imageUrl,
      price: price ?? this.price,
      size: size ?? this.size,
      color: color ?? this.color,
      quantity: quantity ?? this.quantity,
    );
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

    return 1;
  }
}
