import 'dart:async';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../core/constants/app_colors.dart';
import '../../core/routes/app_router.dart';
import '../../core/routes/app_routes.dart';
import '../../models/cart_item_model.dart';
import '../../models/product_model.dart';
import '../../providers/auth_provider.dart';
import '../../services/cart_service.dart';
import '../../services/product_service.dart';
import '../../widgets/common/error_widget.dart';
import '../../widgets/common/fashion_store_button.dart';
import '../../widgets/common/loading_indicator.dart';

class ProductDetailScreen extends StatefulWidget {
  const ProductDetailScreen({super.key, required this.productId});

  final String productId;

  @override
  State<ProductDetailScreen> createState() => _ProductDetailScreenState();
}

class _ProductDetailScreenState extends State<ProductDetailScreen> {
  late final ProductService _productService;
  late final CartService _cartService;

  late Future<ProductModel?> _productFuture;
  Timer? _snackBarDismissTimer;

  int _activeImageIndex = 0;
  String? _selectedSize;
  String? _selectedColor;
  bool _isDescriptionExpanded = false;
  bool _isAddingToCart = false;

  @override
  void initState() {
    super.initState();
    _productService = context.read<ProductService>();
    _cartService = context.read<CartService>();
    _productFuture = _productService.getProductById(widget.productId);
  }

  void _retryFetch() {
    setState(() {
      _productFuture = _productService.getProductById(widget.productId);
    });
  }

  Future<void> _handleAddToCart(ProductModel product) async {
    final String? size = _selectedSize;
    final String? color = _selectedColor;

    if (product.sizes.isNotEmpty && size == null) {
      _showSnackBar('Please select a size.');
      return;
    }

    if (product.colors.isNotEmpty && color == null) {
      _showSnackBar('Please select a color.');
      return;
    }

    final String? userId = context.read<AuthProvider>().currentUser?.uid;
    if (userId == null || userId.isEmpty) {
      _showSnackBar('Please sign in to add items to your cart.');
      context.go(AppRoutes.login);
      return;
    }

    setState(() {
      _isAddingToCart = true;
    });

    try {
      final CartItemModel item = CartItemModel(
        id: '',
        productId: product.id,
        name: product.name,
        imageUrl: product.primaryImageUrl,
        price: product.price,
        size: size ?? '',
        color: color ?? '',
        quantity: 1,
      );

      await _cartService.addItem(uid: userId, item: item);

      if (!mounted) {
        return;
      }

      _showCartAddedSnackBar(product.name);
    } catch (error) {
      _showSnackBar(error.toString());
    } finally {
      if (mounted) {
        setState(() {
          _isAddingToCart = false;
        });
      }
    }
  }

  void _showSnackBar(String message) {
    if (!mounted) {
      return;
    }

    _cancelSnackBarDismissTimer();
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(message),
          behavior: SnackBarBehavior.floating,
          duration: const Duration(seconds: 3),
        ),
      );
    _scheduleSnackBarDismiss();
  }

  void _showCartAddedSnackBar(String productName) {
    if (!mounted) {
      return;
    }

    _cancelSnackBarDismissTimer();
    final ScaffoldMessengerState messenger = ScaffoldMessenger.of(context);
    messenger.hideCurrentSnackBar(reason: SnackBarClosedReason.remove);
    messenger.showSnackBar(
      SnackBar(
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 3),
        content: Row(
          children: <Widget>[
            Expanded(
              child: Text(
                '$productName added to cart.',
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            TextButton(
              onPressed: () {
                _cancelSnackBarDismissTimer();
                messenger.hideCurrentSnackBar(
                  reason: SnackBarClosedReason.action,
                );

                final BuildContext? rootContext =
                    AppRouter.rootNavigatorKey.currentContext;
                if (rootContext != null) {
                  GoRouter.of(rootContext).go(AppRoutes.cart);
                  return;
                }

                context.go(AppRoutes.cart);
              },
              child: const Text('View Cart'),
            ),
          ],
        ),
      ),
    );
    _scheduleSnackBarDismiss();
  }

  void _scheduleSnackBarDismiss() {
    _cancelSnackBarDismissTimer();
    _snackBarDismissTimer = Timer(const Duration(seconds: 3), () {
      if (!mounted) {
        return;
      }

      ScaffoldMessenger.of(context).hideCurrentSnackBar();
    });
  }

  void _cancelSnackBarDismissTimer() {
    _snackBarDismissTimer?.cancel();
    _snackBarDismissTimer = null;
  }

  Color _parseColor(String value) {
    final String normalized = value.trim().toLowerCase();

    const Map<String, Color> namedColors = <String, Color>{
      'black': Colors.black,
      'white': Colors.white,
      'red': Colors.red,
      'green': Colors.green,
      'blue': Colors.blue,
      'navy': Color(0xFF1C2B5A),
      'beige': Color(0xFFD9C7A3),
      'brown': Color(0xFF6D4C41),
      'pink': Color(0xFFE91E63),
      'gray': Colors.grey,
      'grey': Colors.grey,
    };

    if (namedColors.containsKey(normalized)) {
      return namedColors[normalized]!;
    }

    final String hex = normalized.replaceAll('#', '');
    try {
      if (hex.length == 6) {
        return Color(int.parse('FF$hex', radix: 16));
      }

      if (hex.length == 8) {
        return Color(int.parse(hex, radix: 16));
      }
    } on FormatException {
      return AppColors.border;
    }

    return AppColors.border;
  }

  @override
  void dispose() {
    _cancelSnackBarDismissTimer();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<ProductModel?>(
      future: _productFuture,
      builder: (BuildContext context, AsyncSnapshot<ProductModel?> snapshot) {
        if (snapshot.hasError) {
          return Scaffold(
            appBar: AppBar(title: const Text('Product Details')),
            body: AppErrorWidget(
              message: snapshot.error.toString(),
              onRetry: _retryFetch,
            ),
          );
        }

        if (!snapshot.hasData) {
          return const Scaffold(
            body: LoadingIndicator(message: 'Loading product details...'),
          );
        }

        final ProductModel? product = snapshot.data;
        if (product == null) {
          return Scaffold(
            appBar: AppBar(title: const Text('Product Details')),
            body: const AppErrorWidget(message: 'Product not found.'),
          );
        }

        final List<String> images = product.imageUrls.isEmpty
            ? const <String>['']
            : product.imageUrls;

        return Scaffold(
          appBar: AppBar(
            title: const Text('Product Details'),
            actions: <Widget>[
              IconButton(
                tooltip: 'Open cart',
                onPressed: () => context.go(AppRoutes.cart),
                icon: const Icon(Icons.shopping_bag_outlined),
              ),
            ],
          ),
          body: SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  _ImageGallery(
                    images: images,
                    activeIndex: _activeImageIndex,
                    onPageChanged: (int index) {
                      setState(() {
                        _activeImageIndex = index;
                      });
                    },
                  ),
                  const SizedBox(height: 16),
                  Text(
                    product.name,
                    style: Theme.of(context).textTheme.headlineLarge,
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: <Widget>[
                      Text(
                        '\$${product.price.toStringAsFixed(2)}',
                        style: Theme.of(context).textTheme.headlineMedium
                            ?.copyWith(
                              color: AppColors.primaryDark,
                              fontWeight: FontWeight.w700,
                            ),
                      ),
                      if (product.hasDiscount) ...<Widget>[
                        const SizedBox(width: 10),
                        Text(
                          '\$${product.originalPrice.toStringAsFixed(2)}',
                          style: Theme.of(context).textTheme.bodyMedium
                              ?.copyWith(
                                decoration: TextDecoration.lineThrough,
                              ),
                        ),
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(999),
                            color: AppColors.accent,
                          ),
                          child: Text(
                            '-${product.discountPercent.round()}%',
                            style: Theme.of(context).textTheme.bodySmall
                                ?.copyWith(
                                  color: AppColors.text,
                                  fontWeight: FontWeight.w600,
                                ),
                          ),
                        ),
                      ],
                    ],
                  ),
                  const SizedBox(height: 20),
                  if (product.sizes.isNotEmpty) ...<Widget>[
                    Text('Size', style: Theme.of(context).textTheme.labelLarge),
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: product.sizes.map((String size) {
                        final bool isSelected = _selectedSize == size;
                        return ChoiceChip(
                          label: Text(size),
                          selected: isSelected,
                          onSelected: (_) {
                            setState(() {
                              _selectedSize = size;
                            });
                          },
                          side: BorderSide(
                            color: isSelected
                                ? AppColors.primaryDark
                                : AppColors.border,
                          ),
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 20),
                  ],
                  if (product.colors.isNotEmpty) ...<Widget>[
                    Text(
                      'Color',
                      style: Theme.of(context).textTheme.labelLarge,
                    ),
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 12,
                      runSpacing: 10,
                      children: product.colors.map((String colorValue) {
                        final bool isSelected = _selectedColor == colorValue;
                        final Color color = _parseColor(colorValue);
                        return InkWell(
                          borderRadius: BorderRadius.circular(999),
                          onTap: () {
                            setState(() {
                              _selectedColor = colorValue;
                            });
                          },
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 6,
                            ),
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(999),
                              border: Border.all(
                                color: isSelected
                                    ? AppColors.primaryDark
                                    : AppColors.border,
                                width: isSelected ? 1.5 : 1,
                              ),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: <Widget>[
                                Container(
                                  width: 18,
                                  height: 18,
                                  decoration: BoxDecoration(
                                    color: color,
                                    shape: BoxShape.circle,
                                    border: Border.all(color: Colors.black12),
                                  ),
                                ),
                                const SizedBox(width: 6),
                                Text(colorValue),
                              ],
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 20),
                  ],
                  Text(
                    'Description',
                    style: Theme.of(context).textTheme.labelLarge,
                  ),
                  const SizedBox(height: 8),
                  AnimatedCrossFade(
                    firstChild: Text(
                      product.description,
                      maxLines: 3,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.bodyLarge,
                    ),
                    secondChild: Text(
                      product.description,
                      style: Theme.of(context).textTheme.bodyLarge,
                    ),
                    crossFadeState: _isDescriptionExpanded
                        ? CrossFadeState.showSecond
                        : CrossFadeState.showFirst,
                    duration: const Duration(milliseconds: 220),
                  ),
                  TextButton(
                    onPressed: () {
                      setState(() {
                        _isDescriptionExpanded = !_isDescriptionExpanded;
                      });
                    },
                    child: Text(
                      _isDescriptionExpanded ? 'Show less' : 'Read more',
                    ),
                  ),
                ],
              ),
            ),
          ),
          bottomNavigationBar: SafeArea(
            top: false,
            minimum: const EdgeInsets.fromLTRB(16, 10, 16, 14),
            child: FashionStoreButton(
              label: 'Add to Cart',
              icon: Icons.shopping_bag_outlined,
              isLoading: _isAddingToCart,
              onPressed: () => _handleAddToCart(product),
            ),
          ),
        );
      },
    );
  }
}

class _ImageGallery extends StatelessWidget {
  const _ImageGallery({
    required this.images,
    required this.activeIndex,
    required this.onPageChanged,
  });

  final List<String> images;
  final int activeIndex;
  final ValueChanged<int> onPageChanged;

  @override
  Widget build(BuildContext context) {
    final double galleryHeight = (MediaQuery.of(context).size.width * 1.15)
        .clamp(280.0, 460.0);

    return Column(
      children: <Widget>[
        SizedBox(
          height: galleryHeight,
          child: ClipRRect(
            borderRadius: BorderRadius.circular(16),
            child: PageView.builder(
              itemCount: images.length,
              onPageChanged: onPageChanged,
              itemBuilder: (BuildContext context, int index) {
                final String imageUrl = images[index];
                if (imageUrl.isEmpty) {
                  return Container(
                    color: AppColors.surface,
                    alignment: Alignment.center,
                    child: const Icon(
                      Icons.image_not_supported_outlined,
                      color: AppColors.textMuted,
                      size: 30,
                    ),
                  );
                }

                return Image.network(
                  imageUrl,
                  fit: BoxFit.cover,
                  errorBuilder: (BuildContext context, Object error, _) {
                    return Container(
                      color: AppColors.surface,
                      alignment: Alignment.center,
                      child: const Icon(
                        Icons.broken_image_outlined,
                        color: AppColors.textMuted,
                        size: 30,
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 6,
          children: List<Widget>.generate(images.length, (int index) {
            final bool isActive = index == activeIndex;
            return AnimatedContainer(
              duration: const Duration(milliseconds: 180),
              width: isActive ? 16 : 8,
              height: 8,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(999),
                color: isActive ? AppColors.primaryDark : AppColors.border,
              ),
            );
          }),
        ),
      ],
    );
  }
}
