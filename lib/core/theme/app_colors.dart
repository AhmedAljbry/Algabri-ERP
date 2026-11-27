import 'package:flutter/material.dart';

/// Centralized color tokens for Algabri ERP (Light & Dark Material 3 system).
class AppColors {
  AppColors._();

  // ===========================================================================
  // Brand Colors
  // ===========================================================================
  /// Primary Navy (#0F172A)
  static const Color primaryNavy = Color(0xFF0F172A);

  /// Secondary Royal Blue (#2563EB)
  static const Color royalBlue = Color(0xFF2563EB);

  /// Accent Emerald (#10B981)
  static const Color accentEmerald = Color(0xFF10B981);

  // ===========================================================================
  // Light Theme Tokens
  // ===========================================================================
  static const Color lightBackground = Color(0xFFF8FAFC);
  static const Color lightSurface = Color(0xFFFFFFFF);
  static const Color lightElevatedSurface = Color(0xFFF1F5F9);
  static const Color lightTextPrimary = Color(0xFF1E293B);
  static const Color lightTextSecondary = Color(0xFF64748B);
  static const Color lightBorder = Color(0xFFE2E8F0);
  static const Color lightDivider = Color(0xFFE2E8F0);

  // ===========================================================================
  // Dark Theme Tokens
  // ===========================================================================
  static const Color darkBackground = Color(0xFF020617);
  static const Color darkSurface = Color(0xFF0F172A);
  static const Color darkElevatedSurface = Color(0xFF1E293B);
  static const Color darkTextPrimary = Color(0xFFF8FAFC);
  static const Color darkTextSecondary = Color(0xFF94A3B8);
  static const Color darkBorder = Color(0xFF334155);
  static const Color darkDivider = Color(0xFF1E293B);
  static const Color darkPrimaryAction = Color(0xFF60A5FA);
  static const Color darkAccent = Color(0xFF34D399);

  // ===========================================================================
  // Backward-Compatible Aliases & Semantic Shortcuts
  // ===========================================================================
  static const Color primary = royalBlue;
  static const Color secondary = Color(0xFF3B82F6);
  static const Color darkNavy = primaryNavy;

  static const Color background = lightBackground;
  static const Color surface = lightSurface;
  static const Color textPrimary = lightTextPrimary;
  static const Color textSecondary = lightTextSecondary;
  static const Color textMuted = Color(0xFF94A3B8);

  static const Color success = Color(0xFF059669);
  static const Color successLight = Color(0xFFECFDF5);
  static const Color warning = Color(0xFFF59E0B);
  static const Color warningLight = Color(0xFFFFFBEB);
  static const Color danger = Color(0xFFDC2626);
  static const Color dangerLight = Color(0xFFFEF2F2);
  static const Color info = Color(0xFF3B82F6);
  static const Color infoLight = Color(0xFFEFF6FF);

  static const Color border = lightBorder;
  static const Color divider = lightDivider;
  static const Color primaryLight = Color(0xFFEFF6FF);

  // ===========================================================================
  // Adaptive Context Helpers (Light/Dark aware)
  // ===========================================================================
  static bool isDark(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark;

  static Color backgroundOf(BuildContext context) =>
      isDark(context) ? darkBackground : lightBackground;

  static Color surfaceOf(BuildContext context) =>
      isDark(context) ? darkSurface : lightSurface;

  static Color elevatedSurfaceOf(BuildContext context) =>
      isDark(context) ? darkElevatedSurface : lightElevatedSurface;

  static Color textPrimaryOf(BuildContext context) =>
      isDark(context) ? darkTextPrimary : lightTextPrimary;

  static Color textSecondaryOf(BuildContext context) =>
      isDark(context) ? darkTextSecondary : lightTextSecondary;

  static Color borderOf(BuildContext context) =>
      isDark(context) ? darkBorder : lightBorder;

  static Color dividerOf(BuildContext context) =>
      isDark(context) ? darkDivider : lightDivider;

  static Color primaryActionOf(BuildContext context) =>
      isDark(context) ? darkPrimaryAction : royalBlue;

  static Color accentOf(BuildContext context) =>
      isDark(context) ? darkAccent : accentEmerald;
}
