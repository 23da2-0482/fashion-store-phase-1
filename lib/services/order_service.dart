import 'dart:async';

import '../models/order_model.dart';

class OrderService {
  final Map<String, List<OrderModel>> _ordersByUser = <String, List<OrderModel>>{};
  final Map<String, StreamController<List<OrderModel>>> _controllersByUser =
      <String, StreamController<List<OrderModel>>>{};

  Future<String> placeOrder(OrderModel order) async {
    final String normalizedUid = order.userId.trim();
    if (normalizedUid.isEmpty) {
      throw ArgumentError('User id is required to place an order.');
    }

    final String orderId = 'ord_${DateTime.now().microsecondsSinceEpoch}';
    final OrderModel storedOrder = OrderModel(
      id: orderId,
      userId: normalizedUid,
      items: order.items,
      totalAmount: order.totalAmount,
      deliveryName: order.deliveryName,
      deliveryAddress: order.deliveryAddress,
      deliveryPhone: order.deliveryPhone,
      status: order.status,
      createdAt: DateTime.now(),
    );

    final List<OrderModel> userOrders = _ordersByUser.putIfAbsent(
      normalizedUid,
      () => <OrderModel>[],
    );
    userOrders.add(storedOrder);
    _emit(normalizedUid);

    return orderId;
  }

  Stream<List<OrderModel>> getOrderHistory(String uid) {
    final String normalizedUid = uid.trim();
    if (normalizedUid.isEmpty) {
      return const Stream<List<OrderModel>>.empty();
    }

    final StreamController<List<OrderModel>> controller = _controllersByUser.putIfAbsent(
      normalizedUid,
      () => StreamController<List<OrderModel>>.broadcast(),
    );

    _emit(normalizedUid);
    return controller.stream;
  }

  void _emit(String uid) {
    final StreamController<List<OrderModel>>? controller = _controllersByUser[uid];
    if (controller == null || controller.isClosed) {
      return;
    }

    final List<OrderModel> orders = List<OrderModel>.from(
      _ordersByUser[uid] ?? const <OrderModel>[],
    );
    orders.sort((OrderModel a, OrderModel b) {
      final DateTime aDate = a.createdAt ?? DateTime.fromMillisecondsSinceEpoch(0);
      final DateTime bDate = b.createdAt ?? DateTime.fromMillisecondsSinceEpoch(0);
      return bDate.compareTo(aDate);
    });
    controller.add(orders);
  }
}
