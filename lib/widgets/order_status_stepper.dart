import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../core/constants/app_colors.dart';
import '../models/order_model.dart';

/// Order status stepper — 4 steps: Ordered → Packed → Shipped → Delivered
class OrderStatusStepper extends StatelessWidget {
  final OrderModel order;

  const OrderStatusStepper({
    super.key,
    required this.order,
  });

  @override
  Widget build(BuildContext context) {
    final steps = [
      _StepData(
        title: 'Ordered',
        icon: Icons.receipt_long,
        status: 'Pending',
      ),
      _StepData(
        title: 'Packed',
        icon: Icons.inventory_2,
        status: 'Packed',
      ),
      _StepData(
        title: 'Shipped',
        icon: Icons.local_shipping,
        status: 'Shipped',
      ),
      _StepData(
        title: 'Delivered',
        icon: Icons.check_circle,
        status: 'Delivered',
      ),
    ];

    if (order.status == 'Cancelled') {
      return _buildCancelledView();
    }

    return Column(
      children: List.generate(steps.length, (index) {
        final step = steps[index];
        final isCompleted = order.statusIndex >= index;
        final isCurrent = order.statusIndex == index;
        final timestamp = _getTimestamp(step.status);

        return _buildStepRow(
          step: step,
          isCompleted: isCompleted,
          isCurrent: isCurrent,
          timestamp: timestamp,
          isLast: index == steps.length - 1,
        );
      }),
    );
  }

  Widget _buildStepRow({
    required _StepData step,
    required bool isCompleted,
    required bool isCurrent,
    DateTime? timestamp,
    required bool isLast,
  }) {
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Vertical line + circle
          SizedBox(
            width: 40,
            child: Column(
              children: [
                // Circle indicator
                Container(
                  width: 32,
                  height: 32,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: isCompleted
                        ? (isCurrent ? AppColors.primary : AppColors.success)
                        : AppColors.divider,
                    border: isCurrent
                        ? Border.all(color: AppColors.gold, width: 2)
                        : null,
                  ),
                  child: Icon(
                    step.icon,
                    size: 16,
                    color: isCompleted ? Colors.white : AppColors.textLight,
                  ),
                ),
                // Vertical line
                if (!isLast)
                  Expanded(
                    child: Container(
                      width: 2,
                      color: isCompleted ? AppColors.success : AppColors.divider,
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(width: 12),

          // Step details
          Expanded(
            child: Padding(
              padding: EdgeInsets.only(bottom: isLast ? 0 : 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    step.title,
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: isCurrent
                          ? FontWeight.w700
                          : FontWeight.w500,
                      color: isCompleted
                          ? AppColors.textPrimary
                          : AppColors.textLight,
                    ),
                  ),
                  if (timestamp != null)
                    Padding(
                      padding: const EdgeInsets.only(top: 2),
                      child: Text(
                        DateFormat('dd MMM yyyy, hh:mm a').format(timestamp),
                        style: const TextStyle(
                          fontSize: 12,
                          color: AppColors.textLight,
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCancelledView() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.error.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.error.withValues(alpha: 0.3)),
      ),
      child: Column(
        children: [
          const Icon(Icons.cancel, color: AppColors.error, size: 48),
          const SizedBox(height: 8),
          const Text(
            'Order Cancelled',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: AppColors.error,
            ),
          ),
          if (order.cancelReason.isNotEmpty) ...[
            const SizedBox(height: 8),
            Text(
              'Reason: ${order.cancelReason}',
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 14,
                color: AppColors.textSecondary,
              ),
            ),
          ],
        ],
      ),
    );
  }

  DateTime? _getTimestamp(String status) {
    if (status == 'Pending') return order.createdAt;
    return order.statusTimestamps?[status];
  }
}

class _StepData {
  final String title;
  final IconData icon;
  final String status;

  _StepData({
    required this.title,
    required this.icon,
    required this.status,
  });
}
