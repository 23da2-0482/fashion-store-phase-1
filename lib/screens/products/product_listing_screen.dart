import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../core/constants/app_colors.dart';
import '../../core/routes/app_routes.dart';
import '../../models/category_model.dart';
import '../../models/product_model.dart';
import '../../services/product_service.dart';
import '../../widgets/common/error_widget.dart';
import '../../widgets/common/loading_indicator.dart';
import '../../widgets/home/category_chip.dart';
import '../../widgets/products/product_card.dart';

class ProductListingScreen extends StatefulWidget {
  const ProductListingScreen({
    super.key,
    this.initialCategoryId,
    this.initialFeaturedOnly = false,
  });

  final String? initialCategoryId;
  final bool initialFeaturedOnly;

  @override
  State<ProductListingScreen> createState() => _ProductListingScreenState();
}

enum _SortOption { newest, priceLowToHigh, priceHighToLow }

class _ProductListingScreenState extends State<ProductListingScreen> {
  late final ProductService _productService;

  Stream<List<CategoryModel>>? _categoriesStream;
  Stream<List<ProductModel>>? _productsStream;

  String? _selectedCategoryId;
  String? _setupError;
  bool _featuredOnly = false;
  _SortOption _selectedSort = _SortOption.newest;

  @override
  void initState() {
    super.initState();
    _productService = context.read<ProductService>();
    _selectedCategoryId = _sanitizeCategoryId(widget.initialCategoryId);
    _featuredOnly = widget.initialFeaturedOnly && _selectedCategoryId == null;
    _initializeStreams();
  }

  String? _sanitizeCategoryId(String? categoryId) {
    if (categoryId == null) {
      return null;
    }

    final String value = categoryId.trim();
    if (value.isEmpty) {
      return null;
    }

    return value;
  }

  void _initializeStreams() {
    try {
      _categoriesStream = _productService.getCategories();
      _productsStream = _createProductsStream();
      _setupError = null;
    } catch (error) {
      _categoriesStream = null;
      _productsStream = null;
      _setupError = error.toString();
    }
  }

  Stream<List<ProductModel>> _createProductsStream() {
    final String? categoryId = _selectedCategoryId;
    if (categoryId == null) {
      if (_featuredOnly) {
        return _productService.getFeaturedProducts();
      }

      return _productService.getAllProducts();
    }

    return _productService.getProductsByCategory(categoryId);
  }

  void _retrySetup() {
    setState(_initializeStreams);
  }

  void _selectCategory(String? categoryId) {
    setState(() {
      _selectedCategoryId = categoryId;
      _featuredOnly = false;
      _productsStream = _createProductsStream();
    });
  }

  List<ProductModel> _applySort(List<ProductModel> products) {
    final List<ProductModel> sorted = List<ProductModel>.from(products);

    switch (_selectedSort) {
      case _SortOption.newest:
        sorted.sort((ProductModel a, ProductModel b) {
          final DateTime aDate =
              a.createdAt ?? DateTime.fromMillisecondsSinceEpoch(0);
          final DateTime bDate =
              b.createdAt ?? DateTime.fromMillisecondsSinceEpoch(0);
          return bDate.compareTo(aDate);
        });
      case _SortOption.priceLowToHigh:
        sorted.sort(
          (ProductModel a, ProductModel b) => a.price.compareTo(b.price),
        );
      case _SortOption.priceHighToLow:
        sorted.sort(
          (ProductModel a, ProductModel b) => b.price.compareTo(a.price),
        );
    }

    return sorted;
  }

  String _sortLabel(_SortOption option) {
    switch (option) {
      case _SortOption.newest:
        return 'Newest';
      case _SortOption.priceLowToHigh:
        return 'Price: Low to High';
      case _SortOption.priceHighToLow:
        return 'Price: High to Low';
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_setupError != null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Shop')),
        body: AppErrorWidget(message: _setupError!, onRetry: _retrySetup),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Shop'),
        actions: <Widget>[
          IconButton(
            tooltip: 'Open cart',
            onPressed: () => context.go(AppRoutes.cart),
            icon: const Icon(Icons.shopping_bag_outlined),
          ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: <Widget>[
            _CategoryFilterSection(
              categoriesStream: _categoriesStream!,
              selectedCategoryId: _selectedCategoryId,
              onSelectCategory: _selectCategory,
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
              child: Row(
                children: <Widget>[
                  Expanded(
                    child: Text(
                      _featuredOnly ? 'Featured products' : 'Browse products',
                      style: Theme.of(context).textTheme.headlineMedium,
                    ),
                  ),
                  DropdownButton<_SortOption>(
                    value: _selectedSort,
                    underline: const SizedBox.shrink(),
                    borderRadius: BorderRadius.circular(12),
                    onChanged: (_SortOption? value) {
                      if (value == null) {
                        return;
                      }

                      setState(() {
                        _selectedSort = value;
                      });
                    },
                    items: _SortOption.values
                        .map(
                          (_SortOption option) => DropdownMenuItem<_SortOption>(
                            value: option,
                            child: Text(_sortLabel(option)),
                          ),
                        )
                        .toList(),
                  ),
                ],
              ),
            ),
            Expanded(
              child: StreamBuilder<List<ProductModel>>(
                stream: _productsStream,
                builder:
                    (
                      BuildContext context,
                      AsyncSnapshot<List<ProductModel>> snapshot,
                    ) {
                      if (snapshot.hasError) {
                        return AppErrorWidget(
                          message: snapshot.error.toString(),
                          onRetry: _retrySetup,
                        );
                      }

                      if (!snapshot.hasData) {
                        return const LoadingIndicator(
                          message: 'Loading products...',
                        );
                      }

                      final List<ProductModel> products = _applySort(
                        snapshot.data!,
                      );

                      if (products.isEmpty) {
                        return const _EmptyProductsView();
                      }

                      return GridView.builder(
                        padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                        gridDelegate:
                            const SliverGridDelegateWithFixedCrossAxisCount(
                              crossAxisCount: 2,
                              crossAxisSpacing: 12,
                              mainAxisSpacing: 12,
                              childAspectRatio: 0.54,
                            ),
                        itemCount: products.length,
                        itemBuilder: (BuildContext context, int index) {
                          final ProductModel product = products[index];
                          return ProductCard(
                            name: product.name,
                            price: product.price,
                            imageUrl: product.primaryImageUrl,
                            onTap: () {
                              context.push(AppRoutes.productDetail(product.id));
                            },
                          );
                        },
                      );
                    },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CategoryFilterSection extends StatelessWidget {
  const _CategoryFilterSection({
    required this.categoriesStream,
    required this.selectedCategoryId,
    required this.onSelectCategory,
  });

  final Stream<List<CategoryModel>> categoriesStream;
  final String? selectedCategoryId;
  final ValueChanged<String?> onSelectCategory;

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<List<CategoryModel>>(
      stream: categoriesStream,
      builder:
          (BuildContext context, AsyncSnapshot<List<CategoryModel>> snapshot) {
            final List<Widget> chips = <Widget>[
              CategoryChip(
                label: 'All',
                selected: selectedCategoryId == null,
                onTap: () => onSelectCategory(null),
              ),
            ];

            if (snapshot.hasData) {
              for (final CategoryModel category in snapshot.data!) {
                chips.add(
                  CategoryChip(
                    label: category.name,
                    selected: selectedCategoryId == category.id,
                    onTap: () => onSelectCategory(category.id),
                  ),
                );
              }
            }

            return Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    'Category',
                    style: Theme.of(context).textTheme.labelLarge?.copyWith(
                      color: AppColors.textMuted,
                    ),
                  ),
                  const SizedBox(height: 10),
                  SizedBox(
                    height: 40,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      itemCount: chips.length,
                      separatorBuilder: (BuildContext context, int index) =>
                          const SizedBox(width: 8),
                      itemBuilder: (BuildContext context, int index) {
                        return chips[index];
                      },
                    ),
                  ),
                  if (snapshot.connectionState == ConnectionState.waiting &&
                      !snapshot.hasData) ...<Widget>[
                    const SizedBox(height: 10),
                    const LinearProgressIndicator(minHeight: 2),
                  ],
                  if (snapshot.hasError) ...<Widget>[
                    const SizedBox(height: 10),
                    Text(
                      'Unable to load categories.',
                      style: Theme.of(
                        context,
                      ).textTheme.bodySmall?.copyWith(color: AppColors.error),
                    ),
                  ],
                ],
              ),
            );
          },
    );
  }
}

class _EmptyProductsView extends StatelessWidget {
  const _EmptyProductsView();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Container(
          constraints: const BoxConstraints(maxWidth: 420),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AppColors.border),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              const Icon(
                Icons.inventory_2_outlined,
                color: AppColors.textMuted,
                size: 30,
              ),
              const SizedBox(height: 10),
              Text(
                'No products found for this filter.',
                style: Theme.of(context).textTheme.bodyMedium,
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
