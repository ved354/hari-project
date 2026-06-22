import 'dart:async';
import 'package:flutter/material.dart';
import '../models/product_model.dart';
import '../models/category_model.dart';
import '../services/firestore_service.dart';

class ProductProvider extends ChangeNotifier {
  final FirestoreService _firestoreService = FirestoreService();

  List<ProductModel> _products = [];
  List<ProductModel> _filteredProducts = [];
  List<ProductModel> _newArrivals = [];
  List<ProductModel> _bestsellers = [];
  List<CategoryModel> _categories = [];
  bool _isLoading = false;
  String? _error;
  StreamSubscription? _productSubscription;

  // Filter state
  String? _selectedCategoryId;
  String? _selectedColour;
  String? _selectedOccasion;
  String? _selectedFabric;
  double? _minPrice;
  double? _maxPrice;
  String _sortBy = 'newest';

  // Getters
  List<ProductModel> get products => _products;
  List<ProductModel> get filteredProducts => _filteredProducts;
  List<ProductModel> get newArrivals => _newArrivals;
  List<ProductModel> get bestsellers => _bestsellers;
  List<CategoryModel> get categories => _categories;
  bool get isLoading => _isLoading;
  String? get error => _error;
  String? get selectedCategoryId => _selectedCategoryId;
  String get sortBy => _sortBy;

  /// Initialize and load data
  Future<void> initialize() async {
    _isLoading = true;
    notifyListeners();

    try {
      await Future.wait([
        loadCategories(),
        loadNewArrivals(),
        loadBestsellers(),
      ]);
    } catch (e) {
      _error = 'Failed to load products.';
    }

    _isLoading = false;
    notifyListeners();
  }

  /// Load all categories
  Future<void> loadCategories() async {
    _categories = await _firestoreService.getCategories();
    notifyListeners();
  }

  /// Load new arrivals
  Future<void> loadNewArrivals() async {
    _newArrivals = await _firestoreService.getNewArrivals(limit: 8);
    notifyListeners();
  }

  /// Load bestsellers
  Future<void> loadBestsellers() async {
    _bestsellers = await _firestoreService.getBestsellers(limit: 8);
    notifyListeners();
  }

  /// Load all products (for admin)
  Future<void> loadAllProducts() async {
    _isLoading = true;
    notifyListeners();

    try {
      _products = await _firestoreService.getProducts();
    } catch (e) {
      _error = 'Failed to load products.';
    }

    _isLoading = false;
    notifyListeners();
  }

  /// Stream products for real-time admin view
  void streamProducts() {
    _productSubscription?.cancel();
    _productSubscription = _firestoreService.streamProducts().listen(
      (products) {
        _products = products;
        notifyListeners();
      },
      onError: (e) {
        _error = 'Error streaming products.';
        notifyListeners();
      },
    );
  }

  /// Load products by category
  Future<void> loadProductsByCategory(String categoryId) async {
    _isLoading = true;
    _selectedCategoryId = categoryId;
    notifyListeners();

    try {
      _filteredProducts =
          await _firestoreService.getProductsByCategory(categoryId);
    } catch (e) {
      _error = 'Failed to load products.';
    }

    _isLoading = false;
    notifyListeners();
  }

  /// Apply filters
  Future<void> applyFilters({
    String? categoryId,
    double? minPrice,
    double? maxPrice,
    String? colour,
    String? occasion,
    String? fabric,
    String? sortBy,
  }) async {
    _isLoading = true;
    _selectedCategoryId = categoryId ?? _selectedCategoryId;
    _minPrice = minPrice;
    _maxPrice = maxPrice;
    _selectedColour = colour;
    _selectedOccasion = occasion;
    _selectedFabric = fabric;
    _sortBy = sortBy ?? _sortBy;
    notifyListeners();

    try {
      _filteredProducts = await _firestoreService.getFilteredProducts(
        categoryId: _selectedCategoryId,
        minPrice: _minPrice,
        maxPrice: _maxPrice,
        colour: _selectedColour,
        occasion: _selectedOccasion,
        fabric: _selectedFabric,
        sortBy: _sortBy,
      );
    } catch (e) {
      _error = 'Failed to filter products.';
    }

    _isLoading = false;
    notifyListeners();
  }

  /// Clear all filters
  void clearFilters() {
    _selectedCategoryId = null;
    _selectedColour = null;
    _selectedOccasion = null;
    _selectedFabric = null;
    _minPrice = null;
    _maxPrice = null;
    _sortBy = 'newest';
    _filteredProducts = [];
    notifyListeners();
  }

  /// Search products
  Future<List<ProductModel>> searchProducts(String query) async {
    if (query.isEmpty) return [];
    return await _firestoreService.searchProducts(query);
  }

  /// Add product (admin)
  Future<String> addProduct(ProductModel product) async {
    final id = await _firestoreService.addProduct(product);
    await loadAllProducts();
    return id;
  }

  /// Update product (admin)
  Future<void> updateProduct(
      String id, Map<String, dynamic> data) async {
    await _firestoreService.updateProduct(id, data);
    await loadAllProducts();
  }

  /// Delete product (admin)
  Future<void> deleteProduct(String id) async {
    await _firestoreService.deleteProduct(id);
    await loadAllProducts();
  }

  /// Increment product views
  Future<void> incrementViews(String productId) async {
    await _firestoreService.incrementProductViews(productId);
  }

  /// Get single product
  Future<ProductModel?> getProduct(String id) async {
    return await _firestoreService.getProduct(id);
  }

  /// Get category name by ID
  String getCategoryName(String categoryId) {
    final category = _categories.firstWhere(
      (c) => c.id == categoryId,
      orElse: () => CategoryModel(id: '', name: 'Unknown'),
    );
    return category.name;
  }

  @override
  void dispose() {
    _productSubscription?.cancel();
    super.dispose();
  }
}
