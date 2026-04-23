import 'dart:async';

import '../models/cart_item_model.dart';

class CartService {
  final Map<String, List<CartItemModel>> _itemsByUser =
      <String, List<CartItemModel>>{};
  final Map<String, StreamController<List<CartItemModel>>> _controllersByUser =
      <String, StreamController<List<CartItemModel>>>{};

  Future<void> addItem({required String uid, required CartItemModel item}) async {
    final String normalizedUid = uid.trim();
    if (normalizedUid.isEmpty) {
      throw ArgumentError('User id is required to add cart items.');
    }

    final List<CartItemModel> items = _itemsByUser.putIfAbsent(
      normalizedUid,
      () => <CartItemModel>[],
    );

    int existingIndex = -1;
    for (int i = 0; i < items.length; i++) {
      final CartItemModel existing = items[i];
      if (existing.productId == item.productId &&
          existing.size == item.size &&
          existing.color == item.color) {
        existingIndex = i;
        break;
      }
    }

    if (existingIndex >= 0) {
      final CartItemModel existing = items[existingIndex];
      items[existingIndex] = existing.copyWith(quantity: existing.quantity + item.quantity);
    } else {
      items.add(
        item.copyWith(
          id: 'cart_${DateTime.now().microsecondsSinceEpoch}',
        ),
      );
    }

    _emit(normalizedUid);
  }

  Future<void> removeItem({required String uid, required String cartItemId}) async {
    final String normalizedUid = uid.trim();
    final String normalizedItemId = cartItemId.trim();
    final List<CartItemModel> items = _itemsByUser[normalizedUid] ?? <CartItemModel>[];

    items.removeWhere((CartItemModel item) => item.id == normalizedItemId);
    _itemsByUser[normalizedUid] = items;
    _emit(normalizedUid);
  }

  Future<void> updateQuantity({
    required String uid,
    required String cartItemId,
    required int quantity,
  }) async {
    if (quantity <= 0) {
      await removeItem(uid: uid, cartItemId: cartItemId);
      return;
    }

    final String normalizedUid = uid.trim();
    final String normalizedItemId = cartItemId.trim();
    final List<CartItemModel> items = _itemsByUser[normalizedUid] ?? <CartItemModel>[];

    for (int i = 0; i < items.length; i++) {
      if (items[i].id == normalizedItemId) {
        items[i] = items[i].copyWith(quantity: quantity);
        break;
      }
    }

    _itemsByUser[normalizedUid] = items;
    _emit(normalizedUid);
  }

  Stream<List<CartItemModel>> getCartItems(String uid) {
    final String normalizedUid = uid.trim();
    final StreamController<List<CartItemModel>> controller = _controllersByUser.putIfAbsent(
      normalizedUid,
      () => StreamController<List<CartItemModel>>.broadcast(),
    );

    _emit(normalizedUid);
    return controller.stream;
  }

  Future<void> clearCart(String uid) async {
    final String normalizedUid = uid.trim();
    _itemsByUser[normalizedUid] = <CartItemModel>[];
    _emit(normalizedUid);
  }

  void _emit(String uid) {
    final StreamController<List<CartItemModel>>? controller = _controllersByUser[uid];
    if (controller == null || controller.isClosed) {
      return;
    }

    final List<CartItemModel> snapshot = List<CartItemModel>.from(
      _itemsByUser[uid] ?? const <CartItemModel>[],
    );
    controller.add(snapshot);
  }
}
