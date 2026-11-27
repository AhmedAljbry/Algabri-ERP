import 'package:flutter/material.dart';
import '../../../core/theme/app_branding.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/widgets/algabri_logo.dart';
import '../../../core/widgets/app_card.dart';

/// Screen presenting system details, architecture guarantees, and version information.
class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          AppBranding.isArabic(context)
              ? 'حول الجبري للمحاسبة'
              : 'About Algabri ERP',
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.xl),
        children: [
          // Branding Card
          Center(
            child: Column(
              children: [
                const AlgabriBrandLockup(
                  markSize: 80,
                  darkBackground: false,
                  showSlogan: true,
                ),
                const SizedBox(height: 8),
                Text(
                  '${AppBranding.productName(context)} • v${AppBranding.appVersion}',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),

          // Accounting Architecture Pillars
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'المعايير الهندسية والمحاسبية للنظام',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                  const SizedBox(height: 14),
                  _pillarRow(
                    Icons.security_rounded,
                    'نظام أوفلاين بالكامل (Offline-First)',
                    'يعمل التطبيق وقاعدة البيانات محلياً على الجهاز دون الحاجة إلى إنترنت، مع حماية تامة للبيانات المالية.',
                  ),
                  const Divider(height: 18),
                  _pillarRow(
                    Icons.balance_rounded,
                    'قيد مزدوج صارم (Double-Entry Bookkeeping)',
                    'جميع القيود والفواتير والسندات تخضع لقيد مزدوج متوازن إجبارياً في العملة الأساسية قبل الترحيل.',
                  ),
                  const Divider(height: 18),
                  _pillarRow(
                    Icons.calculate_rounded,
                    'دقة الحسابات المالية (Fixed-Point Minor Units)',
                    'تخزين جميع المبالغ المالية كأعداد صحيحة مقاسة ومضروبة بعوامل ثنائية دون استخدام الأعداد الحقيقية (REAL/FLOAT) لتفادي أخطاء التقريب.',
                  ),
                  const Divider(height: 18),
                  _pillarRow(
                    Icons.domain_verification_rounded,
                    'عزل المؤسسات (Multi-Tenant Isolation)',
                    'مفاتيح أجنبية مركبة تمنع تداخل السجلات أو الحسابات بين المؤسسات المستقلة.',
                  ),
                ],
              ),
            ),
          const SizedBox(height: 20),

          // Device Compatibility
          AppCard(
            child: Row(
              children: [
                Icon(Icons.phone_android_rounded,
                    color: AppColors.royalBlue, size: 28),
                  SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'التوافق مع الأجهزة والمنصات',
                          style: TextStyle(
                              fontSize: 13.5, fontWeight: FontWeight.bold),
                        ),
                        SizedBox(height: 2),
                        Text(
                          'متوافق مع Android 11 و 12 و 13 ومحرك SQLite 3.32.2 القياسي.',
                          style: TextStyle(
                              fontSize: 12, color: AppColors.textSecondaryOf(context)),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          const SizedBox(height: 16),

          // Developer Attribution
          AppCard(
            child: Row(
              children: [
                Icon(Icons.code_rounded,
                    color: AppColors.accentOf(context), size: 28),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'تطوير النظام',
                        style: TextStyle(
                            fontSize: 13.5, fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'تم التطوير من قبل Eng. Ahmed Algabri',
                        style: TextStyle(
                            fontSize: 12.5,
                            color: AppColors.textSecondaryOf(context)),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
        ],
      ),
    );
  }

  Widget _pillarRow(IconData icon, String title, String desc) {
    return Builder(
      builder: (context) => Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 20, color: AppColors.primaryActionOf(context)),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textPrimaryOf(context),
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  desc,
                  style: TextStyle(
                    fontSize: 12,
                    color: AppColors.textSecondaryOf(context),
                    height: 1.3,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
