import 'package:sqflite/sqflite.dart';
import '../../../core/constants/database_constants.dart';
import '../../../core/database/database_helper.dart';
import '../models/budget_line_model.dart';

/// Repository for annual budgets (الموازنات التقديرية) and
/// budget-vs-actual analysis.
///
/// Budgets are stored per organization, per revenue/expense account and per
/// calendar fiscal year. Actual figures are computed live from POSTED
/// journal lines (closing entries excluded), including all child accounts
/// of the budgeted account, so a budget on a parent account covers its
/// whole sub-tree.
class BudgetRepository {
  final DatabaseHelper _dbHelper;

  BudgetRepository({DatabaseHelper? dbHelper})
      : _dbHelper = dbHelper ?? DatabaseHelper.instance;

  static const String table = 'budgets';

  Future<Database> get _db async => await _dbHelper.database;

  /// Creates the budgets table non-destructively (same approach as the
  /// fixed assets module), so no schema version bump is required.
  Future<void> _ensureTable(Database db) async {
    await db.execute('''
      CREATE TABLE IF NOT EXISTS $table (
        id TEXT PRIMARY KEY,
        organization_id TEXT NOT NULL,
        account_id TEXT NOT NULL,
        fiscal_year INTEGER NOT NULL,
        amount INTEGER NOT NULL DEFAULT 0 CHECK (amount >= 0),
        notes TEXT,
        created_at TEXT NOT NULL,
        updated_at TEXT NOT NULL,
        UNIQUE (organization_id, account_id, fiscal_year),
        FOREIGN KEY (organization_id) REFERENCES ${DatabaseConstants.tableOrganizations}(id) ON DELETE CASCADE
      );
    ''');
    await db.execute('''
      CREATE INDEX IF NOT EXISTS idx_budgets_org_year
      ON $table(organization_id, fiscal_year);
    ''');
  }

  static String _fromDate(int year) => '$year-01-01';
  static String _toDate(int year) => '$year-12-31T23:59:59';

  /// Budget lines of [year] with their live actual amounts.
  Future<List<BudgetLineModel>> getBudgetLines(
    String organizationId,
    int year,
  ) async {
    final db = await _db;
    await _ensureTable(db);

    final coa = DatabaseConstants.tableChartOfAccounts;
    final jel = DatabaseConstants.tableJournalEntryLines;
    final je = DatabaseConstants.tableJournalEntries;

    final rows = await db.rawQuery('''
      WITH RECURSIVE tree(root_id, id) AS (
        SELECT b.account_id, b.account_id
        FROM $table b
        WHERE b.organization_id = ? AND b.fiscal_year = ?
        UNION ALL
        SELECT t.root_id, c.id
        FROM $coa c
        JOIN tree t ON c.parent_id = t.id
        WHERE c.organization_id = ?
      )
      SELECT
        b.id, b.organization_id, b.account_id, b.fiscal_year, b.amount, b.notes,
        a.account_code, a.account_name_ar, a.account_type,
        COALESCE((
          SELECT SUM(
            CASE WHEN a.account_type = 'REVENUE'
              THEN l.base_credit - l.base_debit
              ELSE l.base_debit - l.base_credit
            END)
          FROM tree t
          JOIN $jel l
            ON l.account_id = t.id AND l.organization_id = b.organization_id
          JOIN $je e
            ON e.id = l.journal_entry_id AND e.organization_id = l.organization_id
          WHERE t.root_id = b.account_id
            AND e.status = 'POSTED'
            AND e.entry_type != 'CLOSING'
            AND e.entry_date >= ? AND e.entry_date <= ?
        ), 0) AS actual_amount
      FROM $table b
      JOIN $coa a
        ON a.id = b.account_id AND a.organization_id = b.organization_id
      WHERE b.organization_id = ? AND b.fiscal_year = ?
      ORDER BY a.account_type DESC, a.account_code ASC
    ''', [
      organizationId,
      year,
      organizationId,
      _fromDate(year),
      _toDate(year),
      organizationId,
      year,
    ]);

    return rows.map(BudgetLineModel.fromMap).toList();
  }

  /// Revenue and expense totals for the given lines.
  static Map<String, BudgetSummary> summarize(List<BudgetLineModel> lines) {
    int rb = 0, ra = 0, eb = 0, ea = 0;
    for (final l in lines) {
      if (l.isRevenue) {
        rb += l.budgetAmount;
        ra += l.actualAmount;
      } else {
        eb += l.budgetAmount;
        ea += l.actualAmount;
      }
    }
    return {
      'REVENUE': BudgetSummary(budget: rb, actual: ra),
      'EXPENSE': BudgetSummary(budget: eb, actual: ea),
    };
  }

  /// Revenue/expense accounts that can carry a budget.
  Future<List<Map<String, Object?>>> getBudgetableAccounts(
    String organizationId,
  ) async {
    final db = await _db;
    return db.rawQuery('''
      SELECT id, account_code, account_name_ar, account_type
      FROM ${DatabaseConstants.tableChartOfAccounts}
      WHERE organization_id = ?
        AND is_active = 1
        AND account_type IN ('REVENUE', 'EXPENSE')
      ORDER BY account_type DESC, account_code ASC
    ''', [organizationId]);
  }

  /// Inserts or updates the budget of [accountId] for [year].
  Future<void> upsertBudget({
    required String organizationId,
    required String accountId,
    required int year,
    required int amount,
    String? notes,
  }) async {
    if (amount < 0) {
      throw ArgumentError('مبلغ الموازنة لا يمكن أن يكون سالباً');
    }
    final db = await _db;
    await _ensureTable(db);
    final now = DateTime.now().toUtc().toIso8601String();

    final existing = await db.query(
      table,
      columns: ['id'],
      where: 'organization_id = ? AND account_id = ? AND fiscal_year = ?',
      whereArgs: [organizationId, accountId, year],
      limit: 1,
    );

    if (existing.isNotEmpty) {
      await db.update(
        table,
        {'amount': amount, 'notes': notes, 'updated_at': now},
        where: 'id = ?',
        whereArgs: [existing.first['id']],
      );
    } else {
      await db.insert(table, {
        'id': 'bdg_${DateTime.now().microsecondsSinceEpoch}_$accountId',
        'organization_id': organizationId,
        'account_id': accountId,
        'fiscal_year': year,
        'amount': amount,
        'notes': notes,
        'created_at': now,
        'updated_at': now,
      });
    }
  }

  Future<void> deleteBudget(String id) async {
    final db = await _db;
    await _ensureTable(db);
    await db.delete(table, where: 'id = ?', whereArgs: [id]);
  }

  /// Copies every budget line of [fromYear] into [toYear], applying an
  /// optional percentage change (e.g. 10 = +10%). Existing lines of
  /// [toYear] are overwritten. Returns the number of lines written.
  Future<int> copyYear({
    required String organizationId,
    required int fromYear,
    required int toYear,
    int changePercent = 0,
  }) async {
    final db = await _db;
    await _ensureTable(db);
    final source = await db.query(
      table,
      where: 'organization_id = ? AND fiscal_year = ?',
      whereArgs: [organizationId, fromYear],
    );
    for (final row in source) {
      final base = (row['amount'] as num).toInt();
      final adjusted = base + (base * changePercent) ~/ 100;
      await upsertBudget(
        organizationId: organizationId,
        accountId: row['account_id'] as String,
        year: toYear,
        amount: adjusted < 0 ? 0 : adjusted,
        notes: row['notes'] as String?,
      );
    }
    return source.length;
  }

  /// Builds the budget of [toYear] from the ACTUAL posted results of
  /// [fromYear] for every leaf revenue/expense account that had activity,
  /// applying an optional percentage change. Returns lines written.
  Future<int> generateFromActuals({
    required String organizationId,
    required int fromYear,
    required int toYear,
    int changePercent = 0,
  }) async {
    final db = await _db;
    await _ensureTable(db);
    final coa = DatabaseConstants.tableChartOfAccounts;
    final rows = await db.rawQuery('''
      SELECT a.id, a.account_type,
        SUM(CASE WHEN a.account_type = 'REVENUE'
              THEN l.base_credit - l.base_debit
              ELSE l.base_debit - l.base_credit END) AS actual_amount
      FROM $coa a
      JOIN ${DatabaseConstants.tableJournalEntryLines} l
        ON l.account_id = a.id AND l.organization_id = a.organization_id
      JOIN ${DatabaseConstants.tableJournalEntries} e
        ON e.id = l.journal_entry_id AND e.organization_id = l.organization_id
      WHERE a.organization_id = ?
        AND a.account_type IN ('REVENUE', 'EXPENSE')
        AND NOT EXISTS (
          SELECT 1 FROM $coa c
          WHERE c.parent_id = a.id AND c.organization_id = a.organization_id
        )
        AND e.status = 'POSTED'
        AND e.entry_type != 'CLOSING'
        AND e.entry_date >= ? AND e.entry_date <= ?
      GROUP BY a.id
      HAVING actual_amount > 0
    ''', [organizationId, _fromDate(fromYear), _toDate(fromYear)]);

    for (final row in rows) {
      final base = (row['actual_amount'] as num).toInt();
      final adjusted = base + (base * changePercent) ~/ 100;
      await upsertBudget(
        organizationId: organizationId,
        accountId: row['id'] as String,
        year: toYear,
        amount: adjusted < 0 ? 0 : adjusted,
        notes: 'مولّد من فعلي سنة $fromYear',
      );
    }
    return rows.length;
  }
}
