import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../core/constants/app_colors.dart';
import '../../core/routes/app_routes.dart';
import '../../models/cart_item_model.dart';
import '../../providers/cart_provider.dart';
import '../../widgets/cart/cart_item_tile.dart';
import '../../widgets/common/error_widget.dart';
import '../../widgets/common/fashion_store_button.dart';
import '../../widgets/common/loading_indicator.dart';

class CartScreen extends StatelessWidget {
  const CartScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Cart')),
      body: Consumer<CartProvider>(
        builder: (BuildContext context, CartProvider cartProvider, _) {
          if (cartProvider.isLoading && cartProvider.items.isEmpty) {
            return const LoadingIndicator(message: 'Loading your cart...');
          }

          if (cartProvider.errorMessage != null && cartProvider.items.isEmpty) {
            return AppErrorWidget(
              message: cartProvider.errorMessage!,
              onRetry: () => cartProvider.retry(),
            );
          }

          if (cartProvider.items.isEmpty) {
            return const _EmptyCartState();
          }

          return Column(
            children: <Widget>[
              Expanded(
                child: ListView.separated(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
                  itemCount: cartProvider.items.length,
                  separatorBuilder: (BuildContext context, int index) =>
                      const SizedBox(height: 10),
                  itemBuilder: (BuildContext context, int index) {
                    final CartItemModel item = cartProvider.items[index];

                    return CartItemTile(
                      item: item,
                      onIncrement: () => cartProvider.incrementQuantity(item),
                      onDecrement: () => cartProvider.decrementQuantity(item),
                      onRemove: () => cartProvider.removeItem(item.id),
                    );
                  },
                ),
              ),
              _OrderSummary(cartProvider: cartProvider),
            ],
          );
        },
      ),
    );
  }
}

class _OrderSummary extends StatelessWidget {
  const _OrderSummary({required this.cartProvider});

  final CartProvider cartProvider;

  @override
  Widget build(BuildContext context) {
    Widget buildLine(String label, double value, {bool emphasize = false}) {
      final TextStyle? style = emphasize
          ? Theme.of(context).textTheme.labelLarge?.copyWith(
              fontWeight: FontWeight.w700,
              color: AppColors.text,
            )
          : Theme.of(
              context,
            ).textTheme.bodyMedium?.copyWith(color: AppColors.text);

      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Row(
          children: <Widget>[
            Expanded(child: Text(label, style: style)),
            Text('\$${value.toStringAsFixed(2)}', style: style),
          ],
        ),
      );
    }

    return SafeArea(
      top: false,
      minimum: const EdgeInsets.fromLTRB(16, 6, 16, 14),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppColors.border),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            buildLine('Subtotal', cartProvider.subtotal),
            buildLine('Shipping', cartProvider.shippingFee),
            const Divider(height: 20, color: AppColors.border),
            buildLine('Total', cartProvider.totalAmount, emphasize: true),
            const SizedBox(height: 12),
            FashionStoreButton(
              label: 'Proceed to Checkout',
              icon: Icons.lock_outline,
              onPressed: () {
                context.push(AppRoutes.checkout);
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _EmptyCartState extends StatelessWidget {
  const _EmptyCartState();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 380),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Container(
                width: 64,
                height: 64,
                decoration: BoxDecoration(
                  color: AppColors.primary.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(18),
                ),
                alignment: Alignment.center,
                child: const Icon(
                  Icons.shopping_bag_outlined,
                  color: AppColors.primaryDark,
                  size: 32,
                ),
              ),
              const SizedBox(height: 14),
              Text(
                'Your cart is empty',
                style: Theme.of(context).textTheme.headlineMedium,
              ),
              const SizedBox(height: 8),
              Text(
                'Add something you love from the trade catalog.',
                style: Theme.of(context).textTheme.bodyMedium,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),
              FashionStoreButton(
                label: 'Continue Shopping',
                onPressed: () => context.go(AppRoutes.products),
                icon: Icons.storefront_outlined,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
