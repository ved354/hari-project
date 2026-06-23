import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../core/constants/app_colors.dart';
import '../../providers/product_provider.dart';
import '../../services/firestore_service.dart';
import '../../models/product_model.dart';

class AdminProductsScreen extends StatefulWidget {
  const AdminProductsScreen({super.key});
  @override
  State<AdminProductsScreen> createState() => _AdminProductsScreenState();
}

class _AdminProductsScreenState extends State<AdminProductsScreen> {
  String _searchQuery = '';
  bool _showDeleted = false;
  final FirestoreService _fs = FirestoreService();

  @override
  void initState() {
    super.initState();
    context.read<ProductProvider>().loadAllProducts();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Products'),
        actions: [
          // Toggle deleted products view
          IconButton(
            icon: Icon(
              _showDeleted ? Icons.visibility_off : Icons.delete_sweep,
              color: _showDeleted ? AppColors.error : null,
            ),
            tooltip: _showDeleted ? 'Hide Deleted' : 'Show Deleted',
            onPressed: () => setState(() => _showDeleted = !_showDeleted),
          ),
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: () =>
                Navigator.pushNamed(context, '/admin/products/add'),
          ),
        ],
      ),
      body: Column(
        children: [
          // Banner when showing deleted
          if (_showDeleted)
            Container(
              width: double.infinity,
              padding:
                  const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              color: AppColors.error.withOpacity(0.1),
              child: Row(
                children: [
                  const Icon(Icons.delete_sweep,
                      color: AppColors.error, size: 18),
                  const SizedBox(width: 8),
                  const Expanded(
                    child: Text(
                      'Showing deleted products — you can restore them',
                      style: TextStyle(
                          color: AppColors.error, fontSize: 13),
                    ),
                  ),
                  TextButton(
                    onPressed: () =>
                        setState(() => _showDeleted = false),
                    child: const Text('Back',
                        style: TextStyle(color: AppColors.error)),
                  ),
                ],
              ),
            ),

          Padding(
            padding: const EdgeInsets.all(16),
            child: TextField(
              decoration: const InputDecoration(
                hintText: 'Search products...',
                prefixIcon: Icon(Icons.search),
              ),
              onChanged: (v) =>
                  setState(() => _searchQuery = v.toLowerCase()),
            ),
          ),
          Expanded(
            child: Consumer<ProductProvider>(
              builder: (context, provider, _) {
                if (provider.isLoading) {
                  return const Center(child: CircularProgressIndicator());
                }
                var products = provider.products;

                // Filter by deleted/active
                products = _showDeleted
                    ? products
                        .where((p) => p.deleted == true)
                        .toList()
                    : products
                        .where((p) => p.deleted != true)
                        .toList();

                if (_searchQuery.isNotEmpty) {
                  products = products
                      .where((p) =>
                          p.name.toLowerCase().contains(_searchQuery))
                      .toList();
                }

                if (products.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          _showDeleted
                              ? Icons.delete_sweep
                              : Icons.inventory_2_outlined,
                          size: 64,
                          color: AppColors.textLight.withOpacity(0.4),
                        ),
                        const SizedBox(height: 12),
                        Text(
                          _showDeleted
                              ? 'No deleted products'
                              : 'No products found',
                          style: const TextStyle(
                              color: AppColors.textSecondary),
                        ),
                      ],
                    ),
                  );
                }

                return ListView.builder(
                  itemCount: products.length,
                  itemBuilder: (context, index) =>
                      _buildProductTile(products[index], provider),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProductTile(ProductModel product, ProductProvider provider) {
    final isDeleted = product.deleted == true;

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      color: isDeleted ? AppColors.error.withOpacity(0.04) : null,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: isDeleted
            ? BorderSide(color: AppColors.error.withOpacity(0.3))
            : BorderSide.none,
      ),
      child: ListTile(
        leading: ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: SizedBox(
            width: 56,
            height: 56,
            child: product.imageUrls.isNotEmpty
                ? ColorFiltered(
                    colorFilter: isDeleted
                        ? const ColorFilter.mode(
                            Colors.grey, BlendMode.saturation)
                        : const ColorFilter.mode(
                            Colors.transparent, BlendMode.multiply),
                    child: CachedNetworkImage(
                        imageUrl: product.imageUrls.first,
                        fit: BoxFit.cover),
                  )
                : Container(
                    color: AppColors.shimmerBase,
                    child: const Icon(Icons.image, size: 24)),
          ),
        ),
        title: Row(
          children: [
            Expanded(
              child: Text(
                product.name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                    decoration: isDeleted
                        ? TextDecoration.lineThrough
                        : null,
                    color: isDeleted ? AppColors.textLight : null),
              ),
            ),
            if (isDeleted)
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color: AppColors.error,
                  borderRadius: BorderRadius.circular(4),
                ),
                child: const Text('DELETED',
                    style: TextStyle(
                        color: Colors.white,
                        fontSize: 9,
                        fontWeight: FontWeight.bold)),
              ),
          ],
        ),
        subtitle: Text(
          '₹${product.effectivePrice.toStringAsFixed(0)} • Stock: ${product.stock}',
          style: TextStyle(
              color: isDeleted ? AppColors.textLight : null),
        ),
        trailing: isDeleted
            // ── RESTORE button for deleted products ──
            ? ElevatedButton.icon(
                icon: const Icon(Icons.restore, size: 16),
                label: const Text('Restore'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.success,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(
                      horizontal: 12, vertical: 6),
                  minimumSize: Size.zero,
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
                onPressed: () => _restoreProduct(product),
              )
            // ── Normal actions for active products ──
            : Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (product.stock <= 5)
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 6, vertical: 2),
                      decoration: BoxDecoration(
                          color: AppColors.error,
                          borderRadius: BorderRadius.circular(4)),
                      child: const Text('Low',
                          style: TextStyle(
                              color: Colors.white, fontSize: 10)),
                    ),
                  const SizedBox(width: 4),
                  Switch(
                    value: product.available,
                    activeColor: AppColors.primary,
                    onChanged: (val) => provider
                        .updateProduct(product.id, {'available': val}),
                  ),
                  PopupMenuButton<String>(
                    onSelected: (action) {
                      if (action == 'edit') {
                        Navigator.pushNamed(context,
                            '/admin/products/edit/${product.id}');
                      } else if (action == 'delete') {
                        _showSoftDeleteDialog(product);
                      }
                    },
                    itemBuilder: (_) => [
                      const PopupMenuItem(
                          value: 'edit', child: Text('Edit')),
                      const PopupMenuItem(
                          value: 'delete',
                          child: Text('Delete',
                              style:
                                  TextStyle(color: AppColors.error))),
                    ],
                  ),
                ],
              ),
      ),
    );
  }

  void _showSoftDeleteDialog(ProductModel product) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Delete Product'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Delete "${product.name}"?'),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: AppColors.primary.withOpacity(0.07),
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Row(
                children: [
                  Icon(Icons.info_outline,
                      color: AppColors.primary, size: 16),
                  SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'This product will be soft-deleted and hidden from customers. '
                      'You can restore it later from the Deleted view.',
                      style: TextStyle(fontSize: 12),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel')),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.error,
                foregroundColor: Colors.white),
            onPressed: () async {
              Navigator.pop(context);
              await _fs.softDeleteProduct(product.id);
              if (mounted) {
                await context
                    .read<ProductProvider>()
                    .loadAllProducts();
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                        '"${product.name}" deleted. Tap "Show Deleted" to restore.'),
                    action: SnackBarAction(
                      label: 'Undo',
                      onPressed: () => _restoreProduct(product),
                    ),
                  ),
                );
              }
            },
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }

  Future<void> _restoreProduct(ProductModel product) async {
    await _fs.restoreProduct(product.id);
    if (mounted) {
      await context.read<ProductProvider>().loadAllProducts();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
            content:
                Text('"${product.name}" restored successfully.'),
            backgroundColor: AppColors.success),
      );
    }
  }
}
