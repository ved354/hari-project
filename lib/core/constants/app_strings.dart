/// All app-wide string constants
class AppStrings {
  AppStrings._();

  // App
  static const String appName = 'Suresh Handlooms and Weavers';
  static const String appTagline = 'Tradition Woven with Love';

  // Categories — Exactly 7 as specified
  static const List<String> categoryNames = [
    'Silk Sarees',
    'Wedding Collections',
    'Party Wear',
    'Daily Wear',
    'Banarasi Sarees',
    'Kolkata Sarees',
    'Dresses',
  ];

  // Product Tags
  static const List<String> productTags = [
    'New Arrival',
    'Bestseller',
    'On Sale',
  ];

  // Order Statuses
  static const List<String> orderStatuses = [
    'Pending',
    'Packed',
    'Shipped',
    'Delivered',
  ];

  // Fabrics
  static const List<String> fabrics = [
    'Silk',
    'Cotton',
    'Chiffon',
    'Georgette',
    'Crepe',
    'Linen',
    'Organza',
    'Net',
    'Satin',
    'Velvet',
    'Banarasi Silk',
    'Tussar Silk',
    'Kanjivaram Silk',
    'Chanderi',
    'Patola',
  ];

  // Occasions
  static const List<String> occasions = [
    'Wedding',
    'Party',
    'Casual',
    'Festival',
    'Office',
    'Daily Wear',
    'Bridal',
    'Engagement',
    'Reception',
    'Puja',
  ];

  // Colours
  static const List<String> colours = [
    'Red',
    'Maroon',
    'Pink',
    'Orange',
    'Yellow',
    'Gold',
    'Green',
    'Blue',
    'Purple',
    'Black',
    'White',
    'Cream',
    'Beige',
    'Brown',
    'Grey',
    'Multi-colour',
  ];

  // Placeholders
  static const String searchHint = 'Search sarees, dresses...';
  static const String noProducts = 'No products found';
  static const String noOrders = 'No orders yet';
  static const String noReviews = 'No reviews yet';
  static const String emptyCart = 'Your cart is empty';
  static const String emptyWishlist = 'Your wishlist is empty';

  // Admin
  static const String adminTitle = 'Admin Panel';
  static const String adminEmail = 'admin@sureshhandlooms.com';

  // Auth
  static const String loginTitle = 'Welcome Back';
  static const String loginSubtitle = 'Sign in to continue';
  static const String signupTitle = 'Create Account';
  static const String signupSubtitle = 'Join our family';

  // About
  static const String aboutTitle = 'About Us';
  static const String aboutStory =
      'Suresh Handlooms and Weavers is a family-owned business dedicated to bringing you the finest handwoven sarees and traditional Indian wear. With decades of experience in the textile industry, we source directly from master weavers across India to offer you authentic, premium-quality fabrics at fair prices.';

  // Currency
  static const String currency = '₹';

  // UPI
  static const String upiPaymentNote = 'Payment for Suresh Handlooms order';
}
