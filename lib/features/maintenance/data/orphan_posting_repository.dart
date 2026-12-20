import '../../../core/constants/database_constants.dart';
import '../../../core/database/database_helper.dart';
import '../../invoices/data/invoice_repository.dart';
import '../../payments/data/payment_repository.dart';

/// An invoice or voucher that is marked POSTED but has no posted journal
/// entry (left behind by an old bug in the create screens).
class OrphanPosting {
  final bool isInvoice;
  final String id;
  final String number;
  final String typeLabel;
  final String date;
  final int amount; // minor units (scale 100)
  final String? partyName;

  /// True when the tool can fix it automatically without risking any change
  /// to existing amounts.
  final bool repairable;

  /// Plain-Arabic explanation shown to the user.
  final String reason;

  /// True when some invoice lines are booked on a header (parent) account,
  /// which the ledger refuses. The user must pick a postable account first.
  final bool needsAccountChoice;

  const OrphanPosting({
    required this.isInvoice,
    required this.id,
    required this.number,
    required this.typeLabel,
    required this.date,
    required this.amount,
    required this.partyName,
    required this.repairable,
    required this.reason,
    this.needsAccountChoice = false,
  });
}

/// A postable (leaf) account the user can choose for header-account lines.
class AccountChoice {
  final String id;
  final String code;
  final String nameAr;
  const AccountChoice(this.id, this.code, this.nameAr);
}

/// Finds POSTED invoices / vouchers without a journal entry and, only when it
/// is provably safe, creates the missing entry.
///
/// Safety rules:
///  * detection is read-only;
///  * nothing is deleted;
///  * invoice repair keeps paid_amount / payment_status exactly as stored;
///  * a voucher is repaired automatically only if it has no allocations
///    (re-posting an allocated voucher would add its amounts to the invoices'
///    paid_amount a second time);
///  * a cash invoice is not repaired automatically (the cash/bank account is
///    not stored on the invoice, so the right account cannot be known);
///  * on any failure the record is put back exactly as it was.
class OrphanPostingRepository {
  final DatabaseHelper _dbHelper;
  final InvoiceRepository _invoiceRepo;
  final PaymentRepository _paymentRepo;

  OrphanPostingRepository({
    DatabaseHelper? dbHelper,
    InvoiceRepository? invoiceRepo,
    PaymentRepository? paymentRepo,
  })  : _dbHelper = dbHelper ?? DatabaseHelper.instance,
        _invoiceRepo = invoiceRepo ?? InvoiceRepository(),
        _paymentRepo = paymentRepo ?? PaymentRepository();

  static const String _noPostedEntry = '''
    (X.journal_entry_id IS NULL OR X.journal_entry_id = '' OR NOT EXISTS (
      SELECT 1 FROM ${DatabaseConstants.tableJournalEntries} j
      WHERE j.id = X.journal_entry_id
        AND j.organization_id = X.organization_id
        AND j.status = 'POSTED'))
  ''';

  static String _typeLabelOfInvoice(String type) {
    switch (type) {
      case 'SALES':
        return 'فاتورة مبيعات';
      case 'PURCHASE':
        return 'فاتورة مشتريات';
      case 'SALES_RETURN':
        return 'مردود مبيعات';
      case 'PURCHASE_RETURN':
        return 'مردود مشتريات';
      case 'OPENING_RECEIVABLE':
        return 'رصيد افتتاحي (عميل)';
      case 'OPENING_PAYABLE':
        return 'رصيد افتتاحي (مورد)';
      default:
        return 'فاتورة';
    }
  }

  /// Read-only: lists everything that needs attention.
  Future<List<OrphanPosting>> findOrphans(String organizationId) async {
    final db = await _dbHelper.database;
    final result = <OrphanPosting>[];

    final invRows = await db.rawQuery('''
      SELECT X.id, X.invoice_number, X.invoice_type, X.issue_date,
             X.total_amount, X.payment_status, p.name_ar AS party_name
      FROM ${DatabaseConstants.tableInvoices} X
      LEFT JOIN ${DatabaseConstants.tableParties} p
        ON p.id = X.party_id AND p.organization_id = X.organization_id
      WHERE X.organization_id = ? AND X.status = 'POSTED'
        AND ${_noPostedEntry}
      ORDER BY X.issue_date ASC, X.invoice_number ASC
    ''', [organizationId]);

    for (final r in invRows) {
      final isPaid = r['payment_status'] == 'PAID';
      final badLines =
          (await _headerAccountLines(db, r['id'] as String, organizationId))
              .length;
      result.add(OrphanPosting(
        isInvoice: true,
        id: r['id'] as String,
        number: r['invoice_number'] as String,
        typeLabel: _typeLabelOfInvoice(r['invoice_type'] as String),
        date: r['issue_date'] as String,
        amount: (r['total_amount'] as num).toInt(),
        partyName: r['party_name'] as String?,
        repairable: !isPaid,
        needsAccountChoice: !isPaid && badLines > 0,
        reason: isPaid
            ? 'فاتورة نقدية: حساب الصندوق أو البنك غير محفوظ فيها، لذلك لا تُصلَح تلقائياً. تحتاج مراجعة المحاسب.'
            : badLines > 0
                ? 'مرحّلة بلا قيد، وبنودها مسجّلة على حساب رئيسي لا يقبل الترحيل. اختر حساباً فرعياً لتُنشأ القيود (لا تتغير المبالغ).'
                : 'مرحّلة بلا قيد محاسبي. سيُنشأ القيد الناقص فقط دون تغيير أي مبلغ.',
      ));
    }

    final payRows = await db.rawQuery('''
      SELECT X.id, X.payment_number, X.payment_type, X.payment_date, X.amount,
             p.name_ar AS party_name,
             (SELECT COUNT(1) FROM ${DatabaseConstants.tablePaymentAllocations} a
               WHERE a.payment_id = X.id
                 AND a.organization_id = X.organization_id) AS alloc_count
      FROM ${DatabaseConstants.tablePayments} X
      LEFT JOIN ${DatabaseConstants.tableParties} p
        ON p.id = X.party_id AND p.organization_id = X.organization_id
      WHERE X.organization_id = ? AND X.status = 'POSTED'
        AND ${_noPostedEntry}
      ORDER BY X.payment_date ASC, X.payment_number ASC
    ''', [organizationId]);

    for (final r in payRows) {
      final hasAlloc = ((r['alloc_count'] as num?) ?? 0) > 0;
      result.add(OrphanPosting(
        isInvoice: false,
        id: r['id'] as String,
        number: r['payment_number'] as String,
        typeLabel: r['payment_type'] == 'RECEIPT' ? 'سند قبض' : 'سند صرف',
        date: r['payment_date'] as String,
        amount: (r['amount'] as num).toInt(),
        partyName: r['party_name'] as String?,
        repairable: !hasAlloc,
        reason: hasAlloc
            ? 'السند موزّع على فواتير. إعادة ترحيله قد تضاعف المدفوع على تلك الفواتير، لذلك يحتاج مراجعة المحاسب.'
            : 'مرحّل بلا قيد محاسبي. سيُنشأ القيد الناقص فقط دون تغيير أي مبلغ.',
      ));
    }

    return result;
  }

  /// Lines of the invoice booked on a header (parent) account.
  Future<List<Map<String, Object?>>> _headerAccountLines(
      dynamic db, String invoiceId, String organizationId) async {
    return await db.rawQuery('''
      SELECT l.id AS line_id, l.account_id AS account_id,
             a.account_type AS account_type
      FROM ${DatabaseConstants.tableInvoiceLines} l
      JOIN ${DatabaseConstants.tableChartOfAccounts} a
        ON a.id = l.account_id AND a.organization_id = l.organization_id
      WHERE l.invoice_id = ? AND l.organization_id = ?
        AND EXISTS (SELECT 1 FROM ${DatabaseConstants.tableChartOfAccounts} c
                    WHERE c.parent_id = l.account_id
                      AND c.organization_id = l.organization_id)
    ''', [invoiceId, organizationId]);
  }

  /// Postable accounts of the same type as the header account used by the
  /// invoice lines (e.g. revenue leaves for a sales invoice).
  Future<List<AccountChoice>> candidateAccounts(
      String invoiceId, String organizationId) async {
    final db = await _dbHelper.database;
    final bad = await _headerAccountLines(db, invoiceId, organizationId);
    if (bad.isEmpty) return const [];
    final type = bad.first['account_type'] as String;
    final rows = await db.rawQuery('''
      SELECT a.id, a.account_code, a.account_name_ar
      FROM ${DatabaseConstants.tableChartOfAccounts} a
      WHERE a.organization_id = ? AND a.account_type = ? AND a.is_active = 1
        AND NOT EXISTS (SELECT 1 FROM ${DatabaseConstants.tableChartOfAccounts} c
                        WHERE c.parent_id = a.id
                          AND c.organization_id = a.organization_id)
      ORDER BY a.account_code ASC
    ''', [organizationId, type]);
    return [
      for (final r in rows)
        AccountChoice(r['id'] as String, r['account_code'] as String,
            r['account_name_ar'] as String)
    ];
  }

  /// Creates the missing journal entry of an invoice. Throws an Exception
  /// with a readable Arabic message on failure; the invoice is then exactly
  /// as it was before the call.
  Future<void> repairInvoice(String id, String organizationId,
      {String? replacementAccountId}) async {
    final db = await _dbHelper.database;
    final inv = await _invoiceRepo.getInvoiceById(id, organizationId);
    if (inv == null) throw Exception('الفاتورة غير موجودة.');
    if (!inv.isPosted) {
      throw Exception('هذه الفاتورة ليست مرحّلة، فلا تحتاج إصلاحاً.');
    }
    final orphans = await findOrphans(organizationId);
    final match = orphans.where((o) => o.isInvoice && o.id == id).toList();
    if (match.isEmpty) {
      throw Exception('هذه الفاتورة لها قيد محاسبي سليم، فلا تحتاج إصلاحاً.');
    }
    if (!match.first.repairable) throw Exception(match.first.reason);

    final entryId = 'je_inv_${inv.id}';
    final paid = inv.paidAmount;
    final payStatus = inv.paymentStatus;
    final updatedAt = DateTime.now().toIso8601String();

    // Header-account lines: the chosen postable account must be valid and of
    // the same type; the original accounts are remembered for rollback.
    final badLines = await _headerAccountLines(db, id, organizationId);
    final originalAccounts = <String, String>{
      for (final b in badLines)
        b['line_id'] as String: b['account_id'] as String
    };
    if (badLines.isNotEmpty) {
      if (replacementAccountId == null) {
        throw Exception('اختر حساباً فرعياً قابلاً للترحيل لبنود الفاتورة.');
      }
      final ok = (await candidateAccounts(id, organizationId))
          .any((a) => a.id == replacementAccountId);
      if (!ok) throw Exception('الحساب المختار غير مناسب لهذه الفاتورة.');
      for (final lineId in originalAccounts.keys) {
        await db.update(
          DatabaseConstants.tableInvoiceLines,
          {'account_id': replacementAccountId},
          where: 'id = ? AND organization_id = ?',
          whereArgs: [lineId, organizationId],
        );
      }
    }

    // postInvoice() refuses an already-POSTED invoice, so reopen it for the
    // duration of the call only.
    await db.update(
      DatabaseConstants.tableInvoices,
      {'status': 'DRAFT'},
      where: 'id = ? AND organization_id = ?',
      whereArgs: [id, organizationId],
    );
    try {
      await _invoiceRepo.postInvoice(id, organizationId);
    } catch (e) {
      for (final entry in originalAccounts.entries) {
        await db.update(
          DatabaseConstants.tableInvoiceLines,
          {'account_id': entry.value},
          where: 'id = ? AND organization_id = ?',
          whereArgs: [entry.key, organizationId],
        );
      }
      await _restoreInvoice(id, organizationId, entryId, paid, payStatus);
      rethrow;
    }
    // postInvoice() resets the payment fields; put the stored values back.
    await db.update(
      DatabaseConstants.tableInvoices,
      {
        'paid_amount': paid,
        'payment_status': payStatus,
        'updated_at': updatedAt,
      },
      where: 'id = ? AND organization_id = ?',
      whereArgs: [id, organizationId],
    );
  }

  Future<void> _restoreInvoice(String id, String organizationId,
      String entryId, int paid, String payStatus) async {
    final db = await _dbHelper.database;
    final je = await db.query(
      DatabaseConstants.tableJournalEntries,
      columns: ['id'],
      where: 'id = ? AND organization_id = ?',
      whereArgs: [entryId, organizationId],
      limit: 1,
    );
    await db.update(
      DatabaseConstants.tableInvoices,
      {
        'status': 'POSTED',
        'paid_amount': paid,
        'payment_status': payStatus,
        // If the entry was written before the failure, keep the link.
        if (je.isNotEmpty) 'journal_entry_id': entryId,
      },
      where: 'id = ? AND organization_id = ?',
      whereArgs: [id, organizationId],
    );
  }

  /// Creates the missing journal entry of a voucher that has no allocations.
  Future<void> repairPayment(String id, String organizationId) async {
    final db = await _dbHelper.database;
    final orphans = await findOrphans(organizationId);
    final match = orphans.where((o) => !o.isInvoice && o.id == id).toList();
    if (match.isEmpty) {
      throw Exception('هذا السند له قيد محاسبي سليم، فلا يحتاج إصلاحاً.');
    }
    if (!match.first.repairable) throw Exception(match.first.reason);

    final entryId = 'je_pay_$id';
    await db.update(
      DatabaseConstants.tablePayments,
      {'status': 'DRAFT'},
      where: 'id = ? AND organization_id = ?',
      whereArgs: [id, organizationId],
    );
    try {
      await _paymentRepo.postPayment(id, organizationId);
    } catch (e) {
      final je = await db.query(
        DatabaseConstants.tableJournalEntries,
        columns: ['id'],
        where: 'id = ? AND organization_id = ?',
        whereArgs: [entryId, organizationId],
        limit: 1,
      );
      await db.update(
        DatabaseConstants.tablePayments,
        {
          'status': 'POSTED',
          if (je.isNotEmpty) 'journal_entry_id': entryId,
        },
        where: 'id = ? AND organization_id = ?',
        whereArgs: [id, organizationId],
      );
      rethrow;
    }
  }
}
