import 'package:flutter/material.dart';
import '../theme/app_settings_controller.dart';

/// Lightweight bilingual (Arabic / English) string dictionary for Algabri ERP.
class AppStrings {
  AppStrings._();

  static bool isArabic(BuildContext context) =>
      AppSettingsController.instance.isArabic;

  static String t(BuildContext context, String ar, String en) =>
      isArabic(context) ? ar : en;

  // Navigation
  static String navHome(BuildContext c) => t(c, 'الرئيسية', 'Home');
  static String navAccounts(BuildContext c) => t(c, 'الحسابات', 'Accounts');
  static String navInvoices(BuildContext c) => t(c, 'الفواتير', 'Invoices');
  static String navReports(BuildContext c) => t(c, 'التقارير', 'Reports');
  static String navSettings(BuildContext c) => t(c, 'الإعدادات', 'Settings');

  // Dashboard
  static String welcome(BuildContext c) => t(c, 'مرحباً بك', 'Welcome back');
  static String financialOverview(BuildContext c) =>
      t(c, 'الملخص المالي', 'Financial Overview');
  static String totalRevenue(BuildContext c) =>
      t(c, 'إجمالي الإيرادات', 'Total Revenue');
  static String totalExpenses(BuildContext c) =>
      t(c, 'إجمالي المصروفات', 'Total Expenses');
  static String netProfit(BuildContext c) => t(c, 'صافي الربح', 'Net Profit');
  static String cashAndBanks(BuildContext c) =>
      t(c, 'النقدية والبنوك', 'Cash & Banks');
  static String outstandingInvoices(BuildContext c) =>
      t(c, 'فواتير مستحقة', 'Outstanding Invoices');
  static String quickActions(BuildContext c) =>
      t(c, 'إجراءات سريعة', 'Quick Actions');
  static String recentTransactions(BuildContext c) =>
      t(c, 'آخر العمليات', 'Recent Transactions');
  static String selectOrganization(BuildContext c) =>
      t(c, 'تبديل المؤسسة', 'Switch Organization');
  static String offlineReady(BuildContext c) =>
      t(c, 'يعمل محلياً بدون إنترنت', 'Offline Ready');

  // Settings & Appearance
  static String appearance(BuildContext c) =>
      t(c, 'المظهر واللغة', 'Appearance & Language');
  static String themeMode(BuildContext c) => t(c, 'سمة التطبيق', 'Theme Mode');
  static String lightMode(BuildContext c) => t(c, 'الوضع الفاتح', 'Light');
  static String darkMode(BuildContext c) => t(c, 'الوضع الداكن', 'Dark');
  static String systemMode(BuildContext c) => t(c, 'تلقائي (النظام)', 'System');
  static String language(BuildContext c) => t(c, 'اللغة', 'Language');
  static String arabicLang(BuildContext c) => 'العربية';
  static String englishLang(BuildContext c) => 'English';
}
