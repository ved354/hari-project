import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../core/constants/app_colors.dart';
import '../../providers/order_provider.dart';
import '../../services/firestore_service.dart';
import '../../models/order_model.dart';

class AdminOrdersScreen extends StatefulWidget {
  const AdminOrdersScreen({super.key});
  @override
  State<AdminOrdersScreen> createState() => _AdminOrdersScreenState();
}

class _AdminOrdersScreenState extends State<AdminOrdersScreen> {
  String _filterStatus = 'All';
  final FirestoreService _fs = FirestoreService();

  @override
  void initState() {
    super.initState();
    context.read<OrderProvider>().streamAllOrders();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Orders'),
        actions: [
          // Pending verification badge
          Consumer<OrderProvider>(
            builder: (context, provider, _) {
              final count = provider.pendingVerification.length;
              if (count == 0) return const SizedBox();
              return Padding(
                padding: const EdgeInsets.only(right: 8),
                child: Stack(
                  alignment: Alignment.topRight,
                  children: [
                    IconButton(
                      icon: const Icon(Icons.verified_user_outlined),
                      tooltip: 'Pending Verifications',
                      onPressed: () =>
                          setState(() => _filterStatus = 'payment_pending_verification'),
                    ),
                    Positioned(
                      right: 6,
                      top: 6,
                      child: Container(
                        padding: const EdgeInsets.all(4),
                        decoration: const BoxDecoration(
                          color: AppColors.error,
                          shape: BoxShape.circle,
                        ),
                        child: Text('$count',
                            style: const TextStyle(
                                color: Colors.white,
                                fontSize: 10,
                                fontWeight: FontWeight.bold)),
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
          PopupMenuButton<String>(
            icon: const Icon(Icons.filter_list),
            onSelected: (v) => setState(() => _filterStatus = v),
            itemBuilder: (_) => [
              const PopupMenuItem(value: 'All', child: Text('All')),
              ...OrderModel.allStatuses
                  .map((s) => PopupMenuItem(value: s, child: Text(s)))
            ],
          ),
        ],
      ),
      body: Consumer<OrderProvider>(
        builder: (context, provider, _) {
          var orders = provider.orders;
          if (_filterStatus != 'All') {
            orders =
                orders.where((o) => o.status == _filterStatus).toList();
          }
          if (orders.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.receipt_long_outlined,
                      size: 64, color: AppColors.textLight.withOpacity(0.4)),
                  const SizedBox(height: 12),
                  const Text('No orders found',
                      style: TextStyle(color: AppColors.textSecondary)),
                ],
              ),
            );
          }
          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: orders.length,
            itemBuilder: (context, index) =>
                _buildOrderCard(orders[index]),
          );
        },
      ),
    );
  }

  Widget _buildOrderCard(OrderModel order) {
    final needsVerification = order.needsPaymentVerification;
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: needsVerification
            ? const BorderSide(color: AppColors.warning, width: 1.5)
            : BorderSide.none,
      ),
      child: ExpansionTile(
        leading: CircleAvatar(
          backgroundColor:
              _getStatusColor(order.status).withOpacity(0.15),
          child: Icon(_getStatusIcon(order.status),
              color: _getStatusColor(order.status), size: 20),
        ),
        title: Row(
          children: [
            Text('Order #${order.id.substring(0, 8)}',
                style: const TextStyle(fontWeight: FontWeight.w600)),
            if (needsVerification) ...[
              const SizedBox(width: 8),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color: AppColors.warning,
                  borderRadius: BorderRadius.circular(6),
                ),
                child: const Text('VERIFY UPI',
                    style: TextStyle(
                        color: Colors.white,
                        fontSize: 10,
                        fontWeight: FontWeight.bold)),
              ),
            ],
          ],
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(order.customerName.isNotEmpty
                ? order.customerName
                : 'Unknown'),
            Text(
                '₹${order.totalAmount.toStringAsFixed(0)} • ${DateFormat('dd MMM yyyy').format(order.createdAt)}',
                style: const TextStyle(
                    fontSize: 12, color: AppColors.textLight)),
          ],
        ),
        trailing: Container(
          padding:
              const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          decoration: BoxDecoration(
            color: _getStatusColor(order.status).withOpacity(0.1),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Text(
            needsVerification ? 'Verify' : order.status,
            style: TextStyle(
                color: _getStatusColor(order.status),
                fontSize: 12,
                fontWeight: FontWeight.w600),
          ),
        ),
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Items
                ...order.items.map((item) => Padding(
                      padding: const EdgeInsets.symmetric(vertical: 4),
                      child: Row(
                        children: [
                          Expanded(
                              child: Text(
                                  '${item.productName} x${item.quantity}')),
                          Text(
                              '₹${(item.price * item.quantity).toStringAsFixed(0)}'),
                        ],
                      ),
                    )),
                const Divider(),
                Row(children: [
                  const Expanded(
                      child: Text('Total',
                          style: TextStyle(fontWeight: FontWeight.bold))),
                  Text('₹${order.totalAmount.toStringAsFixed(0)}',
                      style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          color: AppColors.primary)),
                ]),
                const SizedBox(height: 8),
                if (order.phone.isNotEmpty)
                  _infoRow(Icons.phone, order.phone),
                if (order.address.isNotEmpty)
                  _infoRow(Icons.location_on, order.address),
                if (order.orderRefId.isNotEmpty)
                  _infoRow(Icons.tag,
                      'Ref: ${order.orderRefId}'),
                if (order.upiTransactionId != null &&
                    order.upiTransactionId!.isNotEmpty)
                  _infoRow(
                      Icons.receipt,
                      'UTR: ${order.upiTransactionId}',
                      color: AppColors.primary),
                if (order.upiRefNumber.isNotEmpty &&
                    order.upiRefNumber != order.upiTransactionId)
                  _infoRow(Icons.payment,
                      'UPI Ref: ${order.upiRefNumber}'),

                const SizedBox(height: 12),

                // ── UPI VERIFY PAYMENT BUTTONS ──
                if (needsVerification) ...[
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: AppColors.warning.withOpacity(0.08),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                          color: AppColors.warning.withOpacity(0.3)),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('Payment Verification Required',
                            style: TextStyle(
                                fontWeight: FontWeight.bold,
                                color: AppColors.warning)),
                        const SizedBox(height: 4),
                        Text(
                          'Customer submitted UTR: ${order.upiTransactionId ?? "N/A"}. '
                          'Verify this in your UPI app / bank statement before confirming.',
                          style: const TextStyle(
                              fontSize: 12,
                              color: AppColors.textSecondary),
                        ),
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            Expanded(
                              child: OutlinedButton.icon(
                                icon: const Icon(Icons.close,
                                    color: AppColors.error, size: 16),
                                label: const Text('Reject',
                                    style:
                                        TextStyle(color: AppColors.error)),
                                style: OutlinedButton.styleFrom(
                                  side: const BorderSide(
                                      color: AppColors.error),
                                ),
                                onPressed: () =>
                                    _showRejectDialog(order),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: ElevatedButton.icon(
                                icon: const Icon(Icons.check, size: 16),
                                label: const Text('Confirm Payment'),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: AppColors.success,
                                  foregroundColor: Colors.white,
                                ),
                                onPressed: () =>
                                    _confirmPayment(order),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                ] else ...[
                  // Normal status update dropdown
                  Row(
                    children: [
                      const Text('Update Status: ',
                          style:
                              TextStyle(fontWeight: FontWeight.w600)),
                      const SizedBox(width: 8),
                      Expanded(
                        child: DropdownButtonFormField<String>(
                          value: OrderModel.allStatuses
                                  .contains(order.status)
                              ? order.status
                              : null,
                          isExpanded: true,
                          decoration: const InputDecoration(
                              isDense: true,
                              contentPadding: EdgeInsets.symmetric(
                                  horizontal: 12, vertical: 8)),
                          items: OrderModel.allStatuses
                              .map((s) => DropdownMenuItem(
                                  value: s, child: Text(s)))
                              .toList(),
                          onChanged: (newStatus) {
                            if (newStatus != null &&
                                newStatus != order.status) {
                              if (newStatus == 'Cancelled') {
                                _showCancelDialog(order);
                              } else {
                                context
                                    .read<OrderProvider>()
                                    .updateOrderStatus(
                                        order.id, newStatus);
                              }
                            }
                          },
                        ),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _infoRow(IconData icon, String text, {Color? color}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 14, color: color ?? AppColors.textSecondary),
          const SizedBox(width: 6),
          Expanded(
              child: Text(text,
                  style: TextStyle(
                      fontSize: 13,
                      color: color ?? AppColors.textSecondary))),
        ],
      ),
    );
  }

  Future<void> _confirmPayment(OrderModel order) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Confirm Payment'),
        content: Text(
            'Confirm that UTR ${order.upiTransactionId} is valid and payment of ₹${order.totalAmount.toStringAsFixed(0)} was received?'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Cancel')),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.success,
                foregroundColor: Colors.white),
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Confirm'),
          ),
        ],
      ),
    );
    if (confirmed == true && mounted) {
      try {
        await _fs.confirmPayment(order.id);
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
                content: Text('✅ Payment confirmed — order is now Pending'),
                backgroundColor: AppColors.success),
          );
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
                content: Text('Error: $e'),
                backgroundColor: AppColors.error),
          );
        }
      }
    }
  }

  void _showRejectDialog(OrderModel order) {
    final reasonCtrl = TextEditingController();
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Reject Payment'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
                'This will cancel the order and notify the customer.'),
            const SizedBox(height: 12),
            TextField(
                controller: reasonCtrl,
                decoration:
                    const InputDecoration(labelText: 'Reason for rejection'),
                maxLines: 2),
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
              final reason = reasonCtrl.text.trim().isEmpty
                  ? 'Payment not verified'
                  : reasonCtrl.text.trim();
              Navigator.pop(context);
              try {
                await _fs.rejectPayment(order.id, reason);
                if (mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                        content: Text('❌ Payment rejected — order cancelled'),
                        backgroundColor: AppColors.error),
                  );
                }
              } catch (e) {
                if (mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                        content: Text('Error: $e'),
                        backgroundColor: AppColors.error),
                  );
                }
              }
            },
            child: const Text('Reject Payment'),
          ),
        ],
      ),
    );
  }

  void _showCancelDialog(OrderModel order) {
    final reasonCtrl = TextEditingController();
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Cancel Order'),
        content: TextField(
            controller: reasonCtrl,
            decoration:
                const InputDecoration(labelText: 'Reason for cancellation'),
            maxLines: 3),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Back')),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.error),
            onPressed: () {
              context.read<OrderProvider>().updateOrderStatus(order.id,
                  'Cancelled',
                  cancelReason: reasonCtrl.text);
              Navigator.pop(context);
            },
            child: const Text('Cancel Order'),
          ),
        ],
      ),
    );
  }

  Color _getStatusColor(String s) {
    switch (s) {
      case 'Pending':
        return AppColors.statusPending;
      case 'Packed':
        return AppColors.statusPacked;
      case 'Shipped':
        return AppColors.statusShipped;
      case 'Delivered':
        return AppColors.statusDelivered;
      case 'Cancelled':
        return AppColors.statusCancelled;
      case 'payment_pending_verification':
        return AppColors.warning;
      default:
        return AppColors.textSecondary;
    }
  }

  IconData _getStatusIcon(String s) {
    switch (s) {
      case 'Pending':
        return Icons.access_time;
      case 'Packed':
        return Icons.inventory_2;
      case 'Shipped':
        return Icons.local_shipping;
      case 'Delivered':
        return Icons.check_circle;
      case 'Cancelled':
        return Icons.cancel;
      case 'payment_pending_verification':
        return Icons.verified_user_outlined;
      default:
        return Icons.info;
    }
  }
}
