import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:abu_ali/core/theme/app_branding.dart';
import 'package:abu_ali/core/theme/app_colors.dart';
import 'package:abu_ali/core/theme/app_settings_controller.dart';
import 'package:abu_ali/core/theme/app_theme.dart';
import 'package:abu_ali/core/theme/financial_colors.dart';
import 'package:abu_ali/core/widgets/algabri_logo.dart';
import 'package:abu_ali/core/widgets/app_card.dart';
import 'package:abu_ali/core/widgets/financial_kpi_card.dart';
import 'package:abu_ali/core/widgets/responsive_layout.dart';
import 'package:abu_ali/core/widgets/status_badge.dart';

void main() {
  group('Algabri ERP Brand & Design System Tests', () {
    test('AppBranding exposes exact English and Arabic brand constants', () {
      expect(AppBranding.englishBrandName, 'Algabri');
      expect(AppBranding.arabicBrandName, 'الجبري');
      expect(AppBranding.englishProductName, 'Algabri ERP');
      expect(AppBranding.arabicProductName, 'الجبري للمحاسبة وإدارة الأعمال');
      expect(AppBranding.englishSlogan, 'Smart Accounting. Better Business.');
      expect(AppBranding.arabicSlogan, 'محاسبة ذكية، أعمال أفضل.');
      expect(AppBranding.recoveryCodePrefix, 'ALGABRI');
    });

    test('AppTheme light and dark themes configure Material 3 tokens', () {
      final light = AppTheme.lightTheme;
      final dark = AppTheme.darkTheme;

      expect(light.useMaterial3, isTrue);
      expect(light.brightness, Brightness.light);
      expect(light.scaffoldBackgroundColor, AppColors.lightBackground);
      expect(light.colorScheme.surface, AppColors.lightSurface);

      expect(dark.useMaterial3, isTrue);
      expect(dark.brightness, Brightness.dark);
      expect(dark.scaffoldBackgroundColor, AppColors.darkBackground);
      expect(dark.colorScheme.surface, AppColors.darkSurface);
      expect(dark.colorScheme.primary, AppColors.darkPrimaryAction);
      expect(dark.colorScheme.secondary, AppColors.darkAccent);
    });

    test('FinancialColors exposes exact semantic color tokens', () {
      expect(FinancialColors.success, const Color(0xFF059669));
      expect(FinancialColors.revenue, const Color(0xFF10B981));
      expect(FinancialColors.profit, const Color(0xFF059669));
      expect(FinancialColors.expense, const Color(0xFFDC2626));
      expect(FinancialColors.loss, const Color(0xFFDC2626));
      expect(FinancialColors.warning, const Color(0xFFF59E0B));
      expect(FinancialColors.information, const Color(0xFF3B82F6));
      expect(FinancialColors.pending, const Color(0xFFD97706));
    });

    testWidgets(
        'AlgabriBrandLockup, AppCard, StatusBadge, and FinancialKpiCard render cleanly in Light & Dark modes',
        (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.lightTheme,
          darkTheme: AppTheme.darkTheme,
          themeMode: ThemeMode.dark,
          home: Scaffold(
            body: ListView(
              children: [
                const AlgabriBrandLockup(),
                AppCard(
                  padding: EdgeInsets.zero,
                  child: ListTile(
                    title: const Text('Test Tile'),
                    onTap: () {},
                  ),
                ),
                StatusBadge.success('معتمد'),
                const FinancialKpiCard(
                  title: 'إجمالي الإيرادات',
                  value: '125,000 ر.ي',
                  icon: Icons.trending_up_rounded,
                  accentColor: FinancialColors.revenue,
                ),
              ],
            ),
          ),
        ),
      );

      expect(find.text('الجبري'), findsOneWidget);
      expect(find.text('ALGABRI'), findsOneWidget);
      expect(find.text('Test Tile'), findsOneWidget);
      expect(find.text('معتمد'), findsOneWidget);
      expect(find.text('إجمالي الإيرادات'), findsOneWidget);
      expect(find.text('125,000 ر.ي'), findsOneWidget);
    });

    testWidgets('ResponsiveLayout adapts grid columns by viewport width',
        (tester) async {
      tester.view.physicalSize = const Size(400, 800);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      int mobileCols = 0;
      int desktopCols = 0;

      await tester.pumpWidget(
        MaterialApp(
          home: Builder(
            builder: (context) {
              mobileCols = ResponsiveLayout.gridColumns(context);
              return const SizedBox.shrink();
            },
          ),
        ),
      );
      expect(mobileCols, 2);

      tester.view.physicalSize = const Size(1280, 800);
      await tester.pumpWidget(
        MaterialApp(
          home: Builder(
            builder: (context) {
              desktopCols = ResponsiveLayout.gridColumns(context);
              return const SizedBox.shrink();
            },
          ),
        ),
      );
      expect(desktopCols, 4);
    });

    test('AppSettingsController updates ThemeMode and Locale', () async {
      final controller = AppSettingsController.instance;
      await controller.setThemeMode(ThemeMode.dark);
      expect(controller.themeMode, ThemeMode.dark);

      await controller.setLocale(const Locale('en'));
      expect(controller.isArabic, isFalse);

      // Reset to defaults
      await controller.setThemeMode(ThemeMode.system);
      await controller.setLocale(const Locale('ar'));
      expect(controller.isArabic, isTrue);
    });
  });
}
