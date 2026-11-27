import 'package:flutter/material.dart';
import 'app_settings_controller.dart';

/// Centralized brand identity and localization metadata for Algabri ERP.
class AppBranding {
  AppBranding._();

  // Core Brand Names
  static const String englishBrandName = 'Algabri';
  static const String arabicBrandName = 'الجبري';

  // Full Product Names
  static const String englishProductName = 'Algabri ERP';
  static const String arabicProductName = 'الجبري للمحاسبة وإدارة الأعمال';

  // Product Category
  static const String englishCategory =
      'Accounting, Finance, Inventory & ERP Software';
  static const String arabicCategory =
      'برمجيات المحاسبة والمالية والمخزون وإدارة الأعمال';

  // Brand Slogans
  static const String englishSlogan = 'Smart Accounting. Better Business.';
  static const String arabicSlogan = 'محاسبة ذكية، أعمال أفضل.';

  // Version & Attribution
  static const String appVersion = '2.0.0';
  static const String recoveryCodePrefix = 'ALGABRI';
  static const String legacyRecoveryCodePrefix = 'ABU-ALI';
  static const String backupAppName = 'Algabri ERP';
  static const String assetLogoPath = 'assets/images/app_logo.png';

  // Default PDF / Document Footer Attribution (system fallback when org footer is unset)
  static const String arabicDefaultDocumentFooter =
      'تم استخراج هذا التقرير آلياً من نظام الجبري للمحاسبة وإدارة الأعمال • وثيقة رسمية معتمدة';
  static const String englishDefaultDocumentFooter =
      'Algabri ERP — Official Certified Financial Document';

  /// Returns the localized brand name based on the active [Locale].
  static String brandName(BuildContext context) {
    return isArabic(context) ? arabicBrandName : englishBrandName;
  }

  /// Returns the localized full product name based on the active [Locale].
  static String productName(BuildContext context) {
    return isArabic(context) ? arabicProductName : englishProductName;
  }

  /// Returns the localized slogan based on the active [Locale].
  static String slogan(BuildContext context) {
    return isArabic(context) ? arabicSlogan : englishSlogan;
  }

  /// Returns the localized category based on the active [Locale].
  static String category(BuildContext context) {
    return isArabic(context) ? arabicCategory : englishCategory;
  }

  /// Helper to determine if the current locale is Arabic.
  static bool isArabic(BuildContext context) {
    return AppSettingsController.instance.isArabic;
  }
}
