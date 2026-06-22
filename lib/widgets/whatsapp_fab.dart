import 'package:flutter/material.dart';
import '../core/constants/app_colors.dart';
import '../core/utils/whatsapp_launcher.dart';

/// Floating WhatsApp button — visible on every screen
class WhatsappFab extends StatelessWidget {
  final String whatsappNumber;
  final String? message;

  const WhatsappFab({
    super.key,
    required this.whatsappNumber,
    this.message,
  });

  @override
  Widget build(BuildContext context) {
    if (whatsappNumber.isEmpty) return const SizedBox.shrink();

    return FloatingActionButton(
      heroTag: 'whatsapp_fab',
      backgroundColor: AppColors.whatsappGreen,
      onPressed: () {
        WhatsappLauncher.openChat(
          phoneNumber: whatsappNumber,
          message: message ?? 'Hi! I am interested in your sarees.',
        );
      },
      child: const Icon(Icons.chat, color: Colors.white, size: 28),
    );
  }
}
