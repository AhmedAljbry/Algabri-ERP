import 'package:flutter/material.dart';
import 'app_colors.dart';
import 'app_radius.dart';
import 'app_typography.dart';

/// Material 3 Design System for Algabri ERP (Light & Dark Themes).
class AppTheme {
  AppTheme._();

  static ThemeData get lightTheme => _buildTheme(Brightness.light);
  static ThemeData get darkTheme => _buildTheme(Brightness.dark);

  static ThemeData _buildTheme(Brightness brightness) {
    final isDark = brightness == Brightness.dark;

    final background =
        isDark ? AppColors.darkBackground : AppColors.lightBackground;
    final surface = isDark ? AppColors.darkSurface : AppColors.lightSurface;
    final elevatedSurface =
        isDark ? AppColors.darkElevatedSurface : AppColors.lightElevatedSurface;
    final primaryText =
        isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary;
    final secondaryText =
        isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary;
    final border = isDark ? AppColors.darkBorder : AppColors.lightBorder;
    final divider = isDark ? AppColors.darkDivider : AppColors.lightDivider;
    final primaryAction =
        isDark ? AppColors.darkPrimaryAction : AppColors.royalBlue;
    final accent = isDark ? AppColors.darkAccent : AppColors.accentEmerald;

    final colorScheme = ColorScheme(
      brightness: brightness,
      primary: primaryAction,
      onPrimary: isDark ? AppColors.primaryNavy : Colors.white,
      primaryContainer: isDark
          ? AppColors.royalBlue.withValues(alpha: 0.22)
          : AppColors.primaryLight,
      onPrimaryContainer:
          isDark ? AppColors.darkTextPrimary : AppColors.primaryNavy,
      secondary: accent,
      onSecondary: isDark ? AppColors.primaryNavy : Colors.white,
      secondaryContainer: accent.withValues(alpha: isDark ? 0.18 : 0.12),
      onSecondaryContainer: isDark ? AppColors.darkAccent : AppColors.success,
      tertiary: AppColors.primaryNavy,
      onTertiary: Colors.white,
      error: isDark ? const Color(0xFFF87171) : AppColors.danger,
      onError: isDark ? AppColors.primaryNavy : Colors.white,
      surface: surface,
      onSurface: primaryText,
      onSurfaceVariant: secondaryText,
      surfaceContainerLowest: background,
      surfaceContainerLow: surface,
      surfaceContainer: elevatedSurface,
      surfaceContainerHigh: elevatedSurface,
      surfaceContainerHighest:
          isDark ? const Color(0xFF334155) : const Color(0xFFE2E8F0),
      outline: border,
      outlineVariant: divider,
    );

    final textTheme = AppTypography.buildTextTheme(
      primaryText: primaryText,
      secondaryText: secondaryText,
    );

    final inputBorder = OutlineInputBorder(
      borderRadius: AppRadius.mdAll,
      borderSide: BorderSide(color: border, width: 1),
    );

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: background,
      fontFamily: AppTypography.uiFontFamily,
      textTheme: textTheme,
      appBarTheme: AppBarTheme(
        backgroundColor: surface,
        foregroundColor: primaryText,
        elevation: 0,
        scrolledUnderElevation: 0.5,
        surfaceTintColor: Colors.transparent,
        centerTitle: false,
        iconTheme: IconThemeData(color: primaryText, size: 22),
        titleTextStyle: textTheme.titleLarge?.copyWith(color: primaryText),
      ),
      cardTheme: CardThemeData(
        color: surface,
        elevation: 0,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: AppRadius.lgAll,
          side: BorderSide(color: border, width: 1),
        ),
        margin: EdgeInsets.zero,
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: surface,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: AppRadius.xlAll,
          side: BorderSide(color: border, width: 1),
        ),
        titleTextStyle: textTheme.titleLarge,
        contentTextStyle: textTheme.bodyMedium,
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: surface,
        surfaceTintColor: Colors.transparent,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
      ),
      dividerTheme: DividerThemeData(
        color: divider,
        thickness: 1,
        space: 1,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: isDark ? elevatedSurface : Colors.white,
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
        border: inputBorder,
        enabledBorder: inputBorder,
        focusedBorder: OutlineInputBorder(
          borderRadius: AppRadius.mdAll,
          borderSide: BorderSide(color: primaryAction, width: 1.5),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: AppRadius.mdAll,
          borderSide: BorderSide(color: colorScheme.error, width: 1.2),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: AppRadius.mdAll,
          borderSide: BorderSide(color: colorScheme.error, width: 1.5),
        ),
        labelStyle: TextStyle(color: secondaryText, fontSize: 13.5),
        hintStyle: TextStyle(
          color: secondaryText.withValues(alpha: 0.7),
          fontSize: 13.5,
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: primaryAction,
          foregroundColor: isDark ? AppColors.primaryNavy : Colors.white,
          elevation: 0,
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 13),
          shape: RoundedRectangleBorder(borderRadius: AppRadius.mdAll),
          textStyle: const TextStyle(
            fontFamily: AppTypography.uiFontFamily,
            fontSize: 14,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: primaryAction,
          foregroundColor: isDark ? AppColors.primaryNavy : Colors.white,
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 13),
          shape: RoundedRectangleBorder(borderRadius: AppRadius.mdAll),
          textStyle: const TextStyle(
            fontFamily: AppTypography.uiFontFamily,
            fontSize: 14,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: primaryText,
          side: BorderSide(color: border),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          shape: RoundedRectangleBorder(borderRadius: AppRadius.mdAll),
          textStyle: const TextStyle(
            fontFamily: AppTypography.uiFontFamily,
            fontSize: 14,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: primaryAction,
          shape: RoundedRectangleBorder(borderRadius: AppRadius.smAll),
          textStyle: const TextStyle(
            fontFamily: AppTypography.uiFontFamily,
            fontSize: 13.5,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      tabBarTheme: TabBarThemeData(
        labelColor: primaryAction,
        unselectedLabelColor: secondaryText,
        indicatorColor: primaryAction,
        dividerColor: divider,
      ),
      chipTheme: ChipThemeData(
        backgroundColor: elevatedSurface,
        selectedColor: primaryAction.withValues(alpha: 0.14),
        side: BorderSide(color: border),
        shape: RoundedRectangleBorder(borderRadius: AppRadius.smAll),
        labelStyle: textTheme.labelMedium!,
      ),
      listTileTheme: ListTileThemeData(
        iconColor: primaryAction,
        textColor: primaryText,
        shape: RoundedRectangleBorder(borderRadius: AppRadius.mdAll),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: surface,
        indicatorColor: primaryAction.withValues(alpha: isDark ? 0.22 : 0.12),
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return TextStyle(
            fontFamily: AppTypography.uiFontFamily,
            fontSize: 11.5,
            fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
            color: selected ? primaryAction : secondaryText,
          );
        }),
        iconTheme: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return IconThemeData(
            color: selected ? primaryAction : secondaryText,
            size: 22,
          );
        }),
      ),
      navigationRailTheme: NavigationRailThemeData(
        backgroundColor: surface,
        indicatorColor: primaryAction.withValues(alpha: isDark ? 0.22 : 0.12),
        selectedIconTheme: IconThemeData(color: primaryAction, size: 22),
        unselectedIconTheme: IconThemeData(color: secondaryText, size: 22),
        selectedLabelTextStyle: TextStyle(
          fontFamily: AppTypography.uiFontFamily,
          fontSize: 12,
          fontWeight: FontWeight.w700,
          color: primaryAction,
        ),
        unselectedLabelTextStyle: TextStyle(
          fontFamily: AppTypography.uiFontFamily,
          fontSize: 12,
          fontWeight: FontWeight.w500,
          color: secondaryText,
        ),
      ),
      dataTableTheme: DataTableThemeData(
        headingRowColor: WidgetStateProperty.all(elevatedSurface),
        headingTextStyle: textTheme.labelMedium?.copyWith(
          fontWeight: FontWeight.w700,
          color: primaryText,
        ),
        dataTextStyle: textTheme.bodyMedium?.copyWith(
          fontFeatures: const [FontFeature.tabularFigures()],
        ),
        dividerThickness: 1,
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: isDark ? elevatedSurface : AppColors.primaryNavy,
        contentTextStyle: const TextStyle(
          fontFamily: AppTypography.uiFontFamily,
          color: Colors.white,
          fontSize: 13.5,
        ),
        shape: RoundedRectangleBorder(borderRadius: AppRadius.mdAll),
      ),
    );
  }

  /// Reusable card box shadow for clean financial UI elevation
  static List<BoxShadow> get cardShadow => [
        BoxShadow(
          color: const Color(0xFF0F172A).withValues(alpha: 0.04),
          blurRadius: 12,
          offset: const Offset(0, 3),
          spreadRadius: 0,
        ),
      ];

  /// Subtle header shadow
  static List<BoxShadow> get headerShadow => [
        BoxShadow(
          color: const Color(0xFF0F172A).withValues(alpha: 0.08),
          blurRadius: 20,
          offset: const Offset(0, 8),
        ),
      ];
}
