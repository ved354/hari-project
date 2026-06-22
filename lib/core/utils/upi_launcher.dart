import 'package:url_launcher/url_launcher.dart';

/// UPI deep link launcher — opens GPay, PhonePe, or Paytm
/// No paid payment gateway needed
class UpiLauncher {
  UpiLauncher._();

  /// Build UPI intent URI
  static Uri buildUpiUri({
    required String upiId,
    required String name,
    required double amount,
    required String transactionNote,
    String? transactionRef,
  }) {
    final params = {
      'pa': upiId, // Payee VPA
      'pn': name, // Payee name
      'am': amount.toStringAsFixed(2), // Amount
      'tn': transactionNote, // Transaction note
      'cu': 'INR', // Currency
    };

    if (transactionRef != null) {
      params['tr'] = transactionRef; // Transaction reference
    }

    return Uri(
      scheme: 'upi',
      host: 'pay',
      queryParameters: params,
    );
  }

  /// Launch UPI payment intent
  static Future<bool> launchPayment({
    required String upiId,
    required String name,
    required double amount,
    required String transactionNote,
    String? transactionRef,
  }) async {
    final uri = buildUpiUri(
      upiId: upiId,
      name: name,
      amount: amount,
      transactionNote: transactionNote,
      transactionRef: transactionRef,
    );

    try {
      final canOpen = await canLaunchUrl(uri);
      if (canOpen) {
        return await launchUrl(uri, mode: LaunchMode.externalApplication);
      }
      return false;
    } catch (e) {
      return false;
    }
  }
}
