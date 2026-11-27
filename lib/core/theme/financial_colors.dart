import 'package:flutter/material.dart';

/// Financial semantic color tokens with light & dark mode contrast support.
class FinancialColors {
  FinancialColors._();

  static const Color success = Color(0xFF059669);
  static const Color revenue = Color(0xFF10B981);
  static const Color profit = Color(0xFF059669);
  static const Color expense = Color(0xFFDC2626);
  static const Color loss = Color(0xFFDC2626);
  static const Color warning = Color(0xFFF59E0B);
  static const Color information = Color(0xFF3B82F6);
  static const Color pending = Color(0xFFD97706);

  // Dark-mode accessible foreground equivalents
  static const Color darkSuccess = Color(0xFF34D399);
  static const Color darkExpense = Color(0xFFF87171);
  static const Color darkWarning = Color(0xFFFBBF24);
  static const Color darkInformation = Color(0xFF60A5FA);

  static Color foreground(BuildContext context, Color lightColor) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    if (!isDark) return lightColor;
    if (lightColor == success ||
        lightColor == revenue ||
        lightColor == profit) {
      return darkSuccess;
    }
    if (lightColor == expense || lightColor == loss) {
      return darkExpense;
    }
    if (lightColor == warning || lightColor == pending) {
      return darkWarning;
    }
    if (lightColor == information) {
      return darkInformation;
    }
    return lightColor;
  }

  static Color tint(BuildContext context, Color baseColor) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return baseColor.withValues(alpha: isDark ? 0.16 : 0.10);
  }
}
