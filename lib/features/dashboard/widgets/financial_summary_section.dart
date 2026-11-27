import 'package:flutter/material.dart';
import '../../../core/localization/app_strings.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/financial_colors.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/financial_kpi_card.dart';
import '../../../core/widgets/responsive_layout.dart';

/// Financial metrics summary section showing Assets, Liabilities, Revenue,
/// Expenses, and Net Profit computed directly from SQLite General Ledger data.
class FinancialSummarySection extends StatelessWidget {
  final int totalAssets;
  final int totalLiabilities;
  final int totalRevenue;
  final int totalExpense;
  final String currencySymbol;
  final bool isLoading;
  final VoidCallback? onCardTap;

  const FinancialSummarySection({
    super.key,
    this.totalAssets = 0,
    this.totalLiabilities = 0,
    this.totalRevenue = 0,
    this.totalExpense = 0,
    this.currencySymbol = 'ر.ي',
    this.isLoading = false,
    this.onCardTap,
  });

  @override
  Widget build(BuildContext context) {
    final netProfit = totalRevenue - totalExpense;

    String fmt(int v) => isLoading
        ? '...'
        : '${AppFormatters.formatMinorUnits(v)} $currencySymbol';

    final cards = [
      FinancialKpiCard(
        title: AppStrings.t(context, 'إجمالي الأصول', 'Total Assets'),
        value: fmt(totalAssets),
        icon: Icons.account_balance_rounded,
        accentColor: FinancialColors.information,
        onTap: onCardTap,
      ),
      FinancialKpiCard(
        title: AppStrings.t(context, 'إجمالي الالتزامات', 'Liabilities'),
        value: fmt(totalLiabilities),
        icon: Icons.assignment_late_outlined,
        accentColor: FinancialColors.warning,
        onTap: onCardTap,
      ),
      FinancialKpiCard(
        title: AppStrings.totalRevenue(context),
        value: fmt(totalRevenue),
        icon: Icons.trending_up_rounded,
        accentColor: FinancialColors.revenue,
        onTap: onCardTap,
      ),
      FinancialKpiCard(
        title: AppStrings.totalExpenses(context),
        value: fmt(totalExpense),
        icon: Icons.trending_down_rounded,
        accentColor: FinancialColors.expense,
        onTap: onCardTap,
      ),
    ];

    final columns = ResponsiveLayout.gridColumns(
      context,
      mobile: 2,
      tablet: 2,
      desktop: 4,
    );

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
                  AppStrings.financialOverview(context),
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ],
            ),
            if (isLoading)
              SizedBox(
                width: 14,
                height: 14,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: AppColors.primaryActionOf(context),
                ),
              )
            else
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: FinancialColors.tint(
                    context,
                    netProfit >= 0
                        ? FinancialColors.profit
                        : FinancialColors.loss,
                  ),
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      netProfit >= 0
                          ? Icons.arrow_upward_rounded
                          : Icons.arrow_downward_rounded,
                      size: 13,
                      color: FinancialColors.foreground(
                        context,
                        netProfit >= 0
                            ? FinancialColors.profit
                            : FinancialColors.loss,
                      ),
                    ),
                    const SizedBox(width: 4),
                    Text(
                      '${AppStrings.netProfit(context)}: ${fmt(netProfit)}',
                      style: TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w700,
                        color: FinancialColors.foreground(
                          context,
                          netProfit >= 0
                              ? FinancialColors.profit
                              : FinancialColors.loss,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ),
        const SizedBox(height: 12),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: cards.length,
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: columns,
            crossAxisSpacing: 12,
            mainAxisSpacing: 12,
            mainAxisExtent: 104,
          ),
          itemBuilder: (_, index) => cards[index],
        ),
      ],
    );
  }
}
