import 'package:firebase_analytics/firebase_analytics.dart';

class AnalyticsService {
  final FirebaseAnalytics _analytics = FirebaseAnalytics.instance;

  /// Get the analytics observer for GoRouter/Navigator
  FirebaseAnalyticsObserver get observer =>
      FirebaseAnalyticsObserver(analytics: _analytics);

  /// Log product view
  Future<void> logProductView(String productId, String productName) async {
    await _analytics.logViewItem(
      items: [
        AnalyticsEventItem(
          itemId: productId,
          itemName: productName,
        ),
      ],
    );
  }

  /// Log add to cart
  Future<void> logAddToCart(
      String productId, String productName, double price) async {
    await _analytics.logAddToCart(
      items: [
        AnalyticsEventItem(
          itemId: productId,
          itemName: productName,
          price: price,
        ),
      ],
    );
  }

  /// Log purchase/order
  Future<void> logPurchase(String orderId, double totalAmount) async {
    await _analytics.logPurchase(
      transactionId: orderId,
      value: totalAmount,
      currency: 'INR',
    );
  }

  /// Log search
  Future<void> logSearch(String searchTerm) async {
    await _analytics.logSearch(searchTerm: searchTerm);
  }

  /// Log category view
  Future<void> logCategoryView(String categoryName) async {
    await _analytics.logEvent(
      name: 'view_category',
      parameters: {'category_name': categoryName},
    );
  }

  /// Log screen view
  Future<void> logScreenView(String screenName) async {
    await _analytics.logScreenView(screenName: screenName);
  }

  /// Log custom event
  Future<void> logEvent(
      String name, Map<String, Object>? parameters) async {
    await _analytics.logEvent(name: name, parameters: parameters);
  }

  /// Set user ID for analytics
  Future<void> setUserId(String userId) async {
    await _analytics.setUserId(id: userId);
  }
}
