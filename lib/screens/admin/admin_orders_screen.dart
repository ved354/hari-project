import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../core/constants/app_colors.dart';
import '../../providers/order_provider.dart';
import '../../models/order_model.dart';

class AdminOrdersScreen extends StatefulWidget {
  const AdminOrdersScreen({super.key});
  @override
  State<AdminOrdersScreen> createState() => _AdminOrdersScreenState();
}

class _AdminOrdersScreenState extends State<AdminOrdersScreen> {
  String _filterStatus = 'All';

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
          PopupMenuButton<String>(
            icon: const Icon(Icons.filter_list),
            onSelected: (v) => setState(() => _filterStatus = v),
            itemBuilder: (_) => ['All', ...OrderModel.allStatuses].map((s) => PopupMenuItem(value: s, child: Text(s))).toList(),
          ),
        ],
      ),
      body: Consumer<OrderProvider>(
        builder: (context, provider, _) {
          var orders = provider.orders;
          if (_filterStatus != 'All') {
            orders = orders.where((o) => o.status == _filterStatus).toList();
          }
          if (orders.isEmpty) {
            return const Center(child: Text('No orders found'));
          }
          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: orders.length,
            itemBuilder: (context, index) => _buildOrderCard(orders[index]),
          );
        },
      ),
    );
  }

  Widget _buildOrderCard(OrderModel order) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ExpansionTile(
        leading: CircleAvatar(
          backgroundColor: _getStatusColor(order.status).withValues(alpha: 0.15),
          child: Icon(_getStatusIcon(order.status), color: _getStatusColor(order.status), size: 20),
        ),
        title: Text('Order #${order.id.substring(0, 8)}', style: const TextStyle(fontWeight: FontWeight.w600)),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(order.customerName.isNotEmpty ? order.customerName : 'Unknown'),
            Text('₹${order.totalAmount.toStringAsFixed(0)} • ${DateFormat('dd MMM yyyy').format(order.createdAt)}',
                style: const TextStyle(fontSize: 12, color: AppColors.textLight)),
          ],
        ),
        trailing: Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          decoration: BoxDecoration(
            color: _getStatusColor(order.status).withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Text(order.status, style: TextStyle(color: _getStatusColor(order.status), fontSize: 12, fontWeight: FontWeight.w600)),
        ),
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Items
                ...order.items.map((item) => Padding(
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  child: Row(
                    children: [
                      Expanded(child: Text('${item.productName} x${item.quantity}')),
                      Text('₹${(item.price * item.quantity).toStringAsFixed(0)}'),
                    ],
                  ),
                )),
                const Divider(),
                Row(children: [
                  const Expanded(child: Text('Total', style: TextStyle(fontWeight: FontWeight.bold))),
                  Text('₹${order.totalAmount.toStringAsFixed(0)}', style: const TextStyle(fontWeight: FontWeight.bold, color: AppColors.primary)),
                ]),
                const SizedBox(height: 8),
                if (order.phone.isNotEmpty) Text('📞 ${order.phone}', style: const TextStyle(fontSize: 13)),
                if (order.address.isNotEmpty) Text('📍 ${order.address}', style: const TextStyle(fontSize: 13)),
                if (order.upiRefNumber.isNotEmpty) Text('💳 UPI Ref: ${order.upiRefNumber}', style: const TextStyle(fontSize: 13)),
                const SizedBox(height: 12),

                // Status update
                Row(
                  children: [
                    const Text('Update Status: ', style: TextStyle(fontWeight: FontWeight.w600)),
                    const SizedBox(width: 8),
                    Expanded(
                      child: DropdownButtonFormField<String>(
                        value: order.status,
                        isExpanded: true,
                        decoration: const InputDecoration(isDense: true, contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 8)),
                        items: OrderModel.allStatuses.map((s) => DropdownMenuItem(value: s, child: Text(s))).toList(),
                        onChanged: (newStatus) {
                          if (newStatus != null && newStatus != order.status) {
                            if (newStatus == 'Cancelled') {
                              _showCancelDialog(order);
                            } else {
                              context.read<OrderProvider>().updateOrderStatus(order.id, newStatus);
                            }
                          }
                        },
                      ),
                    ),
                  ],
                ),
              ],
            ),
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
        content: TextField(controller: reasonCtrl, decoration: const InputDecoration(labelText: 'Reason for cancellation'), maxLines: 3),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Back')),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.error),
            onPressed: () {
              context.read<OrderProvider>().updateOrderStatus(order.id, 'Cancelled', cancelReason: reasonCtrl.text);
              Navigator.pop(context);
            },
            child: const Text('Cancel Order'),
          ),
        ],
      ),
    );
  }

  Color _getStatusColor(String s) {
    switch (s) { case 'Pending': return AppColors.statusPending; case 'Packed': return AppColors.statusPacked; case 'Shipped': return AppColors.statusShipped; case 'Delivered': return AppColors.statusDelivered; case 'Cancelled': return AppColors.statusCancelled; default: return AppColors.textSecondary; }
  }

  IconData _getStatusIcon(String s) {
    switch (s) { case 'Pending': return Icons.access_time; case 'Packed': return Icons.inventory_2; case 'Shipped': return Icons.local_shipping; case 'Delivered': return Icons.check_circle; case 'Cancelled': return Icons.cancel; default: return Icons.info; }
  }
}
