class OrderItemModel {
  const OrderItemModel({
    required this.productId,
    required this.name,
    required this.imageUrl,
    required this.price,
    required this.size,
    required this.color,
    required this.quantity,
  });

  final String productId;
  final String name;
  final String imageUrl;
  final double price;
  final String size;
  final String color;
  final int quantity;

  factory OrderItemModel.fromMap(Map<String, dynamic> map) {
    return OrderItemModel(
      productId: (map['productId'] as String?)?.trim() ?? '',
      name: (map['name'] as String?)?.trim() ?? '',
      imageUrl: (map['imageUrl'] as String?)?.trim() ?? '',
      price: _parseDouble(map['price']),
      size: (map['size'] as String?)?.trim() ?? '',
      color: (map['color'] as String?)?.trim() ?? '',
      quantity: _parseInt(map['quantity']),
    );
  }

  Map<String, dynamic> toMap() {
    return <String, dynamic>{
      'productId': productId,
      'name': name,
      'imageUrl': imageUrl,
      'price': price,
      'size': size,
      'color': color,
      'quantity': quantity,
    };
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

class OrderModel {
  const OrderModel({
    required this.id,
    required this.userId,
    required this.items,
    required this.totalAmount,
    required this.deliveryName,
    required this.deliveryAddress,
    required this.deliveryPhone,
    required this.status,
    required this.createdAt,
  });

  final String id;
  final String userId;
  final List<OrderItemModel> items;
  final double totalAmount;
  final String deliveryName;
  final String deliveryAddress;
  final String deliveryPhone;
  final String status;
  final DateTime? createdAt;

  factory OrderModel.fromMap(Map<String, dynamic> data) {

    final List<OrderItemModel> parsedItems =
        (data['items'] as List<dynamic>? ?? const <dynamic>[])
            .whereType<Map<String, dynamic>>()
            .map(OrderItemModel.fromMap)
            .toList();

    return OrderModel(
      id: (data['id'] as String?)?.trim() ?? '',
      userId: (data['userId'] as String?)?.trim() ?? '',
      items: parsedItems,
      totalAmount: OrderItemModel._parseDouble(data['totalAmount']),
      deliveryName: (data['deliveryName'] as String?)?.trim() ?? '',
      deliveryAddress: (data['deliveryAddress'] as String?)?.trim() ?? '',
      deliveryPhone: (data['deliveryPhone'] as String?)?.trim() ?? '',
      status: (data['status'] as String?)?.trim() ?? 'placed',
      createdAt: _parseDateTime(data['createdAt']),
    );
  }

  Map<String, dynamic> toMap() {
    return <String, dynamic>{
      'id': id,
      'userId': userId,
      'items': items.map((OrderItemModel item) => item.toMap()).toList(),
      'totalAmount': totalAmount,
      'deliveryName': deliveryName,
      'deliveryAddress': deliveryAddress,
      'deliveryPhone': deliveryPhone,
      'status': status,
      'createdAt': createdAt?.toIso8601String(),
    };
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
