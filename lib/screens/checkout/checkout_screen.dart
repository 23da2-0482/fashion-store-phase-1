import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../core/constants/app_colors.dart';
import '../../core/routes/app_routes.dart';
import '../../core/utils/validators.dart';
import '../../models/cart_item_model.dart';
import '../../models/order_model.dart';
import '../../providers/auth_provider.dart';
import '../../providers/cart_provider.dart';
import '../../services/order_service.dart';
import '../../widgets/common/fashion_store_button.dart';
import '../../widgets/common/fashion_store_text_field.dart';

class CheckoutScreen extends StatefulWidget {
  const CheckoutScreen({super.key});

  @override
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _addressController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();

  late final OrderService _orderService;

  bool _isPlacingOrder = false;

  @override
  void initState() {
    super.initState();
    _orderService = context.read<OrderService>();
    _prefillDeliveryDetails();
  }

  Future<void> _prefillDeliveryDetails() async {
    final authUser = context.read<AuthProvider>().currentUser;
    if (authUser == null) {
      return;
    }

    if (!mounted) {
      return;
    }

    _nameController.text = authUser.name;
    _addressController.text = authUser.address;
    _phoneController.text = authUser.phone;
  }

  Future<void> _placeOrder() async {
    final CartProvider cartProvider = context.read<CartProvider>();
    final String? userId = context.read<AuthProvider>().currentUser?.uid;

    if (userId == null || userId.isEmpty) {
      _showSnackBar('Please sign in to place an order.');
      context.go(AppRoutes.login);
      return;
    }

    if (!_formKey.currentState!.validate()) {
      return;
    }

    if (cartProvider.items.isEmpty) {
      _showSnackBar('Your cart is empty. Add items before checkout.');
      context.go(AppRoutes.products);
      return;
    }

    setState(() {
      _isPlacingOrder = true;
    });

    try {
      final List<OrderItemModel> orderItems = cartProvider.items
          .map(
            (CartItemModel item) => OrderItemModel(
              productId: item.productId,
              name: item.name,
              imageUrl: item.imageUrl,
              price: item.price,
              size: item.size,
              color: item.color,
              quantity: item.quantity,
            ),
          )
          .toList();

      final OrderModel order = OrderModel(
        id: '',
        userId: userId,
        items: orderItems,
        totalAmount: cartProvider.totalAmount,
        deliveryName: _nameController.text.trim(),
        deliveryAddress: _addressController.text.trim(),
        deliveryPhone: _phoneController.text.trim(),
        status: 'placed',
        createdAt: null,
      );

      final String orderId = await _orderService.placeOrder(order);
      await cartProvider.clearCart();

      if (!mounted) {
        return;
      }

      final String encodedOrderId = Uri.encodeQueryComponent(orderId);
      context.go('${AppRoutes.orderSuccess}?orderId=$encodedOrderId');
    } catch (error) {
      _showSnackBar(error.toString());
    } finally {
      if (mounted) {
        setState(() {
          _isPlacingOrder = false;
        });
      }
    }
  }

  void _showSnackBar(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(content: Text(message), behavior: SnackBarBehavior.floating),
      );
  }

  @override
  void dispose() {
    _nameController.dispose();
    _addressController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Checkout')),
      body: Consumer<CartProvider>(
        builder: (BuildContext context, CartProvider cartProvider, _) {
          return SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 20),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    _SectionCard(
                      title: 'Delivery Details',
                      child: Column(
                        children: <Widget>[
                          FashionStoreTextField(
                            controller: _nameController,
                            label: 'Full Name',
                            validator: (String? value) =>
                                Validators.requiredField(
                                  value,
                                  fieldName: 'Name',
                                ),
                            textInputAction: TextInputAction.next,
                          ),
                          const SizedBox(height: 12),
                          FashionStoreTextField(
                            controller: _addressController,
                            label: 'Delivery Address',
                            validator: (String? value) =>
                                Validators.requiredField(
                                  value,
                                  fieldName: 'Address',
                                ),
                            textInputAction: TextInputAction.next,
                          ),
                          const SizedBox(height: 12),
                          FashionStoreTextField(
                            controller: _phoneController,
                            label: 'Phone Number',
                            validator: (String? value) =>
                                Validators.requiredField(
                                  value,
                                  fieldName: 'Phone',
                                ),
                            keyboardType: TextInputType.phone,
                            textInputAction: TextInputAction.done,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 14),
                    _SectionCard(
                      title: 'Order Summary',
                      child: cartProvider.items.isEmpty
                          ? Text(
                              'No items available in your cart.',
                              style: Theme.of(context).textTheme.bodyMedium,
                            )
                          : Column(
                              children: <Widget>[
                                ...cartProvider.items.map(
                                  (CartItemModel item) => Padding(
                                    padding: const EdgeInsets.only(bottom: 10),
                                    child: Row(
                                      children: <Widget>[
                                        Expanded(
                                          child: Text(
                                            '${item.name} x${item.quantity}',
                                            maxLines: 2,
                                            overflow: TextOverflow.ellipsis,
                                            style: Theme.of(
                                              context,
                                            ).textTheme.bodyLarge,
                                          ),
                                        ),
                                        const SizedBox(width: 8),
                                        Text(
                                          '\$${(item.price * item.quantity).toStringAsFixed(2)}',
                                          style: Theme.of(
                                            context,
                                          ).textTheme.labelLarge,
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                                const Divider(color: AppColors.border),
                                _PriceRow(
                                  label: 'Subtotal',
                                  value: cartProvider.subtotal,
                                ),
                                _PriceRow(
                                  label: 'Shipping',
                                  value: cartProvider.shippingFee,
                                ),
                                _PriceRow(
                                  label: 'Total',
                                  value: cartProvider.totalAmount,
                                  emphasize: true,
                                ),
                              ],
                            ),
                    ),
                    const SizedBox(height: 14),
                    _SectionCard(
                      title: 'Payment',
                      child: Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(color: AppColors.border),
                          color: AppColors.background,
                        ),
                        child: Row(
                          children: <Widget>[
                            const Icon(
                              Icons.local_shipping_outlined,
                              color: AppColors.primaryDark,
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                'Cash on Delivery',
                                style: Theme.of(context).textTheme.labelLarge,
                              ),
                            ),
                            Text(
                              'Default',
                              style: Theme.of(context).textTheme.bodySmall,
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    FashionStoreButton(
                      label: 'Place Order',
                      icon: Icons.check_circle_outline,
                      isLoading: _isPlacingOrder,
                      onPressed: _placeOrder,
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _SectionCard extends StatelessWidget {
  const _SectionCard({required this.title, required this.child});

  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(title, style: Theme.of(context).textTheme.headlineMedium),
          const SizedBox(height: 12),
          child,
        ],
      ),
    );
  }
}

class _PriceRow extends StatelessWidget {
  const _PriceRow({
    required this.label,
    required this.value,
    this.emphasize = false,
  });

  final String label;
  final double value;
  final bool emphasize;

  @override
  Widget build(BuildContext context) {
    final TextStyle? style = emphasize
        ? Theme.of(context).textTheme.labelLarge?.copyWith(
            fontWeight: FontWeight.w700,
            color: AppColors.text,
          )
        : Theme.of(
            context,
          ).textTheme.bodyMedium?.copyWith(color: AppColors.text);

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        children: <Widget>[
          Expanded(child: Text(label, style: style)),
          Text('\$${value.toStringAsFixed(2)}', style: style),
        ],
      ),
    );
  }
}
