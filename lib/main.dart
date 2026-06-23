import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:provider/provider.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'firebase_options.dart';

// Providers
import 'providers/auth_provider.dart';
import 'providers/product_provider.dart';
import 'providers/cart_provider.dart';
import 'providers/order_provider.dart';
import 'providers/settings_provider.dart';

// Theme
import 'core/themes/app_theme.dart';

// Services
import 'services/notification_service.dart';
import 'services/analytics_service.dart';
import 'core/utils/connectivity_service.dart';

// Admin Screens
import 'screens/admin/admin_login_screen.dart';
import 'screens/admin/admin_dashboard_screen.dart';
import 'screens/admin/admin_products_screen.dart';
import 'screens/admin/admin_add_product_screen.dart';
import 'screens/admin/admin_orders_screen.dart';
import 'screens/admin/admin_enquiries_screen.dart';
import 'screens/admin/admin_reviews_screen.dart';
import 'screens/admin/admin_promotions_screen.dart';
import 'screens/admin/admin_inventory_screen.dart';
import 'screens/admin/admin_settings_screen.dart';

// Customer Screens
import 'screens/customer/splash_screen.dart';
import 'screens/customer/home_screen.dart';
import 'screens/customer/category_screen.dart';
import 'screens/customer/product_list_screen.dart';
import 'screens/customer/product_detail_screen.dart';
import 'screens/customer/cart_screen.dart';
import 'screens/customer/checkout_screen.dart';
import 'screens/customer/order_tracking_screen.dart';
import 'screens/customer/order_history_screen.dart';
import 'screens/customer/wishlist_screen.dart';
import 'screens/customer/profile_screen.dart';
import 'screens/customer/search_screen.dart';
import 'screens/customer/about_screen.dart';
import 'screens/customer/contact_screen.dart';
import 'screens/customer/login_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Load environment variables
  await dotenv.load(fileName: '.env');

  // Initialize Firebase
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  // Enable Firestore offline persistence
  FirebaseFirestore.instance.settings = const Settings(
    persistenceEnabled: true,
    cacheSizeBytes: Settings.CACHE_SIZE_UNLIMITED,
  );

  // Initialize notifications
  final notificationService = NotificationService();
  await notificationService.initialize();

  runApp(const SureshHandloomsApp());
}

class SureshHandloomsApp extends StatelessWidget {
  const SureshHandloomsApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        ChangeNotifierProvider(create: (_) => ProductProvider()),
        ChangeNotifierProvider(create: (_) => CartProvider()),
        ChangeNotifierProvider(create: (_) => OrderProvider()),
        ChangeNotifierProvider(create: (_) => SettingsProvider()),
        ChangeNotifierProvider(create: (_) => ConnectivityService()),
      ],
      child: MaterialApp(
        title: 'Suresh Handlooms and Weavers',
        theme: AppTheme.lightTheme,
        debugShowCheckedModeBanner: false,
        navigatorObservers: [AnalyticsService().observer],
        initialRoute: '/',
        onGenerateRoute: _onGenerateRoute,
      ),
    );
  }

  Route<dynamic>? _onGenerateRoute(RouteSettings settings) {
    final uri = Uri.parse(settings.name ?? '/');
    final path = uri.path;

    // Extract arguments if passed
    final args = settings.arguments as Map<String, dynamic>? ?? {};

    switch (path) {
      // Customer routes
      case '/':
        return _fade(const SplashScreen());
      case '/home':
        return _slide(const HomeScreen());
      case '/categories':
        return _slide(const CategoryScreen());
      case '/products':
        return _slide(ProductListScreen(
          categoryId: args['categoryId'],
          categoryName: args['categoryName'],
        ));
      case '/cart':
        return _slide(const CartScreen());
      case '/checkout':
        return _slide(const CheckoutScreen());
      case '/orders':
        return _slide(const OrderHistoryScreen());
      case '/wishlist':
        return _slide(const WishlistScreen());
      case '/profile':
        return _slide(const ProfileScreen());
      case '/search':
        return _slide(const SearchScreen());
      case '/about':
        return _slide(const AboutScreen());
      case '/contact':
        return _slide(const ContactScreen());
      case '/login':
        return _slide(const CustomerLoginScreen());
      case '/customer/login':
        return _slide(const CustomerLoginScreen());

      // Admin routes
      case '/admin/login':
        return _slide(const AdminLoginScreen());
      case '/admin/dashboard':
        return _slide(const AdminDashboardScreen());
      case '/admin/products':
        return _slide(const AdminProductsScreen());
      case '/admin/products/add':
        return _slide(const AdminAddProductScreen());
      case '/admin/orders':
        return _slide(const AdminOrdersScreen());
      case '/admin/enquiries':
        return _slide(const AdminEnquiriesScreen());
      case '/admin/reviews':
        return _slide(const AdminReviewsScreen());
      case '/admin/promotions':
        return _slide(const AdminPromotionsScreen());
      case '/admin/inventory':
        return _slide(const AdminInventoryScreen());
      case '/admin/settings':
        return _slide(const AdminSettingsScreen());

      default:
        // Handle dynamic routes like /product/{id} and /order/{id}
        if (path.startsWith('/product/')) {
          final productId = path.substring('/product/'.length);
          return _slide(ProductDetailScreen(productId: productId));
        }
        if (path.startsWith('/order/')) {
          final orderId = path.substring('/order/'.length);
          return _slide(OrderTrackingScreen(orderId: orderId));
        }
        if (path.startsWith('/admin/products/edit/')) {
          final productId = path.substring('/admin/products/edit/'.length);
          return _slide(AdminAddProductScreen(productId: productId));
        }
        return _slide(const HomeScreen());
    }
  }

  /// Fade transition for splash screen
  static Route<dynamic> _fade(Widget page) {
    return PageRouteBuilder(
      pageBuilder: (_, __, ___) => page,
      transitionsBuilder: (_, animation, __, child) =>
          FadeTransition(opacity: animation, child: child),
      transitionDuration: const Duration(milliseconds: 500),
    );
  }

  /// Slide transition for normal navigation
  static Route<dynamic> _slide(Widget page) {
    return MaterialPageRoute(builder: (_) => page);
  }
}
