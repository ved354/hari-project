import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../core/constants/app_colors.dart';
import '../../providers/auth_provider.dart';
import '../../providers/order_provider.dart';

class OrderHistoryScreen extends StatefulWidget {
  const OrderHistoryScreen({super.key});
  @override
  State<OrderHistoryScreen> createState() => _OrderHistoryScreenState();
}

class _OrderHistoryScreenState extends State<OrderHistoryScreen> {
  @override
  void initState() {
    super.initState();
    final auth = context.read<AuthProvider>();
    if (auth.userId != null) {
      context.read<OrderProvider>().streamUserOrders(auth.userId!);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('My Orders')),
      body: Consumer<OrderProvider>(
        builder: (context, provider, _) {
          final orders = provider.userOrders;
          if (orders.isEmpty) {
            return Center(child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
              const Icon(Icons.receipt_long, size: 80, color: AppColors.textLight),
              const SizedBox(height: 16),
              const Text('No orders yet', style: TextStyle(fontSize: 18, color: AppColors.textSecondary)),
            ]));
          }
          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: orders.length,
            itemBuilder: (context, index) {
              final order = orders[index];
              return Card(
                margin: const EdgeInsets.only(bottom: 12),
                child: ListTile(
                  leading: CircleAvatar(
                    backgroundColor: _getStatusColor(order.status).withValues(alpha: 0.15),
                    child: Icon(_getStatusIcon(order.status), color: _getStatusColor(order.status), size: 20),
                  ),
                  title: Text('Order #${order.id.substring(0, 8)}'),
                  subtitle: Text('₹${order.totalAmount.toStringAsFixed(0)} • ${DateFormat('dd MMM yyyy').format(order.createdAt)}'),
                  trailing: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(color: _getStatusColor(order.status).withValues(alpha: 0.1), borderRadius: BorderRadius.circular(8)),
                    child: Text(order.status, style: TextStyle(color: _getStatusColor(order.status), fontSize: 12, fontWeight: FontWeight.w600)),
                  ),
                  onTap: () => Navigator.pushNamed(context, '/order/${order.id}'),
                ),
              );
            },
          );
        },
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
