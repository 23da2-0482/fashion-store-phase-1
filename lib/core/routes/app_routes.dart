class AppRoutes {
  static const String login = '/login';
  static const String register = '/register';
  static const String home = '/home';
  static const String products = '/products';
  static const String cart = '/cart';
  static const String profile = '/profile';
  static const String checkout = '/checkout';
  static const String orders = '/orders';
  static const String orderSuccess = '/order-success';
  static const String devWidgets = '/dev/widgets';
  static const String productDetailTemplate = '/product/:id';

  static String productDetail(String id) => '/product/$id';
}
