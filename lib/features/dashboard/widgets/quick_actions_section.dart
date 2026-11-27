import 'package:flutter/material.dart';
import '../../../core/localization/app_strings.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_radius.dart';
import '../../../core/theme/financial_colors.dart';
import '../../../core/widgets/app_card.dart';

/// Quick action shortcuts for frequent accounting workflows.
class QuickActionsSection extends StatelessWidget {
  final Function(String title) onActionTap;

  const QuickActionsSection({
    super.key,
    required this.onActionTap,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Container(
              width: 4,
              height: 18,
              decoration: BoxDecoration(
                color: AppColors.accentOf(context),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(width: 8),
            Text(
              AppStrings.quickActions(context),
              style: Theme.of(context).textTheme.titleMedium,
            ),
          ],
        ),
        const SizedBox(height: 12),
        AppCard(
          padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 6),
          child: Column(
            children: [
              Row(
                children: [
                  Expanded(
                    child: _ActionItem(
                      title: AppStrings.t(context, 'قيد يومية', 'Journal'),
                      icon: Icons.post_add_rounded,
                      iconColor: FinancialColors.information,
                      onTap: () => onActionTap('قيد يومية جديد'),
                    ),
                  ),
                  Expanded(
                    child: _ActionItem(
                      title: AppStrings.t(context, 'فاتورة جديدة', 'New Sale'),
                      icon: Icons.point_of_sale_rounded,
                      iconColor: AppColors.royalBlue,
                      onTap: () => onActionTap('فاتورة مبيعات'),
                    ),
                  ),
                  Expanded(
                    child: _ActionItem(
                      title: AppStrings.t(context, 'تسجيل دفعة', 'Receipt'),
                      icon: Icons.payments_rounded,
                      iconColor: FinancialColors.success,
                      onTap: () => onActionTap('تسجيل دفعة'),
                    ),
                  ),
                  Expanded(
                    child: _ActionItem(
                      title: AppStrings.t(context, 'إضافة حساب', 'Add Account'),
                      icon: Icons.account_tree_rounded,
                      iconColor: const Color(0xFF7C3AED),
                      onTap: () => onActionTap('إضافة حساب'),
                    ),
                  ),
                ],
              ),
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                child: Divider(height: 1),
              ),
              Row(
                children: [
                  Expanded(
                    child: _ActionItem(
                      title:
                          AppStrings.t(context, 'فاتورة مشتريات', 'Purchase'),
                      icon: Icons.shopping_cart_checkout_rounded,
                      iconColor: FinancialColors.pending,
                      onTap: () => onActionTap('فاتورة مشتريات'),
                    ),
                  ),
                  Expanded(
                    child: _ActionItem(
                      title: AppStrings.t(context, 'سند صرف', 'Payment'),
                      icon: Icons.call_made_rounded,
                      iconColor: FinancialColors.expense,
                      onTap: () => onActionTap('سند صرف'),
                    ),
                  ),
                  Expanded(
                    child: _ActionItem(
                      title: AppStrings.t(context, 'تحويل نقدي', 'Transfer'),
                      icon: Icons.swap_horiz_rounded,
                      iconColor: const Color(0xFF0891B2),
                      onTap: () => onActionTap('تحويل نقدي'),
                    ),
                  ),
                  Expanded(
                    child: _ActionItem(
                      title: AppStrings.t(context, 'أرصدة افتتاحية', 'Opening'),
                      icon: Icons.account_balance_wallet_rounded,
                      iconColor: FinancialColors.warning,
                      onTap: () => onActionTap('أرصدة افتتاحية'),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _ActionItem extends StatelessWidget {
  final String title;
  final IconData icon;
  final Color iconColor;
  final VoidCallback onTap;

  const _ActionItem({
    required this.title,
    required this.icon,
    required this.iconColor,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final fg = FinancialColors.foreground(context, iconColor);
    final bg = FinancialColors.tint(context, iconColor);

    return InkWell(
      onTap: onTap,
      borderRadius: AppRadius.mdAll,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 2, vertical: 4),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: bg,
                borderRadius: AppRadius.mdAll,
                border: Border.all(
                  color: fg.withValues(alpha: 0.2),
                  width: 1,
                ),
              ),
              child: Icon(icon, color: fg, size: 22),
            ),
            const SizedBox(height: 6),
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                title,
                style: Theme.of(context).textTheme.labelSmall?.copyWith(
                      color: AppColors.textPrimaryOf(context),
                      fontWeight: FontWeight.w600,
                    ),
                textAlign: TextAlign.center,
                maxLines: 1,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
