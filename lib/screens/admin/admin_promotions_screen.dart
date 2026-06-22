import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:image_picker/image_picker.dart';
import '../../core/constants/app_colors.dart';
import '../../models/promotion_model.dart';
import '../../services/firestore_service.dart';
import '../../services/storage_service.dart';
import '../../core/utils/image_compressor.dart';

class AdminPromotionsScreen extends StatefulWidget {
  const AdminPromotionsScreen({super.key});
  @override
  State<AdminPromotionsScreen> createState() => _AdminPromotionsScreenState();
}

class _AdminPromotionsScreenState extends State<AdminPromotionsScreen> {
  final FirestoreService _firestoreService = FirestoreService();
  final StorageService _storageService = StorageService();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Promotions')),
      floatingActionButton: FloatingActionButton(
        backgroundColor: AppColors.primary,
        onPressed: _showAddPromoDialog,
        child: const Icon(Icons.add, color: Colors.white),
      ),
      body: StreamBuilder<List<PromotionModel>>(
        stream: _firestoreService.streamPromotions(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          final promos = snapshot.data ?? [];
          if (promos.isEmpty) return const Center(child: Text('No promotions yet'));
          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: promos.length,
            itemBuilder: (context, index) {
              final promo = promos[index];
              return Card(
                margin: const EdgeInsets.only(bottom: 12),
                child: ListTile(
                  leading: CircleAvatar(
                    backgroundColor: promo.isRunning ? AppColors.success.withValues(alpha: 0.1) : AppColors.surfaceVariant,
                    child: Icon(Icons.campaign, color: promo.isRunning ? AppColors.success : AppColors.textLight),
                  ),
                  title: Text(promo.title),
                  subtitle: Text(
                    '${promo.discountPercent}% OFF • ${DateFormat('dd MMM').format(promo.startDate)} - ${DateFormat('dd MMM').format(promo.endDate)}',
                    style: const TextStyle(fontSize: 12),
                  ),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Switch(value: promo.active, activeColor: AppColors.success,
                        onChanged: (v) => _firestoreService.updatePromotion(promo.id, {'active': v})),
                      IconButton(icon: const Icon(Icons.delete, color: AppColors.error, size: 20),
                        onPressed: () => _firestoreService.deletePromotion(promo.id)),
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

  void _showAddPromoDialog() {
    final titleCtrl = TextEditingController();
    final discountCtrl = TextEditingController();
    final codeCtrl = TextEditingController();
    DateTime startDate = DateTime.now();
    DateTime endDate = DateTime.now().add(const Duration(days: 7));

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Add Promotion'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(controller: titleCtrl, decoration: const InputDecoration(labelText: 'Title')),
              const SizedBox(height: 8),
              TextField(controller: discountCtrl, decoration: const InputDecoration(labelText: 'Discount %'), keyboardType: TextInputType.number),
              const SizedBox(height: 8),
              TextField(controller: codeCtrl, decoration: const InputDecoration(labelText: 'Discount Code (optional)')),
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () async {
              final promo = PromotionModel(
                id: '',
                title: titleCtrl.text,
                discountCode: codeCtrl.text,
                discountPercent: int.tryParse(discountCtrl.text) ?? 0,
                startDate: startDate,
                endDate: endDate,
              );
              await _firestoreService.addPromotion(promo);
              if (ctx.mounted) Navigator.pop(ctx);
            },
            child: const Text('Add'),
          ),
        ],
      ),
    );
  }
}
