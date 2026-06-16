import 'package:flutter/material.dart';

class AppColors {
  static const Color primary = Color(0xFF16a34a);
  static const Color primaryDark = Color(0xFF15803d);
  static const Color primaryLight = Color(0xFF4ade80);
  static const Color secondary = Color(0xFF059669);
  static const Color accent = Color(0xFF10b981);
  static const Color success = Color(0xFF22c55e);
  static const Color warning = Color(0xFFf59e0b);
  static const Color danger = Color(0xFFef4444);
  static const Color info = Color(0xFF3b82f6);

  static const Color bgPrimary = Color(0xFFffffff);
  static const Color bgSecondary = Color(0xFFf9fafb);
  static const Color bgDark = Color(0xFF0f172a);

  static const Color textPrimary = Color(0xFF0f172a);
  static const Color textSecondary = Color(0xFF475569);
  static const Color textMuted = Color(0xFF94a3b8);

  static const Color white = Color(0xFFffffff);
  static const Color black = Color(0xFF000000);

  static const Color gray50 = Color(0xFFf8fafc);
  static const Color gray100 = Color(0xFFf1f5f9);
  static const Color gray200 = Color(0xFFe2e8f0);
  static const Color gray300 = Color(0xFFcbd5e1);
  static const Color gray400 = Color(0xFF94a3b8);
  static const Color gray500 = Color(0xFF64748b);
  static const Color gray600 = Color(0xFF475569);
  static const Color gray700 = Color(0xFF334155);
  static const Color gray800 = Color(0xFF1e293b);
  static const Color gray900 = Color(0xFF0f172a);

  static const LinearGradient primaryGradient = LinearGradient(
    colors: [primary, secondary],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient heroGradient = LinearGradient(
    colors: [primary, secondary],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static Color roleColor(String role) {
    switch (role) {
      case 'admin':
        return danger;
      case 'joueur':
        return primary;
      case 'entraineur':
        return success;
      case 'club':
        return info;
      default:
        return gray500;
    }
  }

  static Color statusColor(String status) {
    switch (status) {
      case 'active':
        return success;
      case 'inactive':
        return gray400;
      case 'pending':
        return warning;
      case 'accepted':
        return success;
      case 'rejected':
        return danger;
      default:
        return gray500;
    }
  }
}
