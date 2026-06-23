import 'dart:convert';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/product_model.dart';
import '../models/order_model.dart';
import '../models/user_model.dart';
import '../models/category_model.dart';
import '../models/review_model.dart';
import '../models/enquiry_model.dart';
import '../models/promotion_model.dart';
import '../providers/cart_provider.dart';

class FirestoreService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  // ============================================================
  // SETTINGS
  // ============================================================

  Future<Map<String, dynamic>> getSettings() async {
    final doc = await _db.collection('settings').doc('general').get();
    return doc.data() ?? {};
  }

  Stream<Map<String, dynamic>> streamSettings() {
    return _db
        .collection('settings')
        .doc('general')
        .snapshots()
        .map((doc) => doc.data() ?? {});
  }

  Future<void> updateSettings(Map<String, dynamic> data) async {
    await _db
        .collection('settings')
        .doc('general')
        .set(data, SetOptions(merge: true));
  }

  /// Read admin email from Firestore settings (never hardcode in Dart)
  Future<String> getAdminEmail() async {
    final settings = await getSettings();
    return settings['adminEmail'] ?? 'admin@sureshhandlooms.com';
  }

  // ============================================================
  // CATEGORIES
  // ============================================================

  Future<List<CategoryModel>> getCategories() async {
    final snapshot =
        await _db.collection('categories').orderBy('order').get();
    return snapshot.docs
        .map((doc) => CategoryModel.fromJson(doc.data(), doc.id))
        .toList();
  }

  Stream<List<CategoryModel>> streamCategories() {
    return _db
        .collection('categories')
        .orderBy('order')
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => CategoryModel.fromJson(doc.data(), doc.id))
            .toList());
  }

  Future<String> addCategory(CategoryModel category) async {
    final docRef = await _db.collection('categories').add(category.toJson());
    return docRef.id;
  }

  Future<void> updateCategory(String id, Map<String, dynamic> data) async {
    await _db.collection('categories').doc(id).update(data);
  }

  Future<void> deleteCategory(String id) async {
    await _db.collection('categories').doc(id).delete();
  }

  // ============================================================
  // PRODUCTS  (all customer queries filter deleted=false)
  // ============================================================

  Future<List<ProductModel>> getProducts({bool includeDeleted = false}) async {
    Query<Map<String, dynamic>> query = _db
        .collection('products')
        .orderBy('createdAt', descending: true);
    if (!includeDeleted) {
      query = query.where('deleted', isEqualTo: false);
    }
    final snapshot = await query.limit(20).get();
    return snapshot.docs
        .map((doc) => ProductModel.fromJson(doc.data(), doc.id))
        .toList();
  }

  Stream<List<ProductModel>> streamProducts({bool includeDeleted = false}) {
    Query<Map<String, dynamic>> query = _db
        .collection('products')
        .orderBy('createdAt', descending: true);
    if (!includeDeleted) {
      query = query.where('deleted', isEqualTo: false);
    }
    return query.limit(20).snapshots().map((snapshot) => snapshot.docs
        .map((doc) => ProductModel.fromJson(doc.data(), doc.id))
        .toList());
  }

  Future<List<ProductModel>> getProductsByCategory(String categoryId) async {
    final snapshot = await _db
        .collection('products')
        .where('categoryId', isEqualTo: categoryId)
        .where('available', isEqualTo: true)
        .where('deleted', isEqualTo: false)
        .orderBy('createdAt', descending: true)
        .limit(20)
        .get();
    return snapshot.docs
        .map((doc) => ProductModel.fromJson(doc.data(), doc.id))
        .toList();
  }

  Future<List<ProductModel>> getNewArrivals({int limit = 8}) async {
    final snapshot = await _db
        .collection('products')
        .where('available', isEqualTo: true)
        .where('deleted', isEqualTo: false)
        .orderBy('createdAt', descending: true)
        .limit(limit)
        .get();
    return snapshot.docs
        .map((doc) => ProductModel.fromJson(doc.data(), doc.id))
        .toList();
  }

  Future<List<ProductModel>> getBestsellers({int limit = 8}) async {
    final snapshot = await _db
        .collection('products')
        .where('available', isEqualTo: true)
        .where('deleted', isEqualTo: false)
        .orderBy('soldCount', descending: true)
        .limit(limit)
        .get();
    return snapshot.docs
        .map((doc) => ProductModel.fromJson(doc.data(), doc.id))
        .toList();
  }

  Future<List<ProductModel>> searchProducts(String query) async {
    final lowerQuery = query.toLowerCase();
    final snapshot = await _db
        .collection('products')
        .where('available', isEqualTo: true)
        .where('deleted', isEqualTo: false)
        .orderBy('name')
        .startAt([lowerQuery])
        .endAt(['$lowerQuery\uf8ff'])
        .limit(20)
        .get();
    return snapshot.docs
        .map((doc) => ProductModel.fromJson(doc.data(), doc.id))
        .toList();
  }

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
    Query<Map<String, dynamic>> query = _db
        .collection('products')
        .where('available', isEqualTo: true)
        .where('deleted', isEqualTo: false);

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

    final snapshot = await query.limit(20).get();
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

  Future<ProductModel?> getProduct(String id) async {
    final doc = await _db.collection('products').doc(id).get();
    if (!doc.exists) return null;
    return ProductModel.fromJson(doc.data()!, doc.id);
  }

  Stream<ProductModel?> streamProduct(String id) {
    return _db.collection('products').doc(id).snapshots().map((doc) {
      if (!doc.exists) return null;
      return ProductModel.fromJson(doc.data()!, doc.id);
    });
  }

  Future<String> addProduct(ProductModel product) async {
    final data = product.toJson();
    data['deleted'] = false;
    final docRef = await _db.collection('products').add(data);
    return docRef.id;
  }

  Future<void> updateProduct(String id, Map<String, dynamic> data) async {
    await _db.collection('products').doc(id).update(data);
  }

  /// SOFT DELETE — hides from customers, restorable
  Future<void> softDeleteProduct(String id) async {
    await _db.collection('products').doc(id).update({
      'deleted': true,
      'deletedAt': Timestamp.now(),
      'available': false,
    });
  }

  /// RESTORE soft-deleted product
  /// Alias kept for backward compatibility — calls softDelete internally
  Future<void> deleteProduct(String id) => softDeleteProduct(id);

  Future<void> restoreProduct(String id) async {
    await _db.collection('products').doc(id).update({
      'deleted': false,
      'deletedAt': null,
      'available': true,
    });
  }

  Future<void> incrementProductViews(String productId) async {
    await _db.collection('products').doc(productId).update({
      'views': FieldValue.increment(1),
    });
  }

  Future<void> updateProductRating(String productId) async {
    final reviews = await _db
        .collection('reviews')
        .where('productId', isEqualTo: productId)
        .where('visible', isEqualTo: true)
        .get();

    if (reviews.docs.isEmpty) {
      await _db
          .collection('products')
          .doc(productId)
          .update({'avgRating': 0.0});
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

  Future<List<ProductModel>> getLowStockProducts({int threshold = 5}) async {
    final snapshot = await _db
        .collection('products')
        .where('stock', isLessThanOrEqualTo: threshold)
        .where('available', isEqualTo: true)
        .where('deleted', isEqualTo: false)
        .get();
    return snapshot.docs
        .map((doc) => ProductModel.fromJson(doc.data(), doc.id))
        .toList();
  }

  // ============================================================
  // ORDERS  (never delete orders — permanent records)
  // ============================================================

  Stream<List<OrderModel>> streamAllOrders() {
    return _db
        .collection('orders')
        .orderBy('createdAt', descending: true)
        .limit(50)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => OrderModel.fromJson(doc.data(), doc.id))
            .toList());
  }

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

  Stream<OrderModel?> streamOrder(String orderId) {
    return _db.collection('orders').doc(orderId).snapshots().map((doc) {
      if (!doc.exists) return null;
      return OrderModel.fromJson(doc.data()!, doc.id);
    });
  }

  /// Legacy direct create (without stock transaction)
  Future<String> createOrder(OrderModel order) async {
    final docRef = await _db.collection('orders').add(order.toJson());
    return docRef.id;
  }

  /// SAFE ORDER CREATION — Firestore transaction checks stock before placing order.
  /// Throws Exception with user-friendly message if any item is out of stock.
  Future<String> orderWithStockCheck(
    Map<String, dynamic> orderData,
    List<CartItem> cartItems,
  ) async {
    late String orderId;

    await _db.runTransaction((transaction) async {
      // 1. Read all product docs FIRST (reads before writes in transaction)
      final productRefs = cartItems
          .map((item) => _db.collection('products').doc(item.product.id))
          .toList();
      final productSnaps =
          await Future.wait(productRefs.map((ref) => transaction.get(ref)));

      // 2. Check stock for each item
      for (int i = 0; i < cartItems.length; i++) {
        final item = cartItems[i];
        final snap = productSnaps[i];
        final currentStock = snap.data()?['stock'] ?? 0;
        final isDeleted = snap.data()?['deleted'] ?? false;

        if (isDeleted || !snap.exists) {
          throw Exception(
              '${item.product.name} is no longer available. Please remove it from your cart.');
        }
        if (currentStock < item.quantity) {
          if (currentStock == 0) {
            throw Exception(
                'Sorry, ${item.product.name} is out of stock. Please remove it from your cart.');
          } else {
            throw Exception(
                'Sorry, only $currentStock unit(s) of ${item.product.name} are available.');
          }
        }
      }

      // 3. All checks passed — decrement stock
      for (int i = 0; i < cartItems.length; i++) {
        final item = cartItems[i];
        final newStock =
            (productSnaps[i].data()?['stock'] ?? 0) - item.quantity;
        transaction.update(productRefs[i], {
          'stock': newStock,
          'soldCount': FieldValue.increment(item.quantity),
          'available': newStock > 0,
        });
      }

      // 4. Create order document
      final orderRef = _db.collection('orders').doc();
      orderId = orderRef.id;
      transaction.set(orderRef, {...orderData, 'id': orderId});
    });

    return orderId;
  }

  Future<void> updateOrderStatus(String orderId, String status,
      {String? cancelReason}) async {
    final data = <String, dynamic>{
      'status': status,
      'statusTimestamps.$status': Timestamp.now(),
    };
    if (cancelReason != null) data['cancelReason'] = cancelReason;
    await _db.collection('orders').doc(orderId).update(data);
  }

  /// Admin: confirm UPI payment received → status becomes 'Pending'
  Future<void> confirmPayment(String orderId) async {
    await _db.collection('orders').doc(orderId).update({
      'status': 'Pending',
      'paymentConfirmedAt': Timestamp.now(),
      'statusTimestamps.Pending': Timestamp.now(),
    });
  }

  /// Admin: reject/cancel due to payment not received
  Future<void> rejectPayment(String orderId, String reason) async {
    await _db.collection('orders').doc(orderId).update({
      'status': 'Cancelled',
      'cancelReason': reason,
      'statusTimestamps.Cancelled': Timestamp.now(),
    });
  }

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

  Future<double> getRevenue(DateTime start, DateTime end) async {
    final orders = await getOrdersByDateRange(start, end);
    double total = 0;
    for (var order in orders) {
      if (order.status != 'Cancelled' &&
          order.status != 'payment_pending_verification') {
        total += order.totalAmount;
      }
    }
    return total;
  }

  Future<int> getPendingOrdersCount() async {
    final snapshot = await _db
        .collection('orders')
        .where('status', isEqualTo: 'Pending')
        .get();
    return snapshot.docs.length;
  }

  Future<int> getVerifyPaymentCount() async {
    final snapshot = await _db
        .collection('orders')
        .where('status', isEqualTo: 'payment_pending_verification')
        .get();
    return snapshot.docs.length;
  }

  // ============================================================
  // USERS
  // ============================================================

  Future<UserModel> getOrCreateUser(String uid, String email,
      {String name = ''}) async {
    final doc = await _db.collection('users').doc(uid).get();
    if (doc.exists) return UserModel.fromJson(doc.data()!, doc.id);
    final user = UserModel(id: uid, email: email, name: name);
    await _db.collection('users').doc(uid).set(user.toJson());
    return user;
  }

  Future<UserModel?> getUser(String uid) async {
    final doc = await _db.collection('users').doc(uid).get();
    if (!doc.exists) return null;
    return UserModel.fromJson(doc.data()!, doc.id);
  }

  Future<void> updateUser(String uid, Map<String, dynamic> data) async {
    await _db.collection('users').doc(uid).update(data);
  }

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

  Future<List<UserModel>> getAllUsers() async {
    final snapshot = await _db.collection('users').get();
    return snapshot.docs
        .map((doc) => UserModel.fromJson(doc.data(), doc.id))
        .toList();
  }

  Stream<UserModel?> streamUser(String uid) {
    return _db.collection('users').doc(uid).snapshots().map((doc) {
      if (!doc.exists) return null;
      return UserModel.fromJson(doc.data()!, doc.id);
    });
  }

  // ============================================================
  // REVIEWS
  // ============================================================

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

  Stream<List<ReviewModel>> streamAllReviews() {
    return _db
        .collection('reviews')
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => ReviewModel.fromJson(doc.data(), doc.id))
            .toList());
  }

  Future<String> addReview(ReviewModel review) async {
    final docRef = await _db.collection('reviews').add(review.toJson());
    return docRef.id;
  }

  Future<void> toggleReviewVisibility(String reviewId, bool visible) async {
    await _db
        .collection('reviews')
        .doc(reviewId)
        .update({'visible': visible});
  }

  // ============================================================
  // ENQUIRIES
  // ============================================================

  Stream<List<EnquiryModel>> streamEnquiries() {
    return _db
        .collection('enquiries')
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => EnquiryModel.fromJson(doc.data(), doc.id))
            .toList());
  }

  Future<String> submitEnquiry(EnquiryModel enquiry) async {
    final docRef = await _db.collection('enquiries').add(enquiry.toJson());
    return docRef.id;
  }

  Future<void> markEnquiryRead(String id) async {
    await _db.collection('enquiries').doc(id).update({'read': true});
  }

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

  Stream<List<PromotionModel>> streamPromotions() {
    return _db
        .collection('promotions')
        .orderBy('startDate', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => PromotionModel.fromJson(doc.data(), doc.id))
            .toList());
  }

  Future<String> addPromotion(PromotionModel promo) async {
    final docRef = await _db.collection('promotions').add(promo.toJson());
    return docRef.id;
  }

  Future<void> updatePromotion(String id, Map<String, dynamic> data) async {
    await _db.collection('promotions').doc(id).update(data);
  }

  Future<void> deletePromotion(String id) async {
    await _db.collection('promotions').doc(id).delete();
  }

  // ============================================================
  // DISCOUNT CODES
  // ============================================================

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

  Future<void> useDiscountCode(String code) async {
    await _db.collection('discountCodes').doc(code).update({
      'usedCount': FieldValue.increment(1),
    });
  }

  Future<void> addDiscountCode(String code, Map<String, dynamic> data) async {
    await _db.collection('discountCodes').doc(code).set(data);
  }

  Stream<QuerySnapshot<Map<String, dynamic>>> streamDiscountCodes() {
    return _db.collection('discountCodes').snapshots();
  }

  // ============================================================
  // DASHBOARD AGGREGATIONS
  // ============================================================

  Future<Map<String, double>> getSalesByCategory() async {
    final orders = await _db
        .collection('orders')
        .where('status', isNotEqualTo: 'Cancelled')
        .limit(100)
        .get();

    final Map<String, double> salesByCategory = {};

    for (var doc in orders.docs) {
      final status = doc.data()['status'] ?? '';
      if (status == 'payment_pending_verification') continue;

      final items =
          List<Map<String, dynamic>>.from(doc.data()['items'] ?? []);
      for (var item in items) {
        final productId = item['productId'] ?? '';
        if (productId.isNotEmpty) {
          final productDoc =
              await _db.collection('products').doc(productId).get();
          if (productDoc.exists) {
            final categoryId =
                productDoc.data()?['categoryId'] ?? 'Other';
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

  // ============================================================
  // BACKUP EXPORT
  // ============================================================

  /// Exports all products and orders as a JSON string for admin backup.
  Future<String> exportAllDataAsJson() async {
    final productsSnap =
        await _db.collection('products').get();
    final ordersSnap =
        await _db.collection('orders').get();

    final data = {
      'exportedAt': DateTime.now().toIso8601String(),
      'products': productsSnap.docs
          .map((doc) => {'id': doc.id, ...doc.data()})
          .toList(),
      'orders': ordersSnap.docs
          .map((doc) => {'id': doc.id, ...doc.data()})
          .toList(),
    };

    return jsonEncode(data);
  }
}
