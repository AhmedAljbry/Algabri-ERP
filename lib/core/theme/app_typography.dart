import 'package:flutter/material.dart';

/// Typography hierarchy tailored for bilingual Arabic/English financial UIs.
/// Uses tabular figures for aligned accounting numbers and balances.
class AppTypography {
  AppTypography._();

  static const String uiFontFamily = 'Tahoma';

  static TextTheme buildTextTheme({
    required Color primaryText,
    required Color secondaryText,
  }) {
    return TextTheme(
      displaySmall: TextStyle(
        fontFamily: uiFontFamily,
        fontSize: 28,
        fontWeight: FontWeight.w700,
        color: primaryText,
        height: 1.25,
        fontFeatures: const [FontFeature.tabularFigures()],
      ),
      headlineMedium: TextStyle(
        fontFamily: uiFontFamily,
        fontSize: 22,
        fontWeight: FontWeight.w700,
        color: primaryText,
        height: 1.3,
      ),
      titleLarge: TextStyle(
        fontFamily: uiFontFamily,
        fontSize: 18,
        fontWeight: FontWeight.w700,
        color: primaryText,
        height: 1.35,
      ),
      titleMedium: TextStyle(
        fontFamily: uiFontFamily,
        fontSize: 15,
        fontWeight: FontWeight.w600,
        color: primaryText,
        height: 1.4,
      ),
      titleSmall: TextStyle(
        fontFamily: uiFontFamily,
        fontSize: 13,
        fontWeight: FontWeight.w600,
        color: primaryText,
        height: 1.4,
      ),
      bodyLarge: TextStyle(
        fontFamily: uiFontFamily,
        fontSize: 15,
        fontWeight: FontWeight.w400,
        color: primaryText,
        height: 1.5,
      ),
      bodyMedium: TextStyle(
        fontFamily: uiFontFamily,
        fontSize: 13.5,
        fontWeight: FontWeight.w400,
        color: primaryText,
        height: 1.45,
      ),
      bodySmall: TextStyle(
        fontFamily: uiFontFamily,
        fontSize: 12,
        fontWeight: FontWeight.w400,
        color: secondaryText,
        height: 1.4,
      ),
      labelLarge: TextStyle(
        fontFamily: uiFontFamily,
        fontSize: 14,
        fontWeight: FontWeight.w600,
        color: primaryText,
      ),
      labelMedium: TextStyle(
        fontFamily: uiFontFamily,
        fontSize: 12,
        fontWeight: FontWeight.w600,
        color: secondaryText,
      ),
      labelSmall: TextStyle(
        fontFamily: uiFontFamily,
        fontSize: 11,
        fontWeight: FontWeight.w500,
        color: secondaryText,
      ),
    );
  }

  /// Tabular financial figure style for KPI cards, ledger balances, and totals.
  static TextStyle financialFigure(
    BuildContext context, {
    double fontSize = 20,
    FontWeight fontWeight = FontWeight.w700,
    Color? color,
  }) {
    return TextStyle(
      fontFamily: uiFontFamily,
      fontSize: fontSize,
      fontWeight: fontWeight,
      color: color ?? Theme.of(context).colorScheme.onSurface,
      fontFeatures: const [FontFeature.tabularFigures()],
      height: 1.2,
    );
  }

  /// Table header style for financial reports and ledgers.
  static TextStyle tableHeader(BuildContext context) {
    return TextStyle(
      fontFamily: uiFontFamily,
      fontSize: 12.5,
      fontWeight: FontWeight.w700,
      color: Theme.of(context).colorScheme.onSurfaceVariant,
    );
  }

  /// Table cell style with tabular numbers.
  static TextStyle tableCell(BuildContext context, {bool bold = false}) {
    return TextStyle(
      fontFamily: uiFontFamily,
      fontSize: 13,
      fontWeight: bold ? FontWeight.w700 : FontWeight.w400,
      color: Theme.of(context).colorScheme.onSurface,
      fontFeatures: const [FontFeature.tabularFigures()],
    );
  }
}
