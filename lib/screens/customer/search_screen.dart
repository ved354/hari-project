import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_colors.dart';
import '../../providers/product_provider.dart';
import '../../providers/auth_provider.dart';
import '../../models/product_model.dart';
import '../../widgets/product_card.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});
  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final _searchCtrl = TextEditingController();
  List<ProductModel> _results = [];
  bool _isSearching = false;

  @override
  void dispose() { _searchCtrl.dispose(); super.dispose(); }

  Future<void> _search(String query) async {
    if (query.length < 2) { setState(() => _results = []); return; }
    setState(() => _isSearching = true);
    final results = await context.read<ProductProvider>().searchProducts(query);
    if (mounted) setState(() { _results = results; _isSearching = false; });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: TextField(
          controller: _searchCtrl,
          autofocus: true,
          style: const TextStyle(color: Colors.white),
          decoration: const InputDecoration(
            hintText: 'Search sarees, dresses...',
            hintStyle: TextStyle(color: Colors.white54),
            border: InputBorder.none,
          ),
          onChanged: _search,
        ),
        actions: [
          if (_searchCtrl.text.isNotEmpty)
            IconButton(icon: const Icon(Icons.close), onPressed: () { _searchCtrl.clear(); setState(() => _results = []); }),
        ],
      ),
      body: _isSearching
          ? const Center(child: CircularProgressIndicator())
          : _results.isEmpty
              ? Center(child: Text(_searchCtrl.text.isEmpty ? 'Search for sarees and dresses' : 'No results found', style: const TextStyle(color: AppColors.textLight)))
              : GridView.builder(
                  padding: const EdgeInsets.all(12),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 2, childAspectRatio: 0.60, crossAxisSpacing: 8, mainAxisSpacing: 8),
                  itemCount: _results.length,
                  itemBuilder: (context, index) {
                    final product = _results[index];
                    return Consumer<AuthProvider>(
                      builder: (context, auth, _) => ProductCard(
                        product: product,
                        isWishlisted: auth.isInWishlist(product.id),
                        onTap: () => Navigator.pushNamed(context, '/product/${product.id}'),
                        onWishlistTap: () => auth.toggleWishlist(product.id),
                      ),
                    );
                  },
                ),
    );
  }
}
