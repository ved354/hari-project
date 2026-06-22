import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_colors.dart';
import '../../providers/auth_provider.dart';
import '../../providers/product_provider.dart';
import '../../models/product_model.dart';
import '../../widgets/product_card.dart';

class WishlistScreen extends StatelessWidget {
  const WishlistScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Wishlist')),
      body: Consumer<AuthProvider>(
        builder: (context, auth, _) {
          final wishlistIds = auth.userModel?.wishlist ?? [];
          if (wishlistIds.isEmpty) {
            return Center(child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
              const Icon(Icons.favorite_border, size: 80, color: AppColors.textLight),
              const SizedBox(height: 16),
              const Text('Your wishlist is empty', style: TextStyle(fontSize: 18, color: AppColors.textSecondary)),
            ]));
          }
          return FutureBuilder<List<ProductModel>>(
            future: _loadWishlistProducts(context, wishlistIds),
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator());
              }
              final products = snapshot.data ?? [];
              return GridView.builder(
                padding: const EdgeInsets.all(12),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 2, childAspectRatio: 0.60, crossAxisSpacing: 8, mainAxisSpacing: 8),
                itemCount: products.length,
                itemBuilder: (context, index) {
                  final product = products[index];
                  return ProductCard(
                    product: product,
                    isWishlisted: true,
                    onTap: () => Navigator.pushNamed(context, '/product/${product.id}'),
                    onWishlistTap: () => auth.toggleWishlist(product.id),
                  );
                },
              );
            },
          );
        },
      ),
    );
  }

  Future<List<ProductModel>> _loadWishlistProducts(BuildContext context, List<String> ids) async {
    final provider = context.read<ProductProvider>();
    final products = <ProductModel>[];
    for (final id in ids) {
      final product = await provider.getProduct(id);
      if (product != null) products.add(product);
    }
    return products;
  }
}
