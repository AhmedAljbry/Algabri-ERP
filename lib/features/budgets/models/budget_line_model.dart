/// A single budget line (planned annual amount for one revenue or expense
/// account) together with its actual posted amount for the same year.
///
/// All amounts are integer minor units in the organization's base currency.
class BudgetLineModel {
  final String id;
  final String organizationId;
  final String accountId;
  final String accountCode;
  final String accountNameAr;
  final String accountType; // REVENUE or EXPENSE
  final int fiscalYear;
  final int budgetAmount;
  final int actualAmount;
  final String? notes;

  const BudgetLineModel({
    required this.id,
    required this.organizationId,
    required this.accountId,
    required this.accountCode,
    required this.accountNameAr,
    required this.accountType,
    required this.fiscalYear,
    required this.budgetAmount,
    required this.actualAmount,
    this.notes,
  });

  bool get isRevenue => accountType == 'REVENUE';

  /// Budget minus actual. For an expense line a positive value is money
  /// still available; for a revenue line a positive value is the shortfall
  /// still to be earned.
  int get remaining => budgetAmount - actualAmount;

  /// Actual as a share of budget (0.0 – n). Zero when no budget is set.
  double get usageRatio =>
      budgetAmount <= 0 ? 0.0 : actualAmount / budgetAmount;

  /// Whether the line is in an unfavourable position: an expense that has
  /// exceeded its budget.
  bool get isOverBudget => !isRevenue && actualAmount > budgetAmount;

  /// Whether a revenue line has met or exceeded its target.
  bool get isTargetMet => isRevenue && actualAmount >= budgetAmount;

  factory BudgetLineModel.fromMap(Map<String, Object?> map) {
    return BudgetLineModel(
      id: map['id'] as String,
      organizationId: map['organization_id'] as String,
      accountId: map['account_id'] as String,
      accountCode: (map['account_code'] as String?) ?? '',
      accountNameAr: (map['account_name_ar'] as String?) ?? '',
      accountType: (map['account_type'] as String?) ?? 'EXPENSE',
      fiscalYear: (map['fiscal_year'] as num).toInt(),
      budgetAmount: (map['amount'] as num?)?.toInt() ?? 0,
      actualAmount: (map['actual_amount'] as num?)?.toInt() ?? 0,
      notes: map['notes'] as String?,
    );
  }
}

/// Totals for one side (revenue or expense) of a budget year.
class BudgetSummary {
  final int budget;
  final int actual;

  const BudgetSummary({required this.budget, required this.actual});

  int get remaining => budget - actual;
  double get ratio => budget <= 0 ? 0.0 : actual / budget;
}
