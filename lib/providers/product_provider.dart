import 'package:flutter/material.dart';
import 'package:haider_store/model/product.dart';
import 'package:haider_store/services/product_service.dart';
import 'package:haider_store/utils/dynamics.dart';

enum SaveProductStatus { success, alreadyExists, failed }
enum UpdateProductStatus { success, notFound, failed }
enum DeleteProductStatus { success, notFound, failed }

class ProductProvider extends ChangeNotifier {
  ProductProvider(this._productService);

  final ProductService _productService;

  List<Product> _products = [];
  List<Product> _filteredProducts = [];

  bool _isLoading = false;
  bool _isSaving = false;
  bool _isUpdating = false;
  bool _isDeleting = false;
  String _searchQuery = '';

  List<Product> get products => List.unmodifiable(_products);
  List<Product> get filteredProducts => List.unmodifiable(_filteredProducts);
  bool get isLoading => _isLoading;
  bool get isSaving => _isSaving;
  bool get isUpdating => _isUpdating;
  bool get isDeleting => _isDeleting;

  Future<void> loadProducts({bool forceRefresh = false}) async {
    if (_isLoading) {
      return;
    }

    _isLoading = true;
    notifyListeners();

    try {
      if (!forceRefresh && allProducts.isNotEmpty) {
        _products = List<Product>.from(allProducts);
      } else {
        _products = await _productService.fetchProducts();
        allProducts = List<Product>.from(_products);
      }

      _applyFilter();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void filterProducts(String query) {
    _searchQuery = query;
    _applyFilter();
    notifyListeners();
  }

  Future<SaveProductStatus> saveProduct(Product product) async {
    if (_isSaving) {
      return SaveProductStatus.failed;
    }

    _isSaving = true;
    notifyListeners();

    try {
      final added = await _productService.addProduct(product);

      if (!added) {
        return SaveProductStatus.alreadyExists;
      }

      _products.add(product);
      allProducts = List<Product>.from(_products);
      _applyFilter();
      return SaveProductStatus.success;
    } catch (_) {
      return SaveProductStatus.failed;
    } finally {
      _isSaving = false;
      notifyListeners();
    }
  }

  Future<UpdateProductStatus> updateProduct(Product product) async {
    if (_isUpdating) {
      return UpdateProductStatus.failed;
    }

    _isUpdating = true;
    notifyListeners();

    try {
      final updated = await _productService.updateProduct(product);
      if (!updated) {
        return UpdateProductStatus.notFound;
      }

      final index = _products.indexWhere((item) => item.barcode == product.barcode);
      if (index == -1) {
        return UpdateProductStatus.notFound;
      }

      _products[index] = product;
      allProducts = List<Product>.from(_products);
      _applyFilter();
      return UpdateProductStatus.success;
    } catch (_) {
      return UpdateProductStatus.failed;
    } finally {
      _isUpdating = false;
      notifyListeners();
    }
  }

  Future<DeleteProductStatus> deleteProduct(String barcode) async {
    if (_isDeleting) {
      return DeleteProductStatus.failed;
    }

    _isDeleting = true;
    notifyListeners();

    try {
      final deleted = await _productService.deleteProduct(barcode);
      if (!deleted) {
        return DeleteProductStatus.notFound;
      }

      _products.removeWhere((product) => product.barcode == barcode);
      allProducts = List<Product>.from(_products);
      _applyFilter();
      return DeleteProductStatus.success;
    } catch (_) {
      return DeleteProductStatus.failed;
    } finally {
      _isDeleting = false;
      notifyListeners();
    }
  }

  void _applyFilter() {
    if (_searchQuery.isEmpty) {
      _filteredProducts = List<Product>.from(_products);
      return;
    }

    final lowerCaseQuery = _searchQuery.toLowerCase();
    _filteredProducts =
        _products.where((product) {
          return product.barcode.toLowerCase().contains(lowerCaseQuery) ||
              product.productName.toLowerCase().contains(lowerCaseQuery);
        }).toList();
  }

}

class ProductProviderScope extends InheritedNotifier<ProductProvider> {
  const ProductProviderScope({
    super.key,
    required ProductProvider notifier,
    required super.child,
  }) : super(notifier: notifier);

  static ProductProvider of(BuildContext context, {bool listen = true}) {
    if (listen) {
      final scope =
          context.dependOnInheritedWidgetOfExactType<ProductProviderScope>();
      if (scope?.notifier == null) {
        throw FlutterError('ProductProviderScope not found in widget tree.');
      }
      return scope!.notifier!;
    }

    final element =
        context.getElementForInheritedWidgetOfExactType<ProductProviderScope>();
    final widget = element?.widget as ProductProviderScope?;
    if (widget?.notifier == null) {
      throw FlutterError('ProductProviderScope not found in widget tree.');
    }

    return widget!.notifier!;
  }
}
