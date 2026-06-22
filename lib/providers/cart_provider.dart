import 'package:flutter/material.dart';
import '../models/product_model.dart';
import '../models/order_model.dart';

class CartItem {
  final ProductModel product;
  int quantity;

  CartItem({required this.product, this.quantity = 1});

  double get total => product.effectivePrice * quantity;
}

class CartProvider extends ChangeNotifier {
  final List<CartItem> _items = [];
  double _discountPercent = 0;
  String? _appliedCode;

  // Getters
  List<CartItem> get items => List.unmodifiable(_items);
  int get itemCount => _items.length;
  bool get isEmpty => _items.isEmpty;
  String? get appliedCode => _appliedCode;
  double get discountPercent => _discountPercent;

  /// Cart subtotal before discount
  double get subtotal {
    double total = 0;
    for (var item in _items) {
      total += item.total;
    }
    return total;
  }

  /// Discount amount
  double get discountAmount => subtotal * (_discountPercent / 100);

  /// Final total after discount
  double get totalAmount => subtotal - discountAmount;

  /// Total quantity of all items
  int get totalQuantity {
    int total = 0;
    for (var item in _items) {
      total += item.quantity;
    }
    return total;
  }

  /// Add product to cart
  void addToCart(ProductModel product) {
    final existingIndex =
        _items.indexWhere((item) => item.product.id == product.id);
    if (existingIndex >= 0) {
      _items[existingIndex].quantity++;
    } else {
      _items.add(CartItem(product: product));
    }
    notifyListeners();
  }

  /// Remove product from cart
  void removeFromCart(String productId) {
    _items.removeWhere((item) => item.product.id == productId);
    notifyListeners();
  }

  /// Update quantity for a cart item
  void updateQuantity(String productId, int quantity) {
    if (quantity <= 0) {
      removeFromCart(productId);
      return;
    }
    final index =
        _items.indexWhere((item) => item.product.id == productId);
    if (index >= 0) {
      _items[index].quantity = quantity;
      notifyListeners();
    }
  }

  /// Increment quantity
  void incrementQuantity(String productId) {
    final index =
        _items.indexWhere((item) => item.product.id == productId);
    if (index >= 0) {
      _items[index].quantity++;
      notifyListeners();
    }
  }

  /// Decrement quantity
  void decrementQuantity(String productId) {
    final index =
        _items.indexWhere((item) => item.product.id == productId);
    if (index >= 0) {
      if (_items[index].quantity > 1) {
        _items[index].quantity--;
      } else {
        _items.removeAt(index);
      }
      notifyListeners();
    }
  }

  /// Check if product is in cart
  bool isInCart(String productId) {
    return _items.any((item) => item.product.id == productId);
  }

  /// Get quantity for a product
  int getQuantity(String productId) {
    final item = _items.where((item) => item.product.id == productId);
    return item.isNotEmpty ? item.first.quantity : 0;
  }

  /// Apply discount code
  void applyDiscount(String code, double percent) {
    _appliedCode = code;
    _discountPercent = percent;
    notifyListeners();
  }

  /// Remove discount
  void removeDiscount() {
    _appliedCode = null;
    _discountPercent = 0;
    notifyListeners();
  }

  /// Convert cart items to order items
  List<OrderItem> toOrderItems() {
    return _items
        .map((item) => OrderItem(
              productId: item.product.id,
              productName: item.product.name,
              imageUrl: item.product.imageUrls.isNotEmpty
                  ? item.product.imageUrls.first
                  : '',
              price: item.product.effectivePrice,
              quantity: item.quantity,
            ))
        .toList();
  }

  /// Clear the entire cart
  void clearCart() {
    _items.clear();
    _discountPercent = 0;
    _appliedCode = null;
    notifyListeners();
  }
}
