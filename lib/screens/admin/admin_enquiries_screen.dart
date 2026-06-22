import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../core/constants/app_colors.dart';
import '../../core/utils/whatsapp_launcher.dart';
import '../../models/enquiry_model.dart';
import '../../services/firestore_service.dart';

class AdminEnquiriesScreen extends StatelessWidget {
  const AdminEnquiriesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final firestoreService = FirestoreService();
    return Scaffold(
      appBar: AppBar(title: const Text('Enquiries')),
      body: StreamBuilder<List<EnquiryModel>>(
        stream: firestoreService.streamEnquiries(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          final enquiries = snapshot.data ?? [];
          if (enquiries.isEmpty) {
            return const Center(child: Text('No enquiries yet'));
          }
          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: enquiries.length,
            itemBuilder: (context, index) {
              final e = enquiries[index];
              return Card(
                margin: const EdgeInsets.only(bottom: 8),
                child: ListTile(
                  leading: CircleAvatar(
                    backgroundColor: e.read ? AppColors.surfaceVariant : AppColors.primary,
                    child: Icon(e.read ? Icons.mail_outline : Icons.mark_email_unread, color: e.read ? AppColors.textLight : Colors.white, size: 20),
                  ),
                  title: Text(e.name, style: TextStyle(fontWeight: e.read ? FontWeight.w400 : FontWeight.w700)),
                  subtitle: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(e.message, maxLines: 2, overflow: TextOverflow.ellipsis),
                      const SizedBox(height: 4),
                      Text('📞 ${e.phone} • ${DateFormat('dd MMM, hh:mm a').format(e.createdAt)}', style: const TextStyle(fontSize: 11, color: AppColors.textLight)),
                    ],
                  ),
                  trailing: IconButton(
                    icon: const Icon(Icons.chat, color: AppColors.whatsappGreen),
                    onPressed: () {
                      WhatsappLauncher.openChat(phoneNumber: e.phone, message: 'Hi ${e.name}, regarding your enquiry at Suresh Handlooms...');
                    },
                  ),
                  onTap: () {
                    if (!e.read) firestoreService.markEnquiryRead(e.id);
                    _showEnquiryDetail(context, e);
                  },
                ),
              );
            },
          );
        },
      ),
    );
  }

  void _showEnquiryDetail(BuildContext context, EnquiryModel e) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text(e.name),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Phone: ${e.phone}'),
            const SizedBox(height: 8),
            Text('Message: ${e.message}'),
            if (e.productId.isNotEmpty) ...[const SizedBox(height: 8), Text('Product ID: ${e.productId}')],
            const SizedBox(height: 8),
            Text('Date: ${DateFormat('dd MMM yyyy, hh:mm a').format(e.createdAt)}'),
          ],
        ),
        actions: [TextButton(onPressed: () => Navigator.pop(context), child: const Text('Close'))],
      ),
    );
  }
}
