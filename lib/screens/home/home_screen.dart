import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../core/constants/app_colors.dart';
import '../../core/routes/app_routes.dart';
import '../../models/category_model.dart';
import '../../models/product_model.dart';
import '../../providers/cart_provider.dart';
import '../../providers/product_provider.dart';
import '../../widgets/common/error_widget.dart';
import '../../widgets/common/loading_indicator.dart';
import '../../widgets/home/category_chip.dart';
import '../../widgets/products/product_card.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final ProductProvider provider = context.read<ProductProvider>();
      provider.fetchCategories();
      provider.fetchFeaturedProducts();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text(
              'Fashion Store',
              style: Theme.of(context).textTheme.headlineMedium,
            ),
            Text(
              'Trade picks for today',
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ],
        ),
        actions: <Widget>[
          Consumer<CartProvider>(
            builder: (BuildContext context, CartProvider cartProvider, _) {
              final int itemCount = cartProvider.totalItemsCount;

              return IconButton(
                tooltip: 'Open cart',
                onPressed: () => context.go(AppRoutes.cart),
                icon: Stack(
                  clipBehavior: Clip.none,
                  children: <Widget>[
                    const Icon(Icons.shopping_bag_outlined),
                    if (itemCount > 0)
                      Positioned(
                        right: -6,
                        top: -8,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 5,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.primaryDark,
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: Text(
                            itemCount > 99 ? '99+' : '$itemCount',
                            style: Theme.of(context).textTheme.bodySmall
                                ?.copyWith(
                                  color: AppColors.surface,
                                  fontSize: 10,
                                  fontWeight: FontWeight.w600,
                                ),
                          ),
                        ),
                      ),
                  ],
                ),
              );
            },
          ),
        ],
      ),
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: () => context.read<ProductProvider>().refreshHomeData(),
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: <Widget>[
              _HeroBanner(
                onTap: () => context.go('${AppRoutes.products}?featured=true'),
              ),
              const SizedBox(height: 24),
              _CategoriesSection(
                onRetry: () =>
                    context.read<ProductProvider>().fetchCategories(),
              ),
              const SizedBox(height: 24),
              _FeaturedProductsSection(
                onRetry: () =>
                    context.read<ProductProvider>().fetchFeaturedProducts(),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _HeroBanner extends StatelessWidget {
  const _HeroBanner({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Ink(
        height: 180,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          image: const DecorationImage(
            image: NetworkImage(
              'https://images.unsplash.com/photo-1483985988355-763728e1935b?q=80&w=1400&auto=format&fit=crop',
            ),
            fit: BoxFit.cover,
          ),
        ),
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            gradient: LinearGradient(
              colors: <Color>[
                Colors.black.withValues(alpha: 0.08),
                Colors.black.withValues(alpha: 0.56),
              ],
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
            ),
          ),
          padding: const EdgeInsets.all(18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.end,
            children: <Widget>[
              Text(
                'New Arrivals',
                style: Theme.of(
                  context,
                ).textTheme.headlineLarge?.copyWith(color: AppColors.surface),
              ),
              const SizedBox(height: 4),
              Text(
                'Editorial fits and timeless layers',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: AppColors.surface.withValues(alpha: 0.92),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CategoriesSection extends StatelessWidget {
  const _CategoriesSection({required this.onRetry});

  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Consumer<ProductProvider>(
      builder: (BuildContext context, ProductProvider provider, _) {
        final List<CategoryModel> categories = provider.categories;

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            _SectionHeader(
              title: 'Shop by Category',
              actionLabel: 'See all',
              onActionTap: () => context.go(AppRoutes.products),
            ),
            const SizedBox(height: 12),
            if (provider.isLoadingCategories && categories.isEmpty)
              const LoadingIndicator(message: 'Loading categories...')
            else if (provider.categoriesError != null && categories.isEmpty)
              AppErrorWidget(
                message: provider.categoriesError!,
                onRetry: onRetry,
              )
            else if (categories.isEmpty)
              const _EmptySection(message: 'No categories available yet.')
            else
              SizedBox(
                height: 40,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: categories.length,
                  separatorBuilder: (BuildContext context, int index) =>
                      const SizedBox(width: 8),
                  itemBuilder: (BuildContext context, int index) {
                    final CategoryModel category = categories[index];
                    return CategoryChip(
                      label: category.name,
                      onTap: () {
                        final String encoded = Uri.encodeQueryComponent(
                          category.id,
                        );
                        context.go('${AppRoutes.products}?categoryId=$encoded');
                      },
                    );
                  },
                ),
              ),
          ],
        );
      },
    );
  }
}

class _FeaturedProductsSection extends StatelessWidget {
  const _FeaturedProductsSection({required this.onRetry});

  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Consumer<ProductProvider>(
      builder: (BuildContext context, ProductProvider provider, _) {
        final List<ProductModel> products = provider.featuredProducts;

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            _SectionHeader(
              title: 'Featured Products',
              actionLabel: 'Browse all',
              onActionTap: () => context.go(AppRoutes.products),
            ),
            const SizedBox(height: 12),
            if (provider.isLoadingFeaturedProducts && products.isEmpty)
              const LoadingIndicator(message: 'Loading featured products...')
            else if (provider.featuredProductsError != null && products.isEmpty)
              AppErrorWidget(
                message: provider.featuredProductsError!,
                onRetry: onRetry,
              )
            else if (products.isEmpty)
              const _EmptySection(
                message: 'No featured products available yet.',
              )
            else
              SizedBox(
                height: 320,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: products.length,
                  separatorBuilder: (BuildContext context, int index) =>
                      const SizedBox(width: 12),
                  itemBuilder: (BuildContext context, int index) {
                    final ProductModel product = products[index];

                    return SizedBox(
                      width: 190,
                      child: ProductCard(
                        name: product.name,
                        price: product.price,
                        imageUrl: product.primaryImageUrl,
                        onTap: () {
                          context.push(AppRoutes.productDetail(product.id));
                        },
                      ),
                    );
                  },
                ),
              ),
          ],
        );
      },
    );
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({
    required this.title,
    required this.actionLabel,
    required this.onActionTap,
  });

  final String title;
  final String actionLabel;
  final VoidCallback onActionTap;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: <Widget>[
        Expanded(
          child: Text(title, style: Theme.of(context).textTheme.headlineMedium),
        ),
        TextButton(onPressed: onActionTap, child: Text(actionLabel)),
      ],
    );
  }
}

class _EmptySection extends StatelessWidget {
  const _EmptySection({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surface,
        border: Border.all(color: AppColors.border),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(message, style: Theme.of(context).textTheme.bodyMedium),
    );
  }
}
