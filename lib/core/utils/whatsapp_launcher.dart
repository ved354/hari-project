import 'package:url_launcher/url_launcher.dart';

/// WhatsApp launcher — opens wa.me chat with pre-filled message
/// No WhatsApp Business API cost needed
class WhatsappLauncher {
  WhatsappLauncher._();

  /// Open WhatsApp chat with a phone number and optional message
  /// [phoneNumber] — Include country code, e.g., '919876543210'
  static Future<bool> openChat({
    required String phoneNumber,
    String? message,
  }) async {
    // Clean phone number — remove spaces, dashes, plus
    final cleaned = phoneNumber.replaceAll(RegExp(r'[\s\-+]'), '');

    String url = 'https://wa.me/$cleaned';
    if (message != null && message.isNotEmpty) {
      url += '?text=${Uri.encodeComponent(message)}';
    }

    final uri = Uri.parse(url);
    try {
      return await launchUrl(uri, mode: LaunchMode.externalApplication);
    } catch (e) {
      return false;
    }
  }

  /// Share a product via WhatsApp
  static Future<bool> shareProduct({
    required String phoneNumber,
    required String productName,
    required double price,
    String? imageUrl,
  }) async {
    final message = StringBuffer();
    message.writeln('🎉 Check out this from Suresh Handlooms!');
    message.writeln('');
    message.writeln('🧵 *$productName*');
    message.writeln('💰 Price: ₹${price.toStringAsFixed(0)}');
    if (imageUrl != null) {
      message.writeln('');
      message.writeln('📸 $imageUrl');
    }
    message.writeln('');
    message.writeln('🛍️ Visit Suresh Handlooms and Weavers');

    return openChat(
      phoneNumber: phoneNumber,
      message: message.toString(),
    );
  }
}
