import 'dart:async';

import 'package:flutter/foundation.dart';

import '../models/cart_item_model.dart';
import '../services/cart_service.dart';
import 'auth_provider.dart';

/// Maintains real-time cart state and derived totals for the active user.
class CartProvider extends ChangeNotifier {
  CartProvider({
    required CartService cartService,
    required AuthProvider authProvider,
  }) : _cartService = cartService,
       _authProvider = authProvider {
    _authProvider.addListener(_handleAuthChanged);
    _bindCartStreamForCurrentUser();
  }

  final CartService _cartService;
  final AuthProvider _authProvider;

  StreamSubscription<List<CartItemModel>>? _cartSubscription;
  String? _activeUserId;

  List<CartItemModel> _items = const <CartItemModel>[];
  bool _isLoading = false;
  String? _errorMessage;

  List<CartItemModel> get items => _items;

  bool get isLoading => _isLoading;

  String? get errorMessage => _errorMessage;

  int get totalItemsCount {
    return _items.fold<int>(
      0,
      (int total, CartItemModel item) => total + item.quantity,
    );
  }

  double get subtotal {
    return _items.fold<double>(
      0,
      (double total, CartItemModel item) =>
          total + (item.price * item.quantity),
    );
  }

  double get shippingFee {
    if (_items.isEmpty) {
      return 0;
    }

    return 4.99;
  }

  double get totalAmount => subtotal + shippingFee;

  Future<void> retry() async {
    _bindCartStreamForCurrentUser();
  }

  Future<void> removeItem(String cartItemId) async {
    final String? userId = _authProvider.currentUser?.uid;
    if (userId == null || userId.isEmpty) {
      return;
    }

    await _cartService.removeItem(uid: userId, cartItemId: cartItemId);
  }

  Future<void> incrementQuantity(CartItemModel item) async {
    final String? userId = _authProvider.currentUser?.uid;
    if (userId == null || userId.isEmpty) {
      return;
    }

    await _cartService.updateQuantity(
      uid: userId,
      cartItemId: item.id,
      quantity: item.quantity + 1,
    );
  }

  Future<void> decrementQuantity(CartItemModel item) async {
    final String? userId = _authProvider.currentUser?.uid;
    if (userId == null || userId.isEmpty) {
      return;
    }

    await _cartService.updateQuantity(
      uid: userId,
      cartItemId: item.id,
      quantity: item.quantity - 1,
    );
  }

  Future<void> clearCart() async {
    final String? userId = _authProvider.currentUser?.uid;
    if (userId == null || userId.isEmpty) {
      return;
    }

    await _cartService.clearCart(userId);
  }

  void _handleAuthChanged() {
    final String? nextUserId = _authProvider.currentUser?.uid;
    if (_activeUserId == nextUserId) {
      return;
    }

    _bindCartStreamForCurrentUser();
  }

  void _bindCartStreamForCurrentUser() {
    _cartSubscription?.cancel();

    final String? userId = _authProvider.currentUser?.uid;
    _activeUserId = userId;

    if (userId == null || userId.isEmpty) {
      _items = const <CartItemModel>[];
      _isLoading = false;
      _errorMessage = null;
      notifyListeners();
      return;
    }

    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    _cartSubscription = _cartService
        .getCartItems(userId)
        .listen(
          (List<CartItemModel> items) {
            _items = items;
            _isLoading = false;
            _errorMessage = null;
            notifyListeners();
          },
          onError: (Object error) {
            _items = const <CartItemModel>[];
            _isLoading = false;
            _errorMessage = error.toString();
            notifyListeners();
          },
        );
  }

  @override
  void dispose() {
    _authProvider.removeListener(_handleAuthChanged);
    _cartSubscription?.cancel();
    super.dispose();
  }
}
