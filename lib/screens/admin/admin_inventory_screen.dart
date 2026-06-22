import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:qr_flutter/qr_flutter.dart';
import '../../core/constants/app_colors.dart';
import '../../providers/product_provider.dart';
import '../../models/product_model.dart';

class AdminInventoryScreen extends StatefulWidget {
  const AdminInventoryScreen({super.key});
  @override
  State<AdminInventoryScreen> createState() => _AdminInventoryScreenState();
}

class _AdminInventoryScreenState extends State<AdminInventoryScreen> {
  @override
  void initState() {
    super.initState();
    context.read<ProductProvider>().loadAllProducts();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Inventory')),
      body: Consumer<ProductProvider>(
        builder: (context, provider, _) {
          if (provider.isLoading) return const Center(child: CircularProgressIndicator());
          final products = List<ProductModel>.from(provider.products)
            ..sort((a, b) => a.stock.compareTo(b.stock));
          if (products.isEmpty) return const Center(child: Text('No products'));
          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: products.length,
            itemBuilder: (context, index) {
              final p = products[index];
              return Card(
                margin: const EdgeInsets.only(bottom: 8),
                child: ListTile(
                  leading: Container(
                    width: 48, height: 48,
                    decoration: BoxDecoration(
                      color: _getStockColor(p.stock).withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Center(child: Text('${p.stock}', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: _getStockColor(p.stock)))),
                  ),
                  title: Text(p.name, maxLines: 1, overflow: TextOverflow.ellipsis),
                  subtitle: Row(children: [
                    Text('₹${p.effectivePrice.toStringAsFixed(0)}', style: const TextStyle(fontSize: 12)),
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                      decoration: BoxDecoration(color: _getStockColor(p.stock).withValues(alpha: 0.1), borderRadius: BorderRadius.circular(4)),
                      child: Text(_getStockLabel(p.stock), style: TextStyle(fontSize: 10, color: _getStockColor(p.stock), fontWeight: FontWeight.w600)),
                    ),
                  ]),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(icon: const Icon(Icons.qr_code, size: 20), onPressed: () => _showQrCode(p)),
                      IconButton(icon: const Icon(Icons.edit, size: 20), onPressed: () => _showStockEditDialog(p, provider)),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }

  Color _getStockColor(int stock) {
    if (stock <= 0) return AppColors.error;
    if (stock <= 5) return AppColors.warning;
    return AppColors.success;
  }

  String _getStockLabel(int stock) {
    if (stock <= 0) return 'OUT OF STOCK';
    if (stock <= 5) return 'LOW STOCK';
    return 'IN STOCK';
  }

  void _showQrCode(ProductModel product) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text(product.name, maxLines: 2, overflow: TextOverflow.ellipsis),
        content: SizedBox(
          width: 200, height: 200,
          child: QrImageView(data: product.id, version: QrVersions.auto, size: 200),
        ),
        actions: [TextButton(onPressed: () => Navigator.pop(context), child: const Text('Close'))],
      ),
    );
  }

  void _showStockEditDialog(ProductModel product, ProductProvider provider) {
    final stockCtrl = TextEditingController(text: product.stock.toString());
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Update Stock'),
        content: TextField(controller: stockCtrl, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Stock Quantity')),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () {
              final newStock = int.tryParse(stockCtrl.text) ?? product.stock;
              provider.updateProduct(product.id, {'stock': newStock});
              Navigator.pop(context);
            },
            child: const Text('Update'),
          ),
        ],
      ),
    );
  }
}
