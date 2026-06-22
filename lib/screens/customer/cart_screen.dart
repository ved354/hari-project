import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../../core/constants/app_colors.dart';
import '../../providers/cart_provider.dart';
import '../../services/firestore_service.dart';

class CartScreen extends StatefulWidget {
  const CartScreen({super.key});
  @override
  State<CartScreen> createState() => _CartScreenState();
}

class _CartScreenState extends State<CartScreen> {
  final _discountCtrl = TextEditingController();
  bool _validatingCode = false;
  String? _discountError;

  @override
  void dispose() { _discountCtrl.dispose(); super.dispose(); }

  Future<void> _applyDiscount() async {
    final code = _discountCtrl.text.trim().toUpperCase();
    if (code.isEmpty) return;
    setState(() { _validatingCode = true; _discountError = null; });
    final data = await FirestoreService().validateDiscountCode(code);
    if (data != null) {
      if (mounted) {
        context.read<CartProvider>().applyDiscount(code, (data['percent'] ?? 0).toDouble());
        setState(() => _validatingCode = false);
      }
    } else {
      setState(() { _discountError = 'Invalid or expired code'; _validatingCode = false; });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Cart')),
      body: Consumer<CartProvider>(
        builder: (context, cart, _) {
          if (cart.isEmpty) {
            return Center(child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
              const Icon(Icons.shopping_cart_outlined, size: 80, color: AppColors.textLight),
              const SizedBox(height: 16),
              const Text('Your cart is empty', style: TextStyle(fontSize: 18, color: AppColors.textSecondary)),
              const SizedBox(height: 16),
              ElevatedButton(onPressed: () => Navigator.pop(context), child: const Text('Continue Shopping')),
            ]));
          }
          return Column(
            children: [
              Expanded(
                child: ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: cart.items.length,
                  itemBuilder: (context, index) {
                    final item = cart.items[index];
                    return Card(
                      margin: const EdgeInsets.only(bottom: 12),
                      child: Padding(
                        padding: const EdgeInsets.all(12),
                        child: Row(children: [
                          ClipRRect(
                            borderRadius: BorderRadius.circular(8),
                            child: SizedBox(width: 70, height: 70,
                              child: item.product.imageUrls.isNotEmpty
                                  ? CachedNetworkImage(imageUrl: item.product.imageUrls.first, fit: BoxFit.cover)
                                  : Container(color: AppColors.shimmerBase, child: const Icon(Icons.image)),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                            Text(item.product.name, maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.w600)),
                            const SizedBox(height: 4),
                            Text('₹${item.product.effectivePrice.toStringAsFixed(0)}', style: const TextStyle(color: AppColors.primary, fontWeight: FontWeight.w700)),
                          ])),
                          Column(children: [
                            Row(mainAxisSize: MainAxisSize.min, children: [
                              IconButton(icon: const Icon(Icons.remove_circle_outline, size: 22), onPressed: () => cart.decrementQuantity(item.product.id)),
                              Text('${item.quantity}', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                              IconButton(icon: const Icon(Icons.add_circle_outline, size: 22), onPressed: () => cart.incrementQuantity(item.product.id)),
                            ]),
                            Text('₹${item.total.toStringAsFixed(0)}', style: const TextStyle(fontWeight: FontWeight.w600)),
                          ]),
                        ]),
                      ),
                    );
                  },
                ),
              ),
              // Discount code + summary
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(color: Colors.white, boxShadow: [BoxShadow(color: AppColors.shadow, blurRadius: 8, offset: const Offset(0, -2))]),
                child: Column(children: [
                  // Discount code
                  Row(children: [
                    Expanded(child: TextField(controller: _discountCtrl, decoration: InputDecoration(
                      hintText: 'Discount Code', isDense: true,
                      errorText: _discountError,
                      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                    ))),
                    const SizedBox(width: 8),
                    ElevatedButton(
                      onPressed: _validatingCode ? null : _applyDiscount,
                      child: _validatingCode ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2)) : const Text('Apply'),
                    ),
                  ]),
                  if (cart.appliedCode != null) ...[
                    const SizedBox(height: 8),
                    Row(children: [
                      const Icon(Icons.check_circle, color: AppColors.success, size: 16),
                      const SizedBox(width: 4),
                      Text('${cart.appliedCode} applied (${cart.discountPercent.toStringAsFixed(0)}% off)', style: const TextStyle(color: AppColors.success, fontSize: 13)),
                      const Spacer(),
                      GestureDetector(onTap: () => cart.removeDiscount(), child: const Text('Remove', style: TextStyle(color: AppColors.error, fontSize: 13))),
                    ]),
                  ],
                  const SizedBox(height: 12),
                  _priceRow('Subtotal', '₹${cart.subtotal.toStringAsFixed(0)}'),
                  if (cart.discountAmount > 0) _priceRow('Discount', '-₹${cart.discountAmount.toStringAsFixed(0)}', color: AppColors.success),
                  const Divider(),
                  _priceRow('Total', '₹${cart.totalAmount.toStringAsFixed(0)}', bold: true),
                  const SizedBox(height: 12),
                  SizedBox(width: double.infinity, height: 50, child: ElevatedButton(
                    onPressed: () => Navigator.pushNamed(context, '/checkout'),
                    child: const Text('Proceed to Checkout'),
                  )),
                ]),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _priceRow(String label, String value, {bool bold = false, Color? color}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(children: [
        Text(label, style: TextStyle(fontWeight: bold ? FontWeight.bold : FontWeight.w400, fontSize: bold ? 16 : 14)),
        const Spacer(),
        Text(value, style: TextStyle(fontWeight: bold ? FontWeight.bold : FontWeight.w400, fontSize: bold ? 16 : 14, color: color ?? AppColors.textPrimary)),
      ]),
    );
  }
}
