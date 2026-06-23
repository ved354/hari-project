import 'dart:async';
import 'package:flutter/material.dart';
import '../models/order_model.dart';
import '../providers/cart_provider.dart';
import '../services/firestore_service.dart';

class OrderProvider extends ChangeNotifier {
  final FirestoreService _firestoreService = FirestoreService();

  List<OrderModel> _orders = [];
  List<OrderModel> _userOrders = [];
  bool _isLoading = false;
  String? _error;
  StreamSubscription? _orderSubscription;
  StreamSubscription? _userOrderSubscription;

  // Getters
  List<OrderModel> get orders => _orders;
  List<OrderModel> get userOrders => _userOrders;
  bool get isLoading => _isLoading;
  String? get error => _error;

  /// Orders awaiting payment verification
  List<OrderModel> get pendingVerification =>
      _orders.where((o) => o.needsPaymentVerification).toList();

  void streamAllOrders() {
    _orderSubscription?.cancel();
    _orderSubscription = _firestoreService.streamAllOrders().listen(
      (orders) {
        _orders = orders;
        notifyListeners();
      },
      onError: (e) {
        _error = 'Error loading orders.';
        notifyListeners();
      },
    );
  }

  void streamUserOrders(String userId) {
    _userOrderSubscription?.cancel();
    _userOrderSubscription =
        _firestoreService.streamUserOrders(userId).listen(
      (orders) {
        _userOrders = orders;
        notifyListeners();
      },
      onError: (e) {
        _error = 'Error loading orders.';
        notifyListeners();
      },
    );
  }

  /// Legacy direct create
  Future<String?> createOrder(OrderModel order) async {
    _isLoading = true;
    _error = null;
    notifyListeners();
    try {
      final orderId = await _firestoreService.createOrder(order);
      _isLoading = false;
      notifyListeners();
      return orderId;
    } catch (e) {
      _error = 'Failed to create order. Please try again.';
      _isLoading = false;
      notifyListeners();
      return null;
    }
  }

  /// SAFE: creates order only if stock is available — throws Exception on failure
  Future<String?> createOrderWithStockCheck(
      OrderModel order, List<CartItem> cartItems) async {
    _isLoading = true;
    _error = null;
    notifyListeners();
    try {
      final orderId = await _firestoreService.orderWithStockCheck(
          order.toJson(), cartItems);
      _isLoading = false;
      notifyListeners();
      return orderId;
    } on Exception {
      _isLoading = false;
      notifyListeners();
      rethrow; // Let the UI handle the specific message
    } catch (e) {
      _isLoading = false;
      _error = 'Failed to place order.';
      notifyListeners();
      return null;
    }
  }

  /// Update order status (admin)
  Future<void> updateOrderStatus(String orderId, String status,
      {String? cancelReason}) async {
    try {
      await _firestoreService.updateOrderStatus(orderId, status,
          cancelReason: cancelReason);
    } catch (e) {
      _error = 'Failed to update order status.';
      notifyListeners();
    }
  }

  /// Get orders by date range (admin)
  Future<List<OrderModel>> getOrdersByDateRange(
      DateTime start, DateTime end) async {
    return await _firestoreService.getOrdersByDateRange(start, end);
  }

  /// Get today's orders count (admin dashboard)
  Future<int> getTodaysOrdersCount() async {
    return await _firestoreService.getTodaysOrdersCount();
  }

  /// Get pending orders count (admin dashboard)
  Future<int> getPendingOrdersCount() async {
    return await _firestoreService.getPendingOrdersCount();
  }

  /// Get revenue for date range (admin dashboard)
  Future<double> getRevenue(DateTime start, DateTime end) async {
    return await _firestoreService.getRevenue(start, end);
  }

  /// Clear error
  void clearError() {
    _error = null;
    notifyListeners();
  }

  @override
  void dispose() {
    _orderSubscription?.cancel();
    _userOrderSubscription?.cancel();
    super.dispose();
  }
}
