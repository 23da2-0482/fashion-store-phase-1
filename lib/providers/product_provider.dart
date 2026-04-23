import 'dart:async';

import 'package:flutter/foundation.dart';

import '../models/category_model.dart';
import '../models/product_model.dart';
import '../services/product_service.dart';

/// Holds home-catalog state for categories and featured products.
class ProductProvider extends ChangeNotifier {
  ProductProvider({required ProductService productService})
    : _productService = productService;

  final ProductService _productService;

  StreamSubscription<List<CategoryModel>>? _categoriesSubscription;
  StreamSubscription<List<ProductModel>>? _featuredProductsSubscription;

  List<CategoryModel> _categories = const <CategoryModel>[];
  List<ProductModel> _featuredProducts = const <ProductModel>[];

  bool _isLoadingCategories = false;
  bool _isLoadingFeaturedProducts = false;

  String? _categoriesError;
  String? _featuredProductsError;

  List<CategoryModel> get categories => _categories;

  List<ProductModel> get featuredProducts => _featuredProducts;

  bool get isLoadingCategories => _isLoadingCategories;

  bool get isLoadingFeaturedProducts => _isLoadingFeaturedProducts;

  String? get categoriesError => _categoriesError;

  String? get featuredProductsError => _featuredProductsError;

  void fetchCategories() {
    _categoriesSubscription?.cancel();
    _isLoadingCategories = true;
    _categoriesError = null;
    notifyListeners();

    _categoriesSubscription = _productService.getCategories().listen(
      (List<CategoryModel> categories) {
        _categories = categories;
        _isLoadingCategories = false;
        _categoriesError = null;
        notifyListeners();
      },
      onError: (Object error) {
        _categories = const <CategoryModel>[];
        _isLoadingCategories = false;
        _categoriesError = _mapError(error);
        notifyListeners();
      },
    );
  }

  void fetchFeaturedProducts() {
    _featuredProductsSubscription?.cancel();
    _isLoadingFeaturedProducts = true;
    _featuredProductsError = null;
    notifyListeners();

    _featuredProductsSubscription = _productService
        .getFeaturedProducts()
        .listen(
          (List<ProductModel> products) {
            _featuredProducts = products;
            _isLoadingFeaturedProducts = false;
            _featuredProductsError = null;
            notifyListeners();
          },
          onError: (Object error) {
            _featuredProducts = const <ProductModel>[];
            _isLoadingFeaturedProducts = false;
            _featuredProductsError = _mapError(error);
            notifyListeners();
          },
        );
  }

  Future<void> refreshHomeData() async {
    fetchCategories();
    fetchFeaturedProducts();
  }

  String _mapError(Object error) {
    final String message = error.toString();

    if (message.isEmpty) {
      return 'Failed to load products. Please try again.';
    }

    return message;
  }

  @override
  void dispose() {
    _categoriesSubscription?.cancel();
    _featuredProductsSubscription?.cancel();
    super.dispose();
  }
}
