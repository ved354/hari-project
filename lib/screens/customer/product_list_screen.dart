import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_strings.dart';
import '../../providers/product_provider.dart';
import '../../providers/auth_provider.dart';
import '../../widgets/product_card.dart';
import '../../widgets/loading_shimmer.dart';

class ProductListScreen extends StatefulWidget {
  final String? categoryId;
  final String? categoryName;
  const ProductListScreen({super.key, this.categoryId, this.categoryName});
  @override
  State<ProductListScreen> createState() => _ProductListScreenState();
}

class _ProductListScreenState extends State<ProductListScreen> {
  String _sortBy = 'newest';

  @override
  void initState() {
    super.initState();
    final provider = context.read<ProductProvider>();
    if (widget.categoryId != null) {
      provider.loadProductsByCategory(widget.categoryId!);
    } else {
      provider.applyFilters(sortBy: _sortBy);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.categoryName ?? 'Products'),
        actions: [
          PopupMenuButton<String>(
            icon: const Icon(Icons.sort),
            onSelected: (v) {
              setState(() => _sortBy = v);
              context.read<ProductProvider>().applyFilters(categoryId: widget.categoryId, sortBy: v);
            },
            itemBuilder: (_) => const [
              PopupMenuItem(value: 'newest', child: Text('Newest')),
              PopupMenuItem(value: 'popular', child: Text('Popular')),
              PopupMenuItem(value: 'price_asc', child: Text('Price: Low to High')),
              PopupMenuItem(value: 'price_desc', child: Text('Price: High to Low')),
            ],
          ),
          IconButton(icon: const Icon(Icons.filter_alt_outlined), onPressed: _showFilterSheet),
        ],
      ),
      body: Consumer<ProductProvider>(
        builder: (context, provider, _) {
          if (provider.isLoading) return const Padding(padding: EdgeInsets.all(16), child: LoadingShimmer(isGrid: true, itemCount: 6));
          final products = provider.filteredProducts;
          if (products.isEmpty) {
            return Center(child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
              const Icon(Icons.search_off, size: 64, color: AppColors.textLight),
              const SizedBox(height: 16),
              const Text('No products found', style: TextStyle(fontSize: 16, color: AppColors.textSecondary)),
              const SizedBox(height: 16),
              OutlinedButton(onPressed: () { provider.clearFilters(); Navigator.pop(context); }, child: const Text('Clear Filters')),
            ]));
          }
          return GridView.builder(
            padding: const EdgeInsets.all(12),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 2, childAspectRatio: 0.60, crossAxisSpacing: 8, mainAxisSpacing: 8),
            itemCount: products.length,
            itemBuilder: (context, index) {
              final product = products[index];
              return Consumer<AuthProvider>(
                builder: (context, auth, _) => ProductCard(
                  product: product,
                  isWishlisted: auth.isInWishlist(product.id),
                  onTap: () => Navigator.pushNamed(context, '/product/${product.id}'),
                  onWishlistTap: () => auth.toggleWishlist(product.id),
                ),
              );
            },
          );
        },
      ),
    );
  }

  void _showFilterSheet() {
    String? colour, occasion, fabric;
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setFilterState) => DraggableScrollableSheet(
          initialChildSize: 0.6, maxChildSize: 0.9, expand: false,
          builder: (_, scrollCtrl) => SingleChildScrollView(
            controller: scrollCtrl,
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(child: Container(width: 40, height: 4, decoration: BoxDecoration(color: AppColors.divider, borderRadius: BorderRadius.circular(2)))),
                const SizedBox(height: 16),
                const Text('Filters', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                const SizedBox(height: 16),
                const Text('Colour', style: TextStyle(fontWeight: FontWeight.w600)),
                const SizedBox(height: 8),
                Wrap(spacing: 8, runSpacing: 8, children: AppStrings.colours.map((c) => ChoiceChip(
                  label: Text(c), selected: colour == c,
                  onSelected: (v) => setFilterState(() => colour = v ? c : null),
                )).toList()),
                const SizedBox(height: 16),
                const Text('Occasion', style: TextStyle(fontWeight: FontWeight.w600)),
                const SizedBox(height: 8),
                Wrap(spacing: 8, runSpacing: 8, children: AppStrings.occasions.map((o) => ChoiceChip(
                  label: Text(o), selected: occasion == o,
                  onSelected: (v) => setFilterState(() => occasion = v ? o : null),
                )).toList()),
                const SizedBox(height: 16),
                const Text('Fabric', style: TextStyle(fontWeight: FontWeight.w600)),
                const SizedBox(height: 8),
                Wrap(spacing: 8, runSpacing: 8, children: AppStrings.fabrics.take(10).map((f) => ChoiceChip(
                  label: Text(f), selected: fabric == f,
                  onSelected: (v) => setFilterState(() => fabric = v ? f : null),
                )).toList()),
                const SizedBox(height: 24),
                Row(children: [
                  Expanded(child: OutlinedButton(
                    onPressed: () { context.read<ProductProvider>().clearFilters(); Navigator.pop(ctx); },
                    child: const Text('Clear'),
                  )),
                  const SizedBox(width: 12),
                  Expanded(child: ElevatedButton(
                    onPressed: () {
                      context.read<ProductProvider>().applyFilters(
                        categoryId: widget.categoryId, colour: colour, occasion: occasion, fabric: fabric, sortBy: _sortBy,
                      );
                      Navigator.pop(ctx);
                    },
                    child: const Text('Apply'),
                  )),
                ]),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
