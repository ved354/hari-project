import 'package:flutter/material.dart';

/// App color palette — Traditional Indian aesthetic
/// Deep reds, gold, and ivory throughout
class AppColors {
  AppColors._();

  // Primary — Deep Red / Maroon
  static const Color primary = Color(0xFF8B1A1A);
  static const Color primaryDark = Color(0xFF5C0E0E);
  static const Color primaryLight = Color(0xFFB73333);

  // Secondary — Gold
  static const Color gold = Color(0xFFD4AF37);
  static const Color goldLight = Color(0xFFE8D080);
  static const Color goldDark = Color(0xFFB8960F);

  // Background — Ivory / Cream
  static const Color ivory = Color(0xFFFFFFF0);
  static const Color cream = Color(0xFFFFF8E7);
  static const Color background = Color(0xFFFAF5EE);

  // Surface
  static const Color surface = Color(0xFFFFFFFF);
  static const Color surfaceVariant = Color(0xFFF5EFEA);
  static const Color cardBackground = Color(0xFFFFFFFF);

  // Text
  static const Color textPrimary = Color(0xFF1A1A1A);
  static const Color textSecondary = Color(0xFF5A5A5A);
  static const Color textLight = Color(0xFF8A8A8A);
  static const Color textOnPrimary = Color(0xFFFFFFFF);
  static const Color textOnGold = Color(0xFF1A1A1A);

  // Status
  static const Color success = Color(0xFF2E7D32);
  static const Color warning = Color(0xFFF57F17);
  static const Color error = Color(0xFFC62828);
  static const Color info = Color(0xFF1565C0);

  // Order Status
  static const Color statusPending = Color(0xFFF57F17);
  static const Color statusPacked = Color(0xFF1565C0);
  static const Color statusShipped = Color(0xFF6A1B9A);
  static const Color statusDelivered = Color(0xFF2E7D32);
  static const Color statusCancelled = Color(0xFFC62828);

  // Misc
  static const Color divider = Color(0xFFE0D6CC);
  static const Color shimmerBase = Color(0xFFE0D6CC);
  static const Color shimmerHighlight = Color(0xFFF5EFEA);
  static const Color shadow = Color(0x1A000000);
  static const Color overlay = Color(0x80000000);
  static const Color whatsappGreen = Color(0xFF25D366);
  static const Color starYellow = Color(0xFFFFB300);

  // Gradient
  static const LinearGradient primaryGradient = LinearGradient(
    colors: [primary, primaryDark],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient goldGradient = LinearGradient(
    colors: [goldLight, gold, goldDark],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient heroGradient = LinearGradient(
    colors: [Color(0xCC8B1A1A), Color(0x008B1A1A)],
    begin: Alignment.bottomCenter,
    end: Alignment.topCenter,
  );
}
