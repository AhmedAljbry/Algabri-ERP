import 'package:flutter/material.dart';
import '../../../core/localization/app_strings.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_radius.dart';
import '../../../core/theme/app_typography.dart';
import '../../../core/theme/financial_colors.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/app_states.dart';
import '../../../core/widgets/status_badge.dart';

/// Representation of a display transaction on the dashboard.
class TransactionItemData {
  final String id;
  final String title;
  final String subtitle;
  final String amount;
  final String currency;
  final bool isIncome;
  final String badgeText;
  final IconData icon;
  final String? entryType;

  const TransactionItemData({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.amount,
    this.currency = 'ر.ي',
    required this.isIncome,
    required this.badgeText,
    required this.icon,
    this.entryType,
  });
}

/// Displays the list of recent accounting transactions dynamically loaded from SQLite.
class RecentTransactionsSection extends StatelessWidget {
  final List<TransactionItemData> transactions;
  final bool isLoading;
  final VoidCallback onViewAllTap;
  final Function(TransactionItemData tx) onTransactionTap;

  const RecentTransactionsSection({
    super.key,
    this.transactions = const [],
    this.isLoading = false,
    required this.onViewAllTap,
    required this.onTransactionTap,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              children: [
                Container(
                  width: 4,
                  height: 18,
                  decoration: BoxDecoration(
                    color: AppColors.primaryActionOf(context),
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  AppStrings.recentTransactions(context),
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ],
            ),
            TextButton.icon(
              onPressed: onViewAllTap,
              icon: const Icon(Icons.arrow_forward_ios_rounded, size: 12),
              label: Text(AppStrings.t(context, 'عرض الكل', 'View All')),
            ),
          ],
        ),
        const SizedBox(height: 8),
        if (isLoading)
          const AppCard(
            padding: EdgeInsets.all(24),
            child: AppLoadingIndicator(),
          )
        else if (transactions.isEmpty)
          AppCard(
            child: AppEmptyState(
              icon: Icons.receipt_long_outlined,
              title: AppStrings.t(
                context,
                'لا توجد حركات مسجلة حديثاً في هذه المؤسسة',
                'No recent transactions recorded in this company',
              ),
            ),
          )
        else
          AppCard(
            padding: EdgeInsets.zero,
            child: ListView.separated(
              itemCount: transactions.length,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              padding: EdgeInsets.zero,
              separatorBuilder: (context, index) => const Divider(height: 1),
              itemBuilder: (context, index) {
                final tx = transactions[index];
                final baseColor = tx.isIncome
                    ? FinancialColors.revenue
                    : FinancialColors.expense;
                final fgColor = FinancialColors.foreground(context, baseColor);
                final bgColor = FinancialColors.tint(context, baseColor);

                return InkWell(
                  onTap: () => onTransactionTap(tx),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 12,
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 42,
                          height: 42,
                          decoration: BoxDecoration(
                            color: bgColor,
                            borderRadius: AppRadius.mdAll,
                          ),
                          child: Icon(tx.icon, color: fgColor, size: 20),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                tx.title,
                                style: Theme.of(context).textTheme.titleSmall,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                              const SizedBox(height: 3),
                              Text(
                                tx.subtitle,
                                style: Theme.of(context).textTheme.bodySmall,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 8),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Text(
                              '${tx.amount} ${tx.currency}',
                              style: AppTypography.financialFigure(
                                context,
                                fontSize: 13.5,
                                color: fgColor,
                              ),
                            ),
                            const SizedBox(height: 4),
                            StatusBadge(
                              label: tx.badgeText,
                              color: baseColor,
                              icon: tx.isIncome
                                  ? Icons.arrow_upward_rounded
                                  : Icons.arrow_downward_rounded,
                              compact: true,
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
      ],
    );
  }
}
