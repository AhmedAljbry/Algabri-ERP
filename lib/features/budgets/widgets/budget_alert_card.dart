import 'package:flutter/material.dart';
import '../../../core/constants/app_colors.dart';
import '../data/budget_repository.dart';
import '../models/budget_line_model.dart';
import '../screens/budgets_screen.dart';

/// Dashboard card that warns when expense budget lines of the current year
/// are close to (>= 85%) or over (> 100%) their budget. Renders nothing when
/// there is no budget or nothing to warn about.
class BudgetAlertCard extends StatefulWidget {
  final String organizationId;
  final String baseCurrencyCode;

  const BudgetAlertCard({
    super.key,
    required this.organizationId,
    required this.baseCurrencyCode,
  });

  @override
  State<BudgetAlertCard> createState() => _BudgetAlertCardState();
}

class _BudgetAlertCardState extends State<BudgetAlertCard> {
  final BudgetRepository _repo = BudgetRepository();
  List<BudgetLineModel> _over = [];
  List<BudgetLineModel> _near = [];

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final lines = await _repo.getBudgetLines(
        widget.organizationId,
        DateTime.now().year,
      );
      final expenses = lines.where((l) => !l.isRevenue && l.budgetAmount > 0);
      if (!mounted) return;
      setState(() {
        _over = expenses.where((l) => l.isOverBudget).toList();
        _near = expenses
            .where((l) => !l.isOverBudget && l.usageRatio >= 0.85)
            .toList();
      });
    } catch (_) {
      // Budgets are optional; never break the dashboard.
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_over.isEmpty && _near.isEmpty) return const SizedBox.shrink();

    final isCritical = _over.isNotEmpty;
    final color = isCritical ? AppColors.danger : AppColors.warning;
    final names = [..._over, ..._near]
        .take(3)
        .map((l) => l.accountNameAr)
        .join('، ');

    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Material(
        color: color.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(16),
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: () async {
            await Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => BudgetsScreen(
                  organizationId: widget.organizationId,
                  baseCurrencyCode: widget.baseCurrencyCode,
                ),
              ),
            );
            _load();
          },
          child: Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: color.withValues(alpha: 0.35)),
            ),
            child: Row(
              children: [
                Icon(
                  isCritical
                      ? Icons.report_rounded
                      : Icons.warning_amber_rounded,
                  color: color,
                  size: 28,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        isCritical
                            ? '${_over.length} بند مصروفات تجاوز الموازنة'
                            : '${_near.length} بند مصروفات قارب حد الموازنة',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: color,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        names,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 12,
                          color: AppColors.textSecondaryOf(context),
                        ),
                      ),
                    ],
                  ),
                ),
                Icon(Icons.arrow_forward_ios_rounded, size: 14, color: color),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
