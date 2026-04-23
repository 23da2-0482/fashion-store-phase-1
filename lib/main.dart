import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import 'core/routes/app_router.dart';
import 'core/theme/app_theme.dart';
import 'providers/auth_provider.dart';
import 'providers/cart_provider.dart';
import 'providers/product_provider.dart';
import 'services/auth_service.dart';
import 'services/cart_service.dart';
import 'services/order_service.dart';
import 'services/product_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const FashionStoreApp());
}

class FashionStoreApp extends StatefulWidget {
  const FashionStoreApp({super.key});

  @override
  State<FashionStoreApp> createState() => _FashionStoreAppState();
}

class _FashionStoreAppState extends State<FashionStoreApp> {
  late final AuthProvider _authProvider;
  late final ProductProvider _productProvider;
  late final CartProvider _cartProvider;
  late final ProductService _productService;
  late final CartService _cartService;
  late final OrderService _orderService;
  late final GoRouter _router;

  @override
  void initState() {
    super.initState();
    _authProvider = AuthProvider(authService: AuthService());
    _productService = ProductService();
    _cartService = CartService();
    _orderService = OrderService();
    _productProvider = ProductProvider(productService: _productService);
    _cartProvider = CartProvider(
      cartService: _cartService,
      authProvider: _authProvider,
    );
    _router = AppRouter.createRouter(_authProvider);
  }

  @override
  void dispose() {
    _router.dispose();
    _cartProvider.dispose();
    _productProvider.dispose();
    _authProvider.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        Provider<ProductService>.value(value: _productService),
        Provider<CartService>.value(value: _cartService),
        Provider<OrderService>.value(value: _orderService),
        ChangeNotifierProvider<AuthProvider>.value(value: _authProvider),
        ChangeNotifierProvider<ProductProvider>.value(value: _productProvider),
        ChangeNotifierProvider<CartProvider>.value(value: _cartProvider),
      ],
      child: MaterialApp.router(
        debugShowCheckedModeBanner: false,
        title: 'Fashion Store',
        theme: AppTheme.lightTheme,
        routerConfig: _router,
      ),
    );
  }
}
