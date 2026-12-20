import 'package:flutter_test/flutter_test.dart';
import 'package:algabri_erp/features/budgets/data/budget_repository.dart';
import 'package:algabri_erp/features/budgets/models/budget_line_model.dart';

BudgetLineModel _line({
  required String type,
  required int budget,
  required int actual,
}) {
  return BudgetLineModel.fromMap({
    'id': 'b_${type}_$budget',
    'organization_id': 'org_test',
    'account_id': 'acc_$budget',
    'account_code': '5101',
    'account_name_ar': 'بند تجريبي',
    'account_type': type,
    'fiscal_year': 2026,
    'amount': budget,
    'actual_amount': actual,
    'notes': null,
  });
}

void main() {
  group('Budgets module: budget vs actual', () {
    test('Expense line within budget', () {
      final l = _line(type: 'EXPENSE', budget: 100000, actual: 40000);
      expect(l.isRevenue, isFalse);
      expect(l.isOverBudget, isFalse);
      expect(l.remaining, 60000);
      expect(l.usageRatio, closeTo(0.4, 1e-9));
    });

    test('Expense line over budget', () {
      final l = _line(type: 'EXPENSE', budget: 100000, actual: 125000);
      expect(l.isOverBudget, isTrue);
      expect(l.remaining, -25000);
    });

    test('Revenue target met is never flagged as overrun', () {
      final l = _line(type: 'REVENUE', budget: 500000, actual: 650000);
      expect(l.isRevenue, isTrue);
      expect(l.isTargetMet, isTrue);
      expect(l.isOverBudget, isFalse);
    });

    test('Zero budget gives zero usage ratio (no division by zero)', () {
      final l = _line(type: 'EXPENSE', budget: 0, actual: 5000);
      expect(l.usageRatio, 0.0);
    });

    test('summarize splits revenue and expense totals in integers', () {
      final s = BudgetRepository.summarize([
        _line(type: 'REVENUE', budget: 1000000, actual: 800000),
        _line(type: 'REVENUE', budget: 500000, actual: 600000),
        _line(type: 'EXPENSE', budget: 300000, actual: 350000),
      ]);
      expect(s['REVENUE']!.budget, 1500000);
      expect(s['REVENUE']!.actual, 1400000);
      expect(s['EXPENSE']!.budget, 300000);
      expect(s['EXPENSE']!.actual, 350000);
      expect(s['EXPENSE']!.remaining, -50000);
    });
  });
}
