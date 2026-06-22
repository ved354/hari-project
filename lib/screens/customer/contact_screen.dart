import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../core/constants/app_colors.dart';
import '../../providers/settings_provider.dart';
import '../../models/enquiry_model.dart';
import '../../services/firestore_service.dart';

class ContactScreen extends StatefulWidget {
  const ContactScreen({super.key});
  @override
  State<ContactScreen> createState() => _ContactScreenState();
}

class _ContactScreenState extends State<ContactScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  final _messageCtrl = TextEditingController();
  bool _sending = false;

  @override
  void dispose() { _nameCtrl.dispose(); _phoneCtrl.dispose(); _messageCtrl.dispose(); super.dispose(); }

  Future<void> _submitEnquiry() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _sending = true);
    final enquiry = EnquiryModel(
      id: '', name: _nameCtrl.text.trim(), phone: _phoneCtrl.text.trim(), message: _messageCtrl.text.trim(),
    );
    await FirestoreService().submitEnquiry(enquiry);
    if (mounted) {
      setState(() => _sending = false);
      _nameCtrl.clear(); _phoneCtrl.clear(); _messageCtrl.clear();
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Enquiry sent! We will get back to you soon.')));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Contact Us')),
      body: Consumer<SettingsProvider>(
        builder: (context, settings, _) {
          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Contact cards
                Card(
                  child: ListTile(
                    leading: const Icon(Icons.phone, color: AppColors.primary),
                    title: const Text('Call Us'),
                    subtitle: Text(settings.phone.isNotEmpty ? settings.phone : 'Not available'),
                    onTap: settings.phone.isNotEmpty ? () => launchUrl(Uri.parse('tel:${settings.phone}')) : null,
                  ),
                ),
                Card(
                  child: ListTile(
                    leading: const Icon(Icons.location_on, color: AppColors.primary),
                    title: const Text('Visit Us'),
                    subtitle: Text(settings.address.isNotEmpty ? settings.address : 'Not available'),
                  ),
                ),
                Card(
                  child: ListTile(
                    leading: const Icon(Icons.access_time, color: AppColors.primary),
                    title: const Text('Working Hours'),
                    subtitle: Text(settings.workingHours.isNotEmpty ? settings.workingHours : 'Not available'),
                  ),
                ),
                const SizedBox(height: 24),

                // Map placeholder
                Container(
                  height: 200,
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: AppColors.surfaceVariant,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: AppColors.divider),
                  ),
                  child: const Center(child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                    Icon(Icons.map, size: 48, color: AppColors.textLight),
                    SizedBox(height: 8),
                    Text('Google Maps', style: TextStyle(color: AppColors.textLight)),
                    Text('Configure API key to enable', style: TextStyle(color: AppColors.textLight, fontSize: 11)),
                  ])),
                ),
                const SizedBox(height: 24),

                // Enquiry form
                const Text('Send Enquiry', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: AppColors.primary)),
                const SizedBox(height: 12),
                Form(
                  key: _formKey,
                  child: Column(children: [
                    TextFormField(controller: _nameCtrl, decoration: const InputDecoration(labelText: 'Your Name', prefixIcon: Icon(Icons.person)), validator: (v) => v!.isEmpty ? 'Required' : null),
                    const SizedBox(height: 12),
                    TextFormField(controller: _phoneCtrl, decoration: const InputDecoration(labelText: 'Phone Number', prefixIcon: Icon(Icons.phone)), keyboardType: TextInputType.phone, validator: (v) => v!.isEmpty ? 'Required' : null),
                    const SizedBox(height: 12),
                    TextFormField(controller: _messageCtrl, decoration: const InputDecoration(labelText: 'Message', prefixIcon: Icon(Icons.message)), maxLines: 4, validator: (v) => v!.isEmpty ? 'Required' : null),
                    const SizedBox(height: 16),
                    SizedBox(width: double.infinity, height: 50, child: ElevatedButton(
                      onPressed: _sending ? null : _submitEnquiry,
                      child: _sending ? const SizedBox(width: 24, height: 24, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white)) : const Text('Send Enquiry'),
                    )),
                  ]),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
