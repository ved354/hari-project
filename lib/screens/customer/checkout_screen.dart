import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_colors.dart';
import '../../core/utils/upi_launcher.dart';
import '../../models/order_model.dart';
import '../../providers/cart_provider.dart';
import '../../providers/auth_provider.dart';
import '../../providers/order_provider.dart';
import '../../providers/settings_provider.dart';
import '../../services/firestore_service.dart';

class CheckoutScreen extends StatefulWidget {
  const CheckoutScreen({super.key});
  @override
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  final _flatCtrl = TextEditingController();
  final _streetCtrl = TextEditingController();
  final _cityCtrl = TextEditingController();
  final _pincodeCtrl = TextEditingController();
  final _upiRefCtrl = TextEditingController();
  bool _paymentDone = false;

  @override
  void dispose() {
    _nameCtrl.dispose(); _phoneCtrl.dispose(); _flatCtrl.dispose();
    _streetCtrl.dispose(); _cityCtrl.dispose(); _pincodeCtrl.dispose();
    _upiRefCtrl.dispose(); super.dispose();
  }

  Future<void> _openUpiPayment() async {
    final settings = context.read<SettingsProvider>();
    final cart = context.read<CartProvider>();
    final success = await UpiLauncher.launchPayment(
      upiId: settings.upiId,
      name: settings.shopName,
      amount: cart.totalAmount,
      transactionNote: 'Payment for Suresh Handlooms order',
    );
    if (!success && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Could not open UPI app. Please pay manually.')));
    }
    setState(() => _paymentDone = true);
  }

  Future<void> _confirmOrder() async {
    if (!_formKey.currentState!.validate()) return;
    if (_upiRefCtrl.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Please enter UPI reference number')));
      return;
    }

    final auth = context.read<AuthProvider>();
    final cart = context.read<CartProvider>();
    final orderProvider = context.read<OrderProvider>();

    final address = '${_flatCtrl.text}, ${_streetCtrl.text}, ${_cityCtrl.text} - ${_pincodeCtrl.text}';
    final order = OrderModel(
      id: '',
      userId: auth.userId ?? '',
      customerName: _nameCtrl.text.trim(),
      phone: _phoneCtrl.text.trim(),
      address: address,
      items: cart.toOrderItems(),
      totalAmount: cart.totalAmount,
      upiRefNumber: _upiRefCtrl.text.trim(),
      status: 'Pending',
      statusTimestamps: {'Pending': DateTime.now()},
    );

    final orderId = await orderProvider.createOrder(order);
    if (orderId != null && mounted) {
      // Use discount code if applied
      if (cart.appliedCode != null) {
        await FirestoreServiceHelper.useCode(cart.appliedCode!);
      }
      cart.clearCart();
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (_) => AlertDialog(
          title: const Row(children: [Icon(Icons.check_circle, color: AppColors.success), SizedBox(width: 8), Text('Order Placed!')]),
          content: Text('Your order #${orderId.substring(0, 8)} has been placed. We will verify your payment and update the status.'),
          actions: [ElevatedButton(onPressed: () { Navigator.pop(context); Navigator.pushNamedAndRemoveUntil(context, '/home', (route) => false); }, child: const Text('Done'))],
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final cart = context.watch<CartProvider>();
    final settings = context.watch<SettingsProvider>();
    return Scaffold(
      appBar: AppBar(title: const Text('Checkout')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Delivery Address', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              const SizedBox(height: 12),
              TextFormField(controller: _nameCtrl, decoration: const InputDecoration(labelText: 'Full Name'), validator: (v) => v!.isEmpty ? 'Required' : null),
              const SizedBox(height: 12),
              TextFormField(controller: _phoneCtrl, decoration: const InputDecoration(labelText: 'Phone Number'), keyboardType: TextInputType.phone, validator: (v) => v!.isEmpty ? 'Required' : null),
              const SizedBox(height: 12),
              TextFormField(controller: _flatCtrl, decoration: const InputDecoration(labelText: 'Flat / House No'), validator: (v) => v!.isEmpty ? 'Required' : null),
              const SizedBox(height: 12),
              TextFormField(controller: _streetCtrl, decoration: const InputDecoration(labelText: 'Street / Area')),
              const SizedBox(height: 12),
              Row(children: [
                Expanded(child: TextFormField(controller: _cityCtrl, decoration: const InputDecoration(labelText: 'City'), validator: (v) => v!.isEmpty ? 'Required' : null)),
                const SizedBox(width: 12),
                Expanded(child: TextFormField(controller: _pincodeCtrl, decoration: const InputDecoration(labelText: 'Pincode'), keyboardType: TextInputType.number, validator: (v) => v!.isEmpty ? 'Required' : null)),
              ]),
              const SizedBox(height: 24),

              // Payment section
              const Text('UPI Payment', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              const SizedBox(height: 12),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(children: [
                        const Icon(Icons.payment, color: AppColors.primary),
                        const SizedBox(width: 8),
                        Expanded(child: Text('UPI ID: ${settings.upiId.isNotEmpty ? settings.upiId : "Not configured"}', style: const TextStyle(fontWeight: FontWeight.w600))),
                      ]),
                      const SizedBox(height: 8),
                      Text('Amount: ₹${cart.totalAmount.toStringAsFixed(0)}', style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: AppColors.primary)),
                      const SizedBox(height: 16),
                      SizedBox(width: double.infinity, child: ElevatedButton.icon(
                        icon: const Icon(Icons.open_in_new),
                        label: const Text('Open UPI App to Pay'),
                        onPressed: _openUpiPayment,
                      )),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // UPI Reference
              TextFormField(controller: _upiRefCtrl, decoration: const InputDecoration(
                labelText: 'UPI Transaction Reference Number',
                hintText: 'Enter after making payment',
                prefixIcon: Icon(Icons.receipt),
              )),
              const SizedBox(height: 24),

              // Order summary
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(children: [
                    _priceRow('Subtotal', '₹${cart.subtotal.toStringAsFixed(0)}'),
                    if (cart.discountAmount > 0) _priceRow('Discount', '-₹${cart.discountAmount.toStringAsFixed(0)}', color: AppColors.success),
                    const Divider(),
                    _priceRow('Total', '₹${cart.totalAmount.toStringAsFixed(0)}', bold: true),
                  ]),
                ),
              ),
              const SizedBox(height: 24),

              Consumer<OrderProvider>(
                builder: (context, orderProvider, _) => SizedBox(
                  width: double.infinity, height: 50,
                  child: ElevatedButton(
                    onPressed: orderProvider.isLoading ? null : _confirmOrder,
                    child: orderProvider.isLoading
                        ? const SizedBox(width: 24, height: 24, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                        : const Text('Confirm Order'),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _priceRow(String label, String value, {bool bold = false, Color? color}) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 2),
    child: Row(children: [
      Text(label, style: TextStyle(fontWeight: bold ? FontWeight.bold : FontWeight.w400)),
      const Spacer(),
      Text(value, style: TextStyle(fontWeight: bold ? FontWeight.bold : FontWeight.w400, color: color)),
    ]),
  );
}

// Helper to use discount code
class FirestoreServiceHelper {
  static Future<void> useCode(String code) async {
    final service = FirestoreService();
    await service.useDiscountCode(code);
  }
}
