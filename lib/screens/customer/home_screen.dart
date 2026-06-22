import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_colors.dart';
import '../../providers/product_provider.dart';
import '../../providers/settings_provider.dart';
import '../../providers/auth_provider.dart';
import '../../providers/cart_provider.dart';
import '../../models/promotion_model.dart';
import '../../services/firestore_service.dart';
import '../../widgets/product_card.dart';
import '../../widgets/category_card.dart';
import '../../widgets/banner_slider.dart';
import '../../widgets/whatsapp_fab.dart';
import '../../widgets/loading_shimmer.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _currentIndex = 0;
  List<PromotionModel> _promotions = [];

  @override
  void initState() {
    super.initState();
    final productProvider = context.read<ProductProvider>();
    productProvider.initialize();
    context.read<SettingsProvider>().streamSettings();
    _loadPromotions();
  }

  Future<void> _loadPromotions() async {
    final promos = await FirestoreService().getActivePromotions();
    if (mounted) setState(() => _promotions = promos);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Suresh Handlooms'),
        actions: [
          IconButton(icon: const Icon(Icons.search), onPressed: () => Navigator.pushNamed(context, '/search')),
          Stack(
            children: [
              IconButton(icon: const Icon(Icons.shopping_cart_outlined), onPressed: () => Navigator.pushNamed(context, '/cart')),
              Consumer<CartProvider>(
                builder: (context, cart, _) {
                  if (cart.itemCount == 0) return const SizedBox.shrink();
                  return Positioned(
                    right: 4, top: 4,
                    child: Container(
                      padding: const EdgeInsets.all(4),
                      decoration: const BoxDecoration(color: AppColors.gold, shape: BoxShape.circle),
                      child: Text('${cart.itemCount}', style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold)),
                    ),
                  );
                },
              ),
            ],
          ),
        ],
      ),
      body: IndexedStack(
        index: _currentIndex,
        children: [
          _buildHomePage(),
          _buildCategoriesPage(),
          _buildWishlistPlaceholder(),
          _buildOrdersPlaceholder(),
          _buildProfilePlaceholder(),
        ],
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: (i) {
          if (i == 2) { Navigator.pushNamed(context, '/wishlist'); return; }
          if (i == 3) { Navigator.pushNamed(context, '/orders'); return; }
          if (i == 4) { Navigator.pushNamed(context, '/profile'); return; }
          setState(() => _currentIndex = i);
        },
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Home'),
          BottomNavigationBarItem(icon: Icon(Icons.category), label: 'Categories'),
          BottomNavigationBarItem(icon: Icon(Icons.favorite), label: 'Wishlist'),
          BottomNavigationBarItem(icon: Icon(Icons.receipt_long), label: 'Orders'),
          BottomNavigationBarItem(icon: Icon(Icons.person), label: 'Profile'),
        ],
      ),
      floatingActionButton: Consumer<SettingsProvider>(
        builder: (context, settings, _) => WhatsappFab(whatsappNumber: settings.whatsappNumber),
      ),
    );
  }

  Widget _buildHomePage() {
    return Consumer<ProductProvider>(
      builder: (context, provider, _) {
        if (provider.isLoading) {
          return const SingleChildScrollView(
            child: Column(children: [SizedBox(height: 16), HorizontalShimmer(), SizedBox(height: 24), HorizontalShimmer()]),
          );
        }
        return RefreshIndicator(
          onRefresh: () async {
            await provider.initialize();
            await _loadPromotions();
          },
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 16),
                // Banner
                BannerSlider(promotions: _promotions),
                const SizedBox(height: 24),

                // Categories
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Row(children: [
                    const Text('Collections', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                    const Spacer(),
                    TextButton(onPressed: () => setState(() => _currentIndex = 1), child: const Text('View All')),
                  ]),
                ),
                SizedBox(
                  height: 130,
                  child: ListView.builder(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.symmetric(horizontal: 10),
                    itemCount: provider.categories.length,
                    itemBuilder: (context, index) {
                      final category = provider.categories[index];
                      return CategoryCard(
                        category: category,
                        onTap: () => Navigator.pushNamed(context, '/products', arguments: {'categoryId': category.id, 'categoryName': category.name}),
                      );
                    },
                  ),
                ),
                const SizedBox(height: 24),

                // New Arrivals
                _buildProductSection('New Arrivals', provider.newArrivals),
                const SizedBox(height: 24),

                // Bestsellers
                _buildProductSection('Bestsellers', provider.bestsellers),
                const SizedBox(height: 32),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildProductSection(String title, List products) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Text(title, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
        ),
        const SizedBox(height: 8),
        SizedBox(
          height: 260,
          child: products.isEmpty
              ? const Center(child: Text('Coming soon!'))
              : ListView.builder(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  itemCount: products.length,
                  itemBuilder: (context, index) {
                    final product = products[index];
                    return SizedBox(
                      width: 170,
                      child: Consumer<AuthProvider>(
                        builder: (context, auth, _) => ProductCard(
                          product: product,
                          isWishlisted: auth.isInWishlist(product.id),
                          onTap: () => Navigator.pushNamed(context, '/product/${product.id}'),
                          onWishlistTap: () => auth.toggleWishlist(product.id),
                        ),
                      ),
                    );
                  },
                ),
        ),
      ],
    );
  }

  Widget _buildCategoriesPage() {
    return Consumer<ProductProvider>(
      builder: (context, provider, _) {
        return GridView.builder(
          padding: const EdgeInsets.all(16),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 2, childAspectRatio: 0.85, crossAxisSpacing: 12, mainAxisSpacing: 12),
          itemCount: provider.categories.length,
          itemBuilder: (context, index) {
            final cat = provider.categories[index];
            return CategoryCard(category: cat, onTap: () => Navigator.pushNamed(context, '/products', arguments: {'categoryId': cat.id, 'categoryName': cat.name}));
          },
        );
      },
    );
  }

  Widget _buildWishlistPlaceholder() => const Center(child: Text('Wishlist'));
  Widget _buildOrdersPlaceholder() => const Center(child: Text('Orders'));
  Widget _buildProfilePlaceholder() => const Center(child: Text('Profile'));
}
