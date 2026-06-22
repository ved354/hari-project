import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_strings.dart';
import '../../providers/settings_provider.dart';

class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('About Us')),
      body: Consumer<SettingsProvider>(
        builder: (context, settings, _) {
          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Hero section
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(gradient: AppColors.primaryGradient, borderRadius: BorderRadius.circular(16)),
                  child: Column(children: [
                    const Icon(Icons.storefront, color: AppColors.goldLight, size: 48),
                    const SizedBox(height: 12),
                    Text(settings.shopName, textAlign: TextAlign.center, style: const TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 4),
                    const Text('Tradition Woven with Love', style: TextStyle(color: AppColors.goldLight, fontSize: 14, fontStyle: FontStyle.italic)),
                  ]),
                ),
                const SizedBox(height: 24),

                // Story
                const Text('Our Story', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: AppColors.primary)),
                const SizedBox(height: 8),
                const Text(AppStrings.aboutStory, style: TextStyle(fontSize: 15, height: 1.6, color: AppColors.textSecondary)),
                const SizedBox(height: 24),

                // Contact info
                _infoTile(Icons.phone, 'Phone', settings.phone),
                _infoTile(Icons.location_on, 'Address', settings.address),
                _infoTile(Icons.access_time, 'Working Hours', settings.workingHours),
                const SizedBox(height: 24),

                // Why Choose Us
                if (settings.whyChooseUs.isNotEmpty) ...[
                  const Text('Why Choose Us', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: AppColors.primary)),
                  const SizedBox(height: 12),
                  ...settings.whyChooseUs.map((item) => Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      const Icon(Icons.check_circle, color: AppColors.gold, size: 20),
                      const SizedBox(width: 8),
                      Expanded(child: Text(item.toString(), style: const TextStyle(fontSize: 14))),
                    ]),
                  )),
                ],
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _infoTile(IconData icon, String label, String value) {
    if (value.isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Icon(icon, color: AppColors.primary, size: 20),
        const SizedBox(width: 12),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(label, style: const TextStyle(fontSize: 12, color: AppColors.textLight)),
          Text(value, style: const TextStyle(fontSize: 15)),
        ])),
      ]),
    );
  }
}
