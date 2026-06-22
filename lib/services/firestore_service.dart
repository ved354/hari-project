import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/product_model.dart';
import '../models/order_model.dart';
import '../models/user_model.dart';
import '../models/category_model.dart';
import '../models/review_model.dart';
import '../models/enquiry_model.dart';
import '../models/promotion_model.dart';

class FirestoreService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  // ============================================================
  // SETTINGS
  // ============================================================

  /// Get general settings document
  Future<Map<String, dynamic>> getSettings() async {
    final doc = await _db.collection('settings').doc('general').get();
    return doc.data() ?? {};
  }

  /// Stream general settings for real-time updates
  Stream<Map<String, dynamic>> streamSettings() {
    return _db.collection('settings').doc('general').snapshots().map(
          (doc) => doc.data() ?? {},
        );
  }

  /// Update settings fields
  Future<void> updateSettings(Map<String, dynamic> data) async {
    await _db.collection('settings').doc('general').set(
          data,
          SetOptions(merge: true),
        );
  }

  // ============================================================
  // CATEGORIES
  // ============================================================

  /// Get all visible categories ordered by 'order' field
  Future<List<CategoryModel>> getCategories() async {
    final snapshot = await _db
        .collection('categories')
        .orderBy('order')
        .get();
    return snapshot.docs
        .map((doc) => CategoryModel.fromJson(doc.data(), doc.id))
        .toList();
  }

  /// Stream all categories
  Stream<List<CategoryModel>> streamCategories() {
    return _db.collection('categories').orderBy('order').snapshots().map(
          (snapshot) => snapshot.docs
              .map((doc) => CategoryModel.fromJson(doc.data(), doc.id))
              .toList(),
        );
  }

  /// Add a new category
  Future<String> addCategory(CategoryModel category) async {
    final docRef = await _db.collection('categories').add(category.toJson());
    return docRef.id;
  }

  /// Update a category
  Future<void> updateCategory(String id, Map<String, dynamic> data) async {
    await _db.collection('categories').doc(id).update(data);
  }

  /// Delete a category
  Future<void> deleteCategory(String id) async {
    await _db.collection('categories').doc(id).delete();
  }

  // ============================================================
  // PRODUCTS
  // ============================================================

  /// Get all products
  Future<List<ProductModel>> getProducts() async {
    final snapshot = await _db
        .collection('products')
        .orderBy('createdAt', descending: true)
        .get();
    return snapshot.docs
        .map((doc) => ProductModel.fromJson(doc.data(), doc.id))
        .toList();
  }

  /// Stream all products
  Stream<List<ProductModel>> streamProducts() {
    return _db
        .collection('products')
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => ProductModel.fromJson(doc.data(), doc.id))
            .toList());
  }

  /// Get products by category
  Future<List<ProductModel>> getProductsByCategory(String categoryId) async {
    final snapshot = await _db
        .collection('products')
        .where('categoryId', isEqualTo: categoryId)
        .where('available', isEqualTo: true)
        .orderBy('createdAt', descending: true)
        .get();
    return snapshot.docs
        .map((doc) => ProductModel.fromJson(doc.data(), doc.id))
        .toList();
  }

  /// Get new arrivals (recent products)
  Future<List<ProductModel>> getNewArrivals({int limit = 8}) async {
    final snapshot = await _db
        .collection('products')
        .where('available', isEqualTo: true)
        .orderBy('createdAt', descending: true)
        .limit(limit)
        .get();
    return snapshot.docs
        .map((doc) => ProductModel.fromJson(doc.data(), doc.id))
        .toList();
  }

  /// Get bestsellers (by sold count)
  Future<List<ProductModel>> getBestsellers({int limit = 8}) async {
    final snapshot = await _db
        .collection('products')
        .where('available', isEqualTo: true)
        .orderBy('soldCount', descending: true)
        .limit(limit)
        .get();
    return snapshot.docs
        .map((doc) => ProductModel.fromJson(doc.data(), doc.id))
        .toList();
  }

  /// Search products by name (case-insensitive prefix search)
  Future<List<ProductModel>> searchProducts(String query) async {
    final lowerQuery = query.toLowerCase();
    final snapshot = await _db
        .collection('products')
        .where('available', isEqualTo: true)
        .orderBy('name')
        .startAt([lowerQuery])
        .endAt(['$lowerQuery\uf8ff'])
        .limit(20)
        .get();
    return snapshot.docs
        .map((doc) => ProductModel.fromJson(doc.data(), doc.id))
        .toList();
  }

  /// Get products with filters
  Future<List<ProductModel>> getFilteredProducts({
    String? categoryId,
    double? minPrice,
    double? maxPrice,
    String? colour,
    String? occasion,
    String? fabric,
    String? sortBy,
    bool descending = true,
  }) async {
    Query<Map<String, dynamic>> query =
        _db.collection('products').where('available', isEqualTo: true);

    if (categoryId != null && categoryId.isNotEmpty) {
      query = query.where('categoryId', isEqualTo: categoryId);
    }

    if (colour != null && colour.isNotEmpty) {
      query = query.where('colour', isEqualTo: colour);
    }

    if (occasion != null && occasion.isNotEmpty) {
      query = query.where('occasion', isEqualTo: occasion);
    }

    if (fabric != null && fabric.isNotEmpty) {
      query = query.where('fabric', isEqualTo: fabric);
    }

    // Apply sort
    switch (sortBy) {
      case 'price_asc':
        query = query.orderBy('price', descending: false);
        break;
      case 'price_desc':
        query = query.orderBy('price', descending: true);
        break;
      case 'newest':
        query = query.orderBy('createdAt', descending: true);
        break;
      case 'popular':
        query = query.orderBy('soldCount', descending: true);
        break;
      default:
        query = query.orderBy('createdAt', descending: true);
    }

    final snapshot = await query.limit(50).get();
    
    // Apply price filter client-side (Firestore limitation with inequality on different fields)
    var products = snapshot.docs
        .map((doc) => ProductModel.fromJson(doc.data(), doc.id))
        .toList();

    if (minPrice != null) {
      products = products.where((p) => p.effectivePrice >= minPrice).toList();
    }
    if (maxPrice != null) {
      products = products.where((p) => p.effectivePrice <= maxPrice).toList();
    }

    return products;
  }

  /// Get a single product by ID
  Future<ProductModel?> getProduct(String id) async {
    final doc = await _db.collection('products').doc(id).get();
    if (!doc.exists) return null;
    return ProductModel.fromJson(doc.data()!, doc.id);
  }

  /// Stream a single product
  Stream<ProductModel?> streamProduct(String id) {
    return _db.collection('products').doc(id).snapshots().map((doc) {
      if (!doc.exists) return null;
      return ProductModel.fromJson(doc.data()!, doc.id);
    });
  }

  /// Add a new product
  Future<String> addProduct(ProductModel product) async {
    final docRef = await _db.collection('products').add(product.toJson());
    return docRef.id;
  }

  /// Update a product
  Future<void> updateProduct(String id, Map<String, dynamic> data) async {
    await _db.collection('products').doc(id).update(data);
  }

  /// Delete a product
  Future<void> deleteProduct(String id) async {
    await _db.collection('products').doc(id).delete();
  }

  /// Increment product view count
  Future<void> incrementProductViews(String productId) async {
    await _db.collection('products').doc(productId).update({
      'views': FieldValue.increment(1),
    });
  }

  /// Update product average rating
  Future<void> updateProductRating(String productId) async {
    final reviews = await _db
        .collection('reviews')
        .where('productId', isEqualTo: productId)
        .where('visible', isEqualTo: true)
        .get();

    if (reviews.docs.isEmpty) {
      await _db.collection('products').doc(productId).update({'avgRating': 0.0});
      return;
    }

    double totalRating = 0;
    for (var doc in reviews.docs) {
      totalRating += (doc.data()['rating'] ?? 0).toDouble();
    }
    final avg = totalRating / reviews.docs.length;

    await _db.collection('products').doc(productId).update({
      'avgRating': double.parse(avg.toStringAsFixed(1)),
    });
  }

  /// Get low stock products
  Future<List<ProductModel>> getLowStockProducts({int threshold = 5}) async {
    final snapshot = await _db
        .collection('products')
        .where('stock', isLessThanOrEqualTo: threshold)
        .where('available', isEqualTo: true)
        .get();
    return snapshot.docs
        .map((doc) => ProductModel.fromJson(doc.data(), doc.id))
        .toList();
  }

  // ============================================================
  // ORDERS
  // ============================================================

  /// Stream all orders (for admin)
  Stream<List<OrderModel>> streamAllOrders() {
    return _db
        .collection('orders')
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => OrderModel.fromJson(doc.data(), doc.id))
            .toList());
  }

  /// Stream orders for a specific user
  Stream<List<OrderModel>> streamUserOrders(String userId) {
    return _db
        .collection('orders')
        .where('userId', isEqualTo: userId)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => OrderModel.fromJson(doc.data(), doc.id))
            .toList());
  }

  /// Stream a single order (for tracking)
  Stream<OrderModel?> streamOrder(String orderId) {
    return _db.collection('orders').doc(orderId).snapshots().map((doc) {
      if (!doc.exists) return null;
      return OrderModel.fromJson(doc.data()!, doc.id);
    });
  }

  /// Create a new order
  Future<String> createOrder(OrderModel order) async {
    final docRef = await _db.collection('orders').add(order.toJson());
    
    // Update sold counts for each item
    for (var item in order.items) {
      await _db.collection('products').doc(item.productId).update({
        'soldCount': FieldValue.increment(item.quantity),
        'stock': FieldValue.increment(-item.quantity),
      });
    }
    
    return docRef.id;
  }

  /// Update order status
  Future<void> updateOrderStatus(String orderId, String status,
      {String? cancelReason}) async {
    final data = <String, dynamic>{
      'status': status,
      'statusTimestamps.$status': Timestamp.now(),
    };
    if (cancelReason != null) {
      data['cancelReason'] = cancelReason;
    }
    await _db.collection('orders').doc(orderId).update(data);
  }

  /// Get orders by date range
  Future<List<OrderModel>> getOrdersByDateRange(
      DateTime start, DateTime end) async {
    final snapshot = await _db
        .collection('orders')
        .where('createdAt',
            isGreaterThanOrEqualTo: Timestamp.fromDate(start))
        .where('createdAt', isLessThanOrEqualTo: Timestamp.fromDate(end))
        .orderBy('createdAt', descending: true)
        .get();
    return snapshot.docs
        .map((doc) => OrderModel.fromJson(doc.data(), doc.id))
        .toList();
  }

  /// Get today's orders count
  Future<int> getTodaysOrdersCount() async {
    final now = DateTime.now();
    final startOfDay = DateTime(now.year, now.month, now.day);
    final snapshot = await _db
        .collection('orders')
        .where('createdAt',
            isGreaterThanOrEqualTo: Timestamp.fromDate(startOfDay))
        .get();
    return snapshot.docs.length;
  }

  /// Get total revenue for a date range
  Future<double> getRevenue(DateTime start, DateTime end) async {
    final orders = await getOrdersByDateRange(start, end);
    double total = 0;
    for (var order in orders) {
      if (order.status != 'Cancelled') {
        total += order.totalAmount;
      }
    }
    return total;
  }

  /// Get pending orders count
  Future<int> getPendingOrdersCount() async {
    final snapshot = await _db
        .collection('orders')
        .where('status', isEqualTo: 'Pending')
        .get();
    return snapshot.docs.length;
  }

  // ============================================================
  // USERS
  // ============================================================

  /// Get or create user document
  Future<UserModel> getOrCreateUser(String uid, String email,
      {String name = ''}) async {
    final doc = await _db.collection('users').doc(uid).get();
    if (doc.exists) {
      return UserModel.fromJson(doc.data()!, doc.id);
    }
    final user = UserModel(id: uid, email: email, name: name);
    await _db.collection('users').doc(uid).set(user.toJson());
    return user;
  }

  /// Get user by ID
  Future<UserModel?> getUser(String uid) async {
    final doc = await _db.collection('users').doc(uid).get();
    if (!doc.exists) return null;
    return UserModel.fromJson(doc.data()!, doc.id);
  }

  /// Update user data
  Future<void> updateUser(String uid, Map<String, dynamic> data) async {
    await _db.collection('users').doc(uid).update(data);
  }

  /// Toggle wishlist item
  Future<void> toggleWishlist(String uid, String productId) async {
    final doc = await _db.collection('users').doc(uid).get();
    if (!doc.exists) return;

    final wishlist = List<String>.from(doc.data()?['wishlist'] ?? []);
    if (wishlist.contains(productId)) {
      wishlist.remove(productId);
    } else {
      wishlist.add(productId);
    }

    await _db.collection('users').doc(uid).update({'wishlist': wishlist});
  }

  /// Get all users (for admin)
  Future<List<UserModel>> getAllUsers() async {
    final snapshot = await _db.collection('users').get();
    return snapshot.docs
        .map((doc) => UserModel.fromJson(doc.data(), doc.id))
        .toList();
  }

  /// Stream user document
  Stream<UserModel?> streamUser(String uid) {
    return _db.collection('users').doc(uid).snapshots().map((doc) {
      if (!doc.exists) return null;
      return UserModel.fromJson(doc.data()!, doc.id);
    });
  }

  // ============================================================
  // REVIEWS
  // ============================================================

  /// Get visible reviews for a product
  Future<List<ReviewModel>> getProductReviews(String productId) async {
    final snapshot = await _db
        .collection('reviews')
        .where('productId', isEqualTo: productId)
        .where('visible', isEqualTo: true)
        .orderBy('createdAt', descending: true)
        .get();
    return snapshot.docs
        .map((doc) => ReviewModel.fromJson(doc.data(), doc.id))
        .toList();
  }

  /// Get all reviews (for admin)
  Stream<List<ReviewModel>> streamAllReviews() {
    return _db
        .collection('reviews')
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => ReviewModel.fromJson(doc.data(), doc.id))
            .toList());
  }

  /// Add a review
  Future<String> addReview(ReviewModel review) async {
    final docRef = await _db.collection('reviews').add(review.toJson());
    return docRef.id;
  }

  /// Toggle review visibility
  Future<void> toggleReviewVisibility(String reviewId, bool visible) async {
    await _db.collection('reviews').doc(reviewId).update({'visible': visible});
  }

  // ============================================================
  // ENQUIRIES
  // ============================================================

  /// Stream all enquiries (for admin)
  Stream<List<EnquiryModel>> streamEnquiries() {
    return _db
        .collection('enquiries')
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => EnquiryModel.fromJson(doc.data(), doc.id))
            .toList());
  }

  /// Submit an enquiry
  Future<String> submitEnquiry(EnquiryModel enquiry) async {
    final docRef = await _db.collection('enquiries').add(enquiry.toJson());
    return docRef.id;
  }

  /// Mark enquiry as read
  Future<void> markEnquiryRead(String id) async {
    await _db.collection('enquiries').doc(id).update({'read': true});
  }

  /// Get unread enquiries count
  Future<int> getUnreadEnquiriesCount() async {
    final snapshot = await _db
        .collection('enquiries')
        .where('read', isEqualTo: false)
        .get();
    return snapshot.docs.length;
  }

  // ============================================================
  // PROMOTIONS
  // ============================================================

  /// Get active promotions
  Future<List<PromotionModel>> getActivePromotions() async {
    final snapshot = await _db
        .collection('promotions')
        .where('active', isEqualTo: true)
        .get();
    return snapshot.docs
        .map((doc) => PromotionModel.fromJson(doc.data(), doc.id))
        .where((p) => p.isRunning)
        .toList();
  }

  /// Stream all promotions (for admin)
  Stream<List<PromotionModel>> streamPromotions() {
    return _db
        .collection('promotions')
        .orderBy('startDate', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => PromotionModel.fromJson(doc.data(), doc.id))
            .toList());
  }

  /// Add a promotion
  Future<String> addPromotion(PromotionModel promo) async {
    final docRef = await _db.collection('promotions').add(promo.toJson());
    return docRef.id;
  }

  /// Update a promotion
  Future<void> updatePromotion(String id, Map<String, dynamic> data) async {
    await _db.collection('promotions').doc(id).update(data);
  }

  /// Delete a promotion
  Future<void> deletePromotion(String id) async {
    await _db.collection('promotions').doc(id).delete();
  }

  // ============================================================
  // DISCOUNT CODES
  // ============================================================

  /// Validate a discount code
  Future<Map<String, dynamic>?> validateDiscountCode(String code) async {
    final doc = await _db.collection('discountCodes').doc(code).get();
    if (!doc.exists) return null;

    final data = doc.data()!;
    final active = data['active'] ?? false;
    final expiryDate = (data['expiryDate'] as Timestamp).toDate();
    final usageLimit = data['usageLimit'] ?? 0;
    final usedCount = data['usedCount'] ?? 0;

    if (!active) return null;
    if (DateTime.now().isAfter(expiryDate)) return null;
    if (usedCount >= usageLimit) return null;

    return data;
  }

  /// Increment discount code usage count
  Future<void> useDiscountCode(String code) async {
    await _db.collection('discountCodes').doc(code).update({
      'usedCount': FieldValue.increment(1),
    });
  }

  /// Add a discount code (admin)
  Future<void> addDiscountCode(
      String code, Map<String, dynamic> data) async {
    await _db.collection('discountCodes').doc(code).set(data);
  }

  /// Stream discount codes (admin)
  Stream<QuerySnapshot<Map<String, dynamic>>> streamDiscountCodes() {
    return _db.collection('discountCodes').snapshots();
  }

  // ============================================================
  // DASHBOARD AGGREGATIONS
  // ============================================================

  /// Get sales by category for the dashboard chart
  Future<Map<String, double>> getSalesByCategory() async {
    final orders = await _db
        .collection('orders')
        .where('status', isNotEqualTo: 'Cancelled')
        .get();

    final Map<String, double> salesByCategory = {};

    for (var doc in orders.docs) {
      final items = List<Map<String, dynamic>>.from(doc.data()['items'] ?? []);
      for (var item in items) {
        final productId = item['productId'] ?? '';
        if (productId.isNotEmpty) {
          final productDoc =
              await _db.collection('products').doc(productId).get();
          if (productDoc.exists) {
            final categoryId = productDoc.data()?['categoryId'] ?? 'Other';
            final amount =
                (item['price'] ?? 0).toDouble() * (item['quantity'] ?? 1);
            salesByCategory[categoryId] =
                (salesByCategory[categoryId] ?? 0) + amount;
          }
        }
      }
    }

    return salesByCategory;
  }
}
