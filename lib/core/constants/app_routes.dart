/// Named routes for GoRouter
class AppRoutes {
  AppRoutes._();

  // Customer Routes
  static const String splash = '/';
  static const String home = '/home';
  static const String categories = '/categories';
  static const String productList = '/products';
  static const String productDetail = '/product/:id';
  static const String cart = '/cart';
  static const String checkout = '/checkout';
  static const String orderTracking = '/order/:id';
  static const String orderHistory = '/orders';
  static const String wishlist = '/wishlist';
  static const String profile = '/profile';
  static const String search = '/search';
  static const String about = '/about';
  static const String contact = '/contact';
  static const String login = '/login';
  static const String signup = '/signup';

  // Admin Routes
  static const String adminLogin = '/admin/login';
  static const String adminDashboard = '/admin/dashboard';
  static const String adminProducts = '/admin/products';
  static const String adminAddProduct = '/admin/products/add';
  static const String adminEditProduct = '/admin/products/edit/:id';
  static const String adminOrders = '/admin/orders';
  static const String adminEnquiries = '/admin/enquiries';
  static const String adminReviews = '/admin/reviews';
  static const String adminPromotions = '/admin/promotions';
  static const String adminInventory = '/admin/inventory';
  static const String adminSettings = '/admin/settings';
}
