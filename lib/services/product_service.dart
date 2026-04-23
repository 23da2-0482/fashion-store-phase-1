import '../models/category_model.dart';
import '../models/product_model.dart';
import 'mock/mock_catalog_data.dart';

class ProductService {
  Stream<List<CategoryModel>> getCategories() {
    final List<CategoryModel> sorted = List<CategoryModel>.from(
      MockCatalogData.categories,
    )..sort((CategoryModel a, CategoryModel b) => a.order.compareTo(b.order));

    return Stream<List<CategoryModel>>.value(sorted);
  }

  Stream<List<ProductModel>> getFeaturedProducts() {
    final List<ProductModel> featured = MockCatalogData.products
        .where((ProductModel product) => product.isFeatured)
        .toList();
    _sortByNewest(featured);
    return Stream<List<ProductModel>>.value(featured);
  }

  Stream<List<ProductModel>> getProductsByCategory(String categoryId) {
    final String sanitizedCategoryId = categoryId.trim();
    if (sanitizedCategoryId.isEmpty) {
      return getAllProducts();
    }

    final List<ProductModel> products = MockCatalogData.products
        .where((ProductModel product) => product.categoryId == sanitizedCategoryId)
        .toList();
    _sortByNewest(products);

    return Stream<List<ProductModel>>.value(products);
  }

  Stream<List<ProductModel>> getAllProducts() {
    final List<ProductModel> products = List<ProductModel>.from(
      MockCatalogData.products,
    );
    _sortByNewest(products);

    return Stream<List<ProductModel>>.value(products);
  }

  Future<ProductModel?> getProductById(String productId) async {
    final String sanitizedId = productId.trim();
    if (sanitizedId.isEmpty) {
      return null;
    }

    for (final ProductModel product in MockCatalogData.products) {
      if (product.id == sanitizedId) {
        return product;
      }
    }

    return null;
  }

  void _sortByNewest(List<ProductModel> products) {
    products.sort((ProductModel a, ProductModel b) {
      final DateTime aDate = a.createdAt ?? DateTime.fromMillisecondsSinceEpoch(0);
      final DateTime bDate = b.createdAt ?? DateTime.fromMillisecondsSinceEpoch(0);
      return bDate.compareTo(aDate);
    });
  }
}
