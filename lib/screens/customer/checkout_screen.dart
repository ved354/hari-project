import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';
import '../../core/constants/app_colors.dart';
import '../../core/utils/upi_launcher.dart';
import '../../models/order_model.dart';
import '../../providers/cart_provider.dart';
import '../../providers/auth_provider.dart';
import '../../providers/order_provider.dart';
import '../../providers/settings_provider.dart';
import '../../services/firestore_service.dart';
import '../../widgets/app_widgets.dart';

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
  final _upiTransactionCtrl = TextEditingController();

  int _currentStep = 0; // 0=address, 1=payment
  late String _orderRefId;
  bool _isPlacingOrder = false;

  @override
  void initState() {
    super.initState();
    _orderRefId =
        const Uuid().v4().replaceAll('-', '').substring(0, 8).toUpperCase();
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _phoneCtrl.dispose();
    _flatCtrl.dispose();
    _streetCtrl.dispose();
    _cityCtrl.dispose();
    _pincodeCtrl.dispose();
    _upiTransactionCtrl.dispose();
    super.dispose();
  }

  Future<void> _openUpiPayment() async {
    final settings = context.read<SettingsProvider>();
    final cart = context.read<CartProvider>();
    final success = await UpiLauncher.launchPayment(
      upiId: settings.upiId,
      name: settings.shopName,
      amount: cart.totalAmount,
      transactionNote: 'SH-$_orderRefId',
    );
    if (!success && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
            content:
                Text('Could not open UPI app. Pay manually using the UPI ID above.')),
      );
    }
  }

  Future<void> _confirmOrder() async {
    // Validate UPI transaction ID
    final utr = _upiTransactionCtrl.text.trim();
    if (utr.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
            content: Text('Please enter your UPI transaction ID after payment'),
            backgroundColor: AppColors.error),
      );
      return;
    }
    if (!RegExp(r'^\d{12}$').hasMatch(utr)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
            content: Text(
                'UPI Transaction ID must be exactly 12 digits (UTR number)'),
            backgroundColor: AppColors.error),
      );
      return;
    }

    setState(() => _isPlacingOrder = true);

    try {
      final auth = context.read<AuthProvider>();
      final cart = context.read<CartProvider>();
      final orderProvider = context.read<OrderProvider>();

      final address =
          '${_flatCtrl.text.trim()}, ${_streetCtrl.text.trim()}, ${_cityCtrl.text.trim()} - ${_pincodeCtrl.text.trim()}';

      final order = OrderModel(
        id: '',
        userId: auth.userId ?? '',
        customerName: _nameCtrl.text.trim(),
        phone: _phoneCtrl.text.trim(),
        address: address,
        items: cart.toOrderItems(),
        totalAmount: cart.totalAmount,
        orderRefId: _orderRefId,
        upiTransactionId: utr,
        upiRefNumber: utr, // also write to legacy field
        status: 'payment_pending_verification',
        statusTimestamps: {
          'payment_pending_verification': DateTime.now()
        },
      );

      final orderId = await orderProvider.createOrderWithStockCheck(
          order, cart.items.toList());

      if (orderId != null && mounted) {
        // Use discount code if applied
        if (cart.appliedCode != null) {
          await FirestoreService().useDiscountCode(cart.appliedCode!);
        }
        cart.clearCart();

        showDialog(
          context: context,
          barrierDismissible: false,
          builder: (_) => AlertDialog(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            title: const Row(children: [
              Icon(Icons.check_circle, color: AppColors.success),
              SizedBox(width: 8),
              Text('Order Placed!'),
            ]),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                    'Your order #${orderId.substring(0, 8)} has been placed successfully.'),
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppColors.primary.withOpacity(0.05),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: AppColors.primary.withOpacity(0.2)),
                  ),
                  child: const Text(
                    'Our team will verify your UPI payment shortly and begin processing your order. '
                    'You will receive a notification once confirmed.',
                    style: TextStyle(fontSize: 13, color: AppColors.textSecondary),
                  ),
                ),
              ],
            ),
            actions: [
              ElevatedButton(
                onPressed: () {
                  Navigator.pop(context);
                  Navigator.pushNamedAndRemoveUntil(
                      context, '/home', (route) => false);
                },
                child: const Text('Done'),
              ),
            ],
          ),
        );
      }
    } on Exception catch (e) {
      if (mounted) {
        final msg = e.toString().replaceFirst('Exception: ', '');
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(msg),
            backgroundColor: AppColors.error,
            duration: const Duration(seconds: 5),
          ),
        );
        // If out-of-stock, pop back so customer can fix cart
        if (msg.toLowerCase().contains('out of stock') ||
            msg.toLowerCase().contains('only ')) {
          Navigator.pop(context);
        }
      }
    } finally {
      if (mounted) setState(() => _isPlacingOrder = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Checkout'),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(48),
          child: _buildStepIndicator(),
        ),
      ),
      body: OfflineAwareBody(
        child: _currentStep == 0 ? _buildAddressStep() : _buildPaymentStep(),
      ),
    );
  }

  Widget _buildStepIndicator() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
      child: Row(
        children: [
          _stepChip(1, 'Address', _currentStep >= 0),
          Expanded(
            child: Container(
              height: 2,
              color: _currentStep >= 1
                  ? AppColors.success
                  : AppColors.divider,
            ),
          ),
          _stepChip(2, 'Payment', _currentStep >= 1),
        ],
      ),
    );
  }

  Widget _stepChip(int num, String label, bool active) {
    return Row(
      children: [
        Container(
          width: 24,
          height: 24,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: active ? AppColors.primary : AppColors.divider,
          ),
          child: Center(
            child: Text(
              '$num',
              style: TextStyle(
                color: active ? Colors.white : AppColors.textLight,
                fontSize: 12,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ),
        const SizedBox(width: 6),
        Text(label,
            style: TextStyle(
              fontSize: 12,
              color: active ? AppColors.textPrimary : AppColors.textLight,
              fontWeight:
                  active ? FontWeight.w600 : FontWeight.normal,
            )),
      ],
    );
  }

  Widget _buildAddressStep() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Delivery Address',
                style: TextStyle(
                    fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 16),

            TextFormField(
              controller: _nameCtrl,
              decoration:
                  const InputDecoration(labelText: 'Full Name', prefixIcon: Icon(Icons.person_outline)),
              validator: (v) {
                if (v == null || v.trim().isEmpty) return 'Name is required';
                if (v.trim().length < 2) return 'Name must be at least 2 characters';
                return null;
              },
            ),
            const SizedBox(height: 12),

            TextFormField(
              controller: _phoneCtrl,
              keyboardType: TextInputType.phone,
              maxLength: 10,
              decoration: const InputDecoration(
                labelText: 'Phone Number',
                prefixIcon: Icon(Icons.phone_outlined),
                counterText: '',
              ),
              validator: (v) {
                if (v == null || v.isEmpty) return 'Phone is required';
                if (!RegExp(r'^\d{10}$').hasMatch(v)) {
                  return 'Enter a valid 10-digit phone number';
                }
                return null;
              },
            ),
            const SizedBox(height: 12),

            TextFormField(
              controller: _flatCtrl,
              decoration: const InputDecoration(
                  labelText: 'Flat / House No',
                  prefixIcon: Icon(Icons.home_outlined)),
              validator: (v) =>
                  v == null || v.trim().isEmpty ? 'Required' : null,
            ),
            const SizedBox(height: 12),

            TextFormField(
              controller: _streetCtrl,
              decoration: const InputDecoration(
                  labelText: 'Street / Area',
                  prefixIcon: Icon(Icons.location_on_outlined)),
            ),
            const SizedBox(height: 12),

            Row(children: [
              Expanded(
                child: TextFormField(
                  controller: _cityCtrl,
                  decoration: const InputDecoration(labelText: 'City'),
                  validator: (v) =>
                      v == null || v.trim().isEmpty ? 'Required' : null,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: TextFormField(
                  controller: _pincodeCtrl,
                  keyboardType: TextInputType.number,
                  maxLength: 6,
                  decoration: const InputDecoration(
                      labelText: 'Pincode', counterText: ''),
                  validator: (v) {
                    if (v == null || v.isEmpty) return 'Required';
                    if (!RegExp(r'^\d{6}$').hasMatch(v)) {
                      return 'Enter 6-digit pincode';
                    }
                    return null;
                  },
                ),
              ),
            ]),

            const SizedBox(height: 24),

            // Order summary
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Consumer<CartProvider>(
                  builder: (context, cart, _) => Column(children: [
                    _priceRow('Subtotal',
                        '₹${cart.subtotal.toStringAsFixed(0)}'),
                    if (cart.discountAmount > 0)
                      _priceRow('Discount',
                          '-₹${cart.discountAmount.toStringAsFixed(0)}',
                          color: AppColors.success),
                    const Divider(),
                    _priceRow(
                        'Total', '₹${cart.totalAmount.toStringAsFixed(0)}',
                        bold: true),
                  ]),
                ),
              ),
            ),
            const SizedBox(height: 24),

            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                onPressed: () {
                  if (_formKey.currentState!.validate()) {
                    setState(() => _currentStep = 1);
                  }
                },
                child: const Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text('Continue to Payment'),
                    SizedBox(width: 8),
                    Icon(Icons.arrow_forward, size: 18),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPaymentStep() {
    final cart = context.watch<CartProvider>();
    final settings = context.watch<SettingsProvider>();

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Step 1: Your payment reference
          _sectionHeader('Step 1: Your Payment Reference', Icons.qr_code),
          const SizedBox(height: 8),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Use this Reference ID as your payment note in UPI:',
                    style: TextStyle(
                        color: AppColors.textSecondary, fontSize: 13),
                  ),
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 20, vertical: 14),
                    decoration: BoxDecoration(
                      gradient: AppColors.primaryGradient,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text('Order Reference ID',
                                style: TextStyle(
                                    color: Colors.white70, fontSize: 12)),
                            Text(
                              'SH-$_orderRefId',
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 22,
                                fontWeight: FontWeight.bold,
                                letterSpacing: 2,
                              ),
                            ),
                          ],
                        ),
                        IconButton(
                          icon: const Icon(Icons.copy,
                              color: AppColors.goldLight),
                          onPressed: () {
                            Clipboard.setData(ClipboardData(
                                text: 'SH-$_orderRefId'));
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                  content: Text('Reference ID copied!'),
                                  duration: Duration(seconds: 1)),
                            );
                          },
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),

          // Step 2: Pay via UPI
          _sectionHeader('Step 2: Pay via UPI', Icons.payment),
          const SizedBox(height: 8),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(children: [
                    const Icon(Icons.account_balance_wallet,
                        color: AppColors.primary),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        settings.upiId.isNotEmpty
                            ? 'UPI ID: ${settings.upiId}'
                            : 'UPI not configured — contact shop',
                        style: const TextStyle(fontWeight: FontWeight.w600),
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.copy, size: 18),
                      onPressed: () {
                        Clipboard.setData(
                            ClipboardData(text: settings.upiId));
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                              content: Text('UPI ID copied!'),
                              duration: Duration(seconds: 1)),
                        );
                      },
                    ),
                  ]),
                  const SizedBox(height: 8),
                  Text(
                    'Amount: ₹${cart.totalAmount.toStringAsFixed(0)}',
                    style: const TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                        color: AppColors.primary),
                  ),
                  const SizedBox(height: 4),
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: AppColors.warning.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Row(
                      children: [
                        Icon(Icons.info_outline,
                            color: AppColors.warning, size: 16),
                        SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            'Add the Reference ID (SH-XXXXXX) in the payment note/description.',
                            style: TextStyle(
                                fontSize: 12, color: AppColors.warning),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      icon: const Icon(Icons.open_in_new),
                      label: const Text('Open UPI App to Pay'),
                      onPressed: _openUpiPayment,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),

          // Step 3: Enter UTR
          _sectionHeader(
              'Step 3: Enter Your Transaction ID', Icons.receipt_long),
          const SizedBox(height: 8),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'After paying, enter the 12-digit UTR/Transaction ID from your UPI app:',
                    style: TextStyle(
                        color: AppColors.textSecondary, fontSize: 13),
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _upiTransactionCtrl,
                    keyboardType: TextInputType.number,
                    maxLength: 12,
                    inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                    decoration: const InputDecoration(
                      labelText: 'UPI Transaction ID (12 digits)',
                      hintText: 'e.g. 432198765432',
                      prefixIcon: Icon(Icons.pin),
                      counterText: '',
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 24),

          Consumer<OrderProvider>(
            builder: (context, orderProvider, _) => SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                onPressed: (_isPlacingOrder || orderProvider.isLoading)
                    ? null
                    : _confirmOrder,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.success,
                  foregroundColor: Colors.white,
                ),
                child: (_isPlacingOrder || orderProvider.isLoading)
                    ? const SizedBox(
                        width: 24,
                        height: 24,
                        child: CircularProgressIndicator(
                            strokeWidth: 2, color: Colors.white))
                    : const Text('Confirm Order',
                        style: TextStyle(
                            fontSize: 16, fontWeight: FontWeight.bold)),
              ),
            ),
          ),
          const SizedBox(height: 12),

          // Back to address
          SizedBox(
            width: double.infinity,
            child: TextButton(
              onPressed: () => setState(() => _currentStep = 0),
              child: const Text('← Edit Delivery Address'),
            ),
          ),
        ],
      ),
    );
  }

  Widget _sectionHeader(String title, IconData icon) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(6),
          decoration: BoxDecoration(
            color: AppColors.primary.withOpacity(0.1),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(icon, color: AppColors.primary, size: 18),
        ),
        const SizedBox(width: 10),
        Text(title,
            style: const TextStyle(
                fontSize: 16, fontWeight: FontWeight.bold)),
      ],
    );
  }

  Widget _priceRow(String label, String value,
          {bool bold = false, Color? color}) =>
      Padding(
        padding: const EdgeInsets.symmetric(vertical: 2),
        child: Row(children: [
          Text(label,
              style: TextStyle(
                  fontWeight:
                      bold ? FontWeight.bold : FontWeight.w400)),
          const Spacer(),
          Text(value,
              style: TextStyle(
                  fontWeight:
                      bold ? FontWeight.bold : FontWeight.w400,
                  color: color)),
        ]),
      );
}
