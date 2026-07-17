import 'package:flutter/material.dart';
import '../models/product_model.dart';
import '../services/firestore_service.dart';

class ProductProvider extends ChangeNotifier {
  final FirestoreService _firestoreService = FirestoreService();

  List<ProductModel> _products = [];
  bool _isLoading = false;
  String _searchQuery = '';
  String _selectedCategoryId = '';

  List<ProductModel> get products => _products;
  bool get isLoading => _isLoading;
  String get searchQuery => _searchQuery;
  String get selectedCategoryId => _selectedCategoryId;

  List<ProductModel> get filteredProducts {
    return _products.where((product) {
      final matchesSearch =
          product.name.toLowerCase().contains(_searchQuery.toLowerCase()) ||
              product.sku.toLowerCase().contains(_searchQuery.toLowerCase());
      final matchesCategory = _selectedCategoryId.isEmpty ||
          product.categoryId == _selectedCategoryId;
      return matchesSearch && matchesCategory && product.isActive;
    }).toList();
  }

  List<ProductModel> get lowStockProducts {
    return _products
        .where((product) => product.isLowStock && product.isActive)
        .toList();
  }

  double get totalInventoryValue {
    return _products
        .where((p) => p.isActive)
        .fold(0.0, (sum, item) => sum + (item.price * item.stockQuantity));
  }

  ProductProvider() {
    _loadProducts();
  }

  void _loadProducts() {
    _isLoading = true;
    _firestoreService.getProducts().listen((list) {
      _products = list;
      _isLoading = false;
      notifyListeners();
    });
  }

  void setSearchQuery(String query) {
    _searchQuery = query;
    notifyListeners();
  }

  void selectCategory(String categoryId) {
    _selectedCategoryId = categoryId;
    notifyListeners();
  }

  Future<void> addProduct({
    required String name,
    required String sku,
    required String imageUrl,
    required String categoryId,
    required String description,
    required double price,
    required double costPrice,
    required int stockQuantity,
    required int lowStockThreshold,
  }) async {
    final product = ProductModel(
      id: '',
      name: name,
      sku: sku,
      imageUrl: imageUrl,
      categoryId: categoryId,
      description: description,
      price: price,
      costPrice: costPrice,
      stockQuantity: stockQuantity,
      lowStockThreshold: lowStockThreshold,
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
      isActive: true,
    );
    await _firestoreService.addProduct(product);
  }

  Future<void> updateProduct(ProductModel product) async {
    await _firestoreService
        .updateProduct(product.copyWith(updatedAt: DateTime.now()));
  }

  Future<void> updateStock(String productId, int newQuantity) async {
    await _firestoreService.updateProductStock(productId, newQuantity);
  }

  Future<void> deleteProduct(String productId) async {
    await _firestoreService.deleteProduct(productId);
  }
}
