import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:intl/intl.dart';
import '../../core/constants/app_colors.dart';
import '../../providers/auth_provider.dart';
import '../../providers/order_provider.dart';
import '../../services/firestore_service.dart';
import '../../models/order_model.dart';

class AdminDashboardScreen extends StatefulWidget {
  const AdminDashboardScreen({super.key});
  @override
  State<AdminDashboardScreen> createState() => _AdminDashboardScreenState();
}

class _AdminDashboardScreenState extends State<AdminDashboardScreen> {
  final FirestoreService _firestoreService = FirestoreService();
  int _todayOrders = 0;
  double _totalRevenue = 0;
  int _pendingOrders = 0;
  int _lowStockCount = 0;
  Map<String, double> _salesByCategory = {};
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadDashboardData();
    context.read<OrderProvider>().streamAllOrders();
  }

  Future<void> _loadDashboardData() async {
    final now = DateTime.now();
    final startOfDay = DateTime(now.year, now.month, now.day);
    final startOfMonth = DateTime(now.year, now.month, 1);
    final results = await Future.wait([
      _firestoreService.getTodaysOrdersCount(),
      _firestoreService.getRevenue(startOfMonth, now),
      _firestoreService.getPendingOrdersCount(),
      _firestoreService.getLowStockProducts(),
      _firestoreService.getSalesByCategory(),
    ]);
    if (mounted) {
      setState(() {
        _todayOrders = results[0] as int;
        _totalRevenue = results[1] as double;
        _pendingOrders = results[2] as int;
        _lowStockCount = (results[3] as List).length;
        _salesByCategory = results[4] as Map<String, double>;
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Dashboard'),
        actions: [
          IconButton(icon: const Icon(Icons.refresh), onPressed: () {
            setState(() => _isLoading = true);
            _loadDashboardData();
          }),
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () => context.read<AuthProvider>().signOut(),
          ),
        ],
      ),
      drawer: _buildAdminDrawer(context),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: _loadDashboardData,
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildStatCards(),
                    const SizedBox(height: 24),
                    _buildSalesChart(),
                    const SizedBox(height: 24),
                    _buildRecentOrders(),
                  ],
                ),
              ),
            ),
    );
  }

  Widget _buildStatCards() {
    return GridView.count(
      crossAxisCount: 2,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisSpacing: 12, mainAxisSpacing: 12,
      childAspectRatio: 1.5,
      children: [
        _statCard("Today's Orders", '$_todayOrders', Icons.shopping_bag, AppColors.info),
        _statCard('Revenue', '₹${NumberFormat('#,##0').format(_totalRevenue)}', Icons.currency_rupee, AppColors.success),
        _statCard('Pending', '$_pendingOrders', Icons.pending_actions, AppColors.warning),
        _statCard('Low Stock', '$_lowStockCount', Icons.warning_amber, AppColors.error),
      ],
    );
  }

  Widget _statCard(String title, String value, IconData icon, Color color) {
    return Card(
      elevation: 3,
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(children: [
              Icon(icon, color: color, size: 24),
              const Spacer(),
              Container(
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Icon(Icons.trending_up, color: color, size: 16),
              ),
            ]),
            Text(value, style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: color)),
            Text(title, style: const TextStyle(fontSize: 12, color: AppColors.textSecondary)),
          ],
        ),
      ),
    );
  }

  Widget _buildSalesChart() {
    if (_salesByCategory.isEmpty) {
      return Card(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Center(child: Text('No sales data yet', style: TextStyle(color: AppColors.textLight))),
        ),
      );
    }
    final entries = _salesByCategory.entries.toList();
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Sales by Category', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 16),
            SizedBox(
              height: 200,
              child: BarChart(
                BarChartData(
                  barGroups: entries.asMap().entries.map((entry) {
                    return BarChartGroupData(x: entry.key, barRods: [
                      BarChartRodData(
                        toY: entry.value.value,
                        color: AppColors.primary,
                        width: 20,
                        borderRadius: const BorderRadius.vertical(top: Radius.circular(4)),
                      ),
                    ]);
                  }).toList(),
                  titlesData: FlTitlesData(
                    leftTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                    rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                    topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                    bottomTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        getTitlesWidget: (value, meta) {
                          final idx = value.toInt();
                          if (idx >= 0 && idx < entries.length) {
                            return Padding(
                              padding: const EdgeInsets.only(top: 8),
                              child: Text(entries[idx].key.substring(0, entries[idx].key.length > 5 ? 5 : entries[idx].key.length),
                                  style: const TextStyle(fontSize: 10)),
                            );
                          }
                          return const Text('');
                        },
                      ),
                    ),
                  ),
                  gridData: const FlGridData(show: false),
                  borderData: FlBorderData(show: false),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRecentOrders() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Recent Orders', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
        const SizedBox(height: 12),
        Consumer<OrderProvider>(
          builder: (context, orderProvider, _) {
            final recentOrders = orderProvider.orders.take(5).toList();
            if (recentOrders.isEmpty) {
              return const Card(child: Padding(padding: EdgeInsets.all(32), child: Center(child: Text('No orders yet'))));
            }
            return Column(
              children: recentOrders.map((order) => _buildOrderTile(order)).toList(),
            );
          },
        ),
      ],
    );
  }

  Widget _buildOrderTile(OrderModel order) {
    return Card(
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: _getStatusColor(order.status).withValues(alpha: 0.1),
          child: Icon(_getStatusIcon(order.status), color: _getStatusColor(order.status), size: 20),
        ),
        title: Text(order.customerName.isNotEmpty ? order.customerName : 'Order #${order.id.substring(0, 6)}'),
        subtitle: Text('₹${order.totalAmount.toStringAsFixed(0)} • ${DateFormat('dd MMM, hh:mm a').format(order.createdAt)}'),
        trailing: DropdownButton<String>(
          value: order.status,
          underline: const SizedBox.shrink(),
          items: OrderModel.allStatuses.map((s) => DropdownMenuItem(value: s, child: Text(s, style: TextStyle(fontSize: 13, color: _getStatusColor(s))))).toList(),
          onChanged: (newStatus) {
            if (newStatus != null && newStatus != order.status) {
              context.read<OrderProvider>().updateOrderStatus(order.id, newStatus);
            }
          },
        ),
      ),
    );
  }

  Color _getStatusColor(String status) {
    switch (status) {
      case 'Pending': return AppColors.statusPending;
      case 'Packed': return AppColors.statusPacked;
      case 'Shipped': return AppColors.statusShipped;
      case 'Delivered': return AppColors.statusDelivered;
      case 'Cancelled': return AppColors.statusCancelled;
      default: return AppColors.textSecondary;
    }
  }

  IconData _getStatusIcon(String status) {
    switch (status) {
      case 'Pending': return Icons.access_time;
      case 'Packed': return Icons.inventory_2;
      case 'Shipped': return Icons.local_shipping;
      case 'Delivered': return Icons.check_circle;
      case 'Cancelled': return Icons.cancel;
      default: return Icons.info;
    }
  }

  Widget _buildAdminDrawer(BuildContext context) {
    return Drawer(
      child: ListView(
        padding: EdgeInsets.zero,
        children: [
          DrawerHeader(
            decoration: const BoxDecoration(gradient: AppColors.primaryGradient),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                const Icon(Icons.storefront, color: AppColors.goldLight, size: 40),
                const SizedBox(height: 8),
                const Text('Admin Panel', style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold)),
                Text('Suresh Handlooms', style: TextStyle(color: Colors.white.withValues(alpha: 0.8), fontSize: 13)),
              ],
            ),
          ),
          _drawerItem(Icons.dashboard, 'Dashboard', '/admin/dashboard'),
          _drawerItem(Icons.inventory, 'Products', '/admin/products'),
          _drawerItem(Icons.add_box, 'Add Product', '/admin/products/add'),
          _drawerItem(Icons.receipt_long, 'Orders', '/admin/orders'),
          _drawerItem(Icons.mail, 'Enquiries', '/admin/enquiries'),
          _drawerItem(Icons.reviews, 'Reviews', '/admin/reviews'),
          _drawerItem(Icons.campaign, 'Promotions', '/admin/promotions'),
          _drawerItem(Icons.warehouse, 'Inventory', '/admin/inventory'),
          _drawerItem(Icons.settings, 'Settings', '/admin/settings'),
          const Divider(),
          ListTile(
            leading: const Icon(Icons.logout, color: AppColors.error),
            title: const Text('Logout', style: TextStyle(color: AppColors.error)),
            onTap: () => context.read<AuthProvider>().signOut(),
          ),
        ],
      ),
    );
  }

  Widget _drawerItem(IconData icon, String title, String route) {
    return ListTile(
      leading: Icon(icon, color: AppColors.primary),
      title: Text(title),
      onTap: () {
        Navigator.pop(context);
        Navigator.pushNamed(context, route);
      },
    );
  }
}
