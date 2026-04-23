import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../screens/auth/login_screen.dart';
import '../../screens/auth/register_screen.dart';
import '../../screens/cart/cart_screen.dart';
import '../../screens/checkout/checkout_screen.dart';
import '../../screens/checkout/order_success_screen.dart';
import '../../screens/dev/widget_showcase_screen.dart';
import '../../screens/home/home_screen.dart';
import '../../screens/home/main_shell.dart';
import '../../screens/orders/order_history_screen.dart';
import '../../screens/products/product_detail_screen.dart';
import '../../screens/products/product_listing_screen.dart';
import '../../screens/profile/profile_screen.dart';
import '../../providers/auth_provider.dart';
import 'app_routes.dart';

class AppRouter {
  AppRouter._();

  static final GlobalKey<NavigatorState> rootNavigatorKey =
      GlobalKey<NavigatorState>();

  static GoRouter createRouter(AuthProvider authProvider) {
    return GoRouter(
      navigatorKey: rootNavigatorKey,
      initialLocation: AppRoutes.login,
      refreshListenable: authProvider,
      redirect: (BuildContext context, GoRouterState state) {
        final String location = state.matchedLocation;
        final bool onPublicScreen =
            location == AppRoutes.login ||
            location == AppRoutes.register ||
            location == AppRoutes.devWidgets;
        final bool authenticated = authProvider.isAuthenticated;

        if (!authenticated && !onPublicScreen) {
          return AppRoutes.login;
        }

        if (authenticated &&
            (location == AppRoutes.login || location == AppRoutes.register)) {
          return AppRoutes.home;
        }

        return null;
      },
      routes: <RouteBase>[
        GoRoute(
          path: AppRoutes.login,
          name: 'login',
          builder: (BuildContext context, GoRouterState state) {
            return const LoginScreen();
          },
        ),
        GoRoute(
          path: AppRoutes.register,
          name: 'register',
          builder: (BuildContext context, GoRouterState state) {
            return const RegisterScreen();
          },
        ),
        GoRoute(
          path: AppRoutes.devWidgets,
          name: 'dev-widgets',
          builder: (BuildContext context, GoRouterState state) {
            return const WidgetShowcaseScreen();
          },
        ),
        StatefulShellRoute.indexedStack(
          builder:
              (
                BuildContext context,
                GoRouterState state,
                StatefulNavigationShell navigationShell,
              ) {
                return MainShell(navigationShell: navigationShell);
              },
          branches: <StatefulShellBranch>[
            StatefulShellBranch(
              routes: <RouteBase>[
                GoRoute(
                  path: AppRoutes.home,
                  name: 'home',
                  builder: (BuildContext context, GoRouterState state) {
                    return const HomeScreen();
                  },
                ),
              ],
            ),
            StatefulShellBranch(
              routes: <RouteBase>[
                GoRoute(
                  path: AppRoutes.products,
                  name: 'products',
                  builder: (BuildContext context, GoRouterState state) {
                    final String? categoryId =
                        state.uri.queryParameters['categoryId'];
                    final bool featuredOnly =
                        state.uri.queryParameters['featured'] == 'true';

                    return ProductListingScreen(
                      initialCategoryId: categoryId,
                      initialFeaturedOnly: featuredOnly,
                    );
                  },
                ),
              ],
            ),
            StatefulShellBranch(
              routes: <RouteBase>[
                GoRoute(
                  path: AppRoutes.cart,
                  name: 'cart',
                  builder: (BuildContext context, GoRouterState state) {
                    return const CartScreen();
                  },
                ),
              ],
            ),
            StatefulShellBranch(
              routes: <RouteBase>[
                GoRoute(
                  path: AppRoutes.profile,
                  name: 'profile',
                  builder: (BuildContext context, GoRouterState state) {
                    return const ProfileScreen();
                  },
                ),
              ],
            ),
          ],
        ),
        GoRoute(
          path: AppRoutes.productDetailTemplate,
          name: 'product-detail',
          parentNavigatorKey: rootNavigatorKey,
          builder: (BuildContext context, GoRouterState state) {
            final String productId = state.pathParameters['id'] ?? 'unknown';
            return ProductDetailScreen(productId: productId);
          },
        ),
        GoRoute(
          path: AppRoutes.checkout,
          name: 'checkout',
          parentNavigatorKey: rootNavigatorKey,
          builder: (BuildContext context, GoRouterState state) {
            return const CheckoutScreen();
          },
        ),
        GoRoute(
          path: AppRoutes.orders,
          name: 'orders',
          parentNavigatorKey: rootNavigatorKey,
          builder: (BuildContext context, GoRouterState state) {
            return const OrderHistoryScreen();
          },
        ),
        GoRoute(
          path: AppRoutes.orderSuccess,
          name: 'order-success',
          parentNavigatorKey: rootNavigatorKey,
          builder: (BuildContext context, GoRouterState state) {
            final String? orderId = state.uri.queryParameters['orderId'];
            return OrderSuccessScreen(orderId: orderId);
          },
        ),
      ],
    );
  }
}
