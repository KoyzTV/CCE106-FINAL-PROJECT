import 'package:flutter/material.dart';
import '../models/category_model.dart';
import '../services/firestore_service.dart';

class CategoryProvider extends ChangeNotifier {
  final FirestoreService _firestoreService = FirestoreService();

  List<CategoryModel> _categories = [];
  bool _isLoading = false;

  List<CategoryModel> get categories => _categories;
  bool get isLoading => _isLoading;

  CategoryProvider() {
    _loadCategories();
  }

  void _loadCategories() {
    _isLoading = true;
    _firestoreService.getCategories().listen((list) {
      _categories = list;
      _isLoading = false;
      notifyListeners();
    });
  }

  Future<void> addCategory(String name, String description) async {
    final category = CategoryModel(
      id: '',
      name: name,
      description: description,
      createdAt: DateTime.now(),
      isActive: true,
    );
    await _firestoreService.addCategory(category);
  }

  Future<void> updateCategory(CategoryModel category) async {
    await _firestoreService.updateCategory(category);
  }

  Future<void> deleteCategory(String categoryId) async {
    await _firestoreService.deleteCategory(categoryId);
  }
}

