import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:image_picker/image_picker.dart';
import '../../core/constants/app_colors.dart';
import '../../providers/settings_provider.dart';
import '../../services/storage_service.dart';
import '../../core/utils/image_compressor.dart';

class AdminSettingsScreen extends StatefulWidget {
  const AdminSettingsScreen({super.key});
  @override
  State<AdminSettingsScreen> createState() => _AdminSettingsScreenState();
}

class _AdminSettingsScreenState extends State<AdminSettingsScreen> {
  final _phoneCtrl = TextEditingController();
  final _addressCtrl = TextEditingController();
  final _hoursCtrl = TextEditingController();
  final _upiCtrl = TextEditingController();
  final _whatsappCtrl = TextEditingController();
  final _taglineCtrl = TextEditingController();
  bool _initialized = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_initialized) {
      final settings = context.read<SettingsProvider>();
      _phoneCtrl.text = settings.phone;
      _addressCtrl.text = settings.address;
      _hoursCtrl.text = settings.workingHours;
      _upiCtrl.text = settings.upiId;
      _whatsappCtrl.text = settings.whatsappNumber;
      _taglineCtrl.text = settings.heroTagline;
      _initialized = true;
    }
  }

  @override
  void dispose() {
    _phoneCtrl.dispose(); _addressCtrl.dispose(); _hoursCtrl.dispose();
    _upiCtrl.dispose(); _whatsappCtrl.dispose(); _taglineCtrl.dispose();
    super.dispose();
  }

  Future<void> _saveSettings() async {
    final provider = context.read<SettingsProvider>();
    await provider.updateSettings({
      'phone': _phoneCtrl.text.trim(),
      'address': _addressCtrl.text.trim(),
      'workingHours': _hoursCtrl.text.trim(),
      'upiId': _upiCtrl.text.trim(),
      'whatsappNumber': _whatsappCtrl.text.trim(),
      'heroTagline': _taglineCtrl.text.trim(),
    });
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Settings saved!')));
    }
  }

  Future<void> _uploadHeroBanner() async {
    final picker = ImagePicker();
    final file = await picker.pickImage(source: ImageSource.gallery);
    if (file == null) return;
    final bytes = await file.readAsBytes();
    final compressed = await ImageCompressor.compress(bytes);
    if (compressed == null) return;
    final url = await StorageService().uploadHeroBanner(compressed);
    if (mounted) {
      await context.read<SettingsProvider>().updateSettings({'heroBannerUrl': url});
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Banner uploaded!')));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Shop Settings'),
        actions: [IconButton(icon: const Icon(Icons.save), onPressed: _saveSettings)],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _sectionTitle('Contact Information'),
            TextField(controller: _phoneCtrl, decoration: const InputDecoration(labelText: 'Phone Number', prefixIcon: Icon(Icons.phone))),
            const SizedBox(height: 12),
            TextField(controller: _addressCtrl, decoration: const InputDecoration(labelText: 'Address', prefixIcon: Icon(Icons.location_on)), maxLines: 3),
            const SizedBox(height: 12),
            TextField(controller: _hoursCtrl, decoration: const InputDecoration(labelText: 'Working Hours', prefixIcon: Icon(Icons.access_time))),
            const SizedBox(height: 24),

            _sectionTitle('Payment'),
            TextField(controller: _upiCtrl, decoration: const InputDecoration(labelText: 'UPI ID', prefixIcon: Icon(Icons.payment))),
            const SizedBox(height: 24),

            _sectionTitle('WhatsApp'),
            TextField(controller: _whatsappCtrl, decoration: const InputDecoration(labelText: 'WhatsApp Number (with country code)', prefixIcon: Icon(Icons.chat))),
            const SizedBox(height: 24),

            _sectionTitle('Hero Banner'),
            TextField(controller: _taglineCtrl, decoration: const InputDecoration(labelText: 'Tagline')),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity, height: 48,
              child: OutlinedButton.icon(
                icon: const Icon(Icons.upload),
                label: const Text('Upload Hero Banner Image'),
                onPressed: _uploadHeroBanner,
              ),
            ),
            const SizedBox(height: 32),

            SizedBox(
              width: double.infinity, height: 50,
              child: ElevatedButton(onPressed: _saveSettings, child: const Text('Save Settings')),
            ),
          ],
        ),
      ),
    );
  }

  Widget _sectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Text(title, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppColors.primary)),
    );
  }
}
