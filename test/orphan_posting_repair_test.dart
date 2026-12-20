import 'package:abu_ali/core/constants/database_constants.dart';
import 'package:abu_ali/core/database/database_helper.dart';
import 'package:abu_ali/features/accounts/data/account_repository.dart';
import 'package:abu_ali/features/invoices/data/invoice_repository.dart';
import 'package:abu_ali/features/invoices/models/invoice_line_model.dart';
import 'package:abu_ali/features/invoices/models/invoice_model.dart';
import 'package:abu_ali/features/maintenance/data/orphan_posting_repository.dart';
import 'package:abu_ali/features/organizations/data/organization_repository.dart';
import 'package:abu_ali/features/organizations/models/organization_model.dart';
import 'package:abu_ali/features/parties/data/party_repository.dart';
import 'package:abu_ali/features/parties/models/party_model.dart';
import 'package:abu_ali/features/payments/data/payment_repository.dart';
import 'package:abu_ali/features/payments/models/payment_allocation_model.dart';
import 'package:abu_ali/features/payments/models/payment_model.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

/// The old create screens saved the header as POSTED before posting, which
/// left POSTED invoices / vouchers with no journal entry. These tests create
/// exactly that state and check the repair tool:
///  * finds them (and ignores healthy records),
///  * creates the missing entry without touching paid amounts,
///  * refuses the cases that are not provably safe,
///  * leaves the record untouched when the repair fails.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  sqfliteFfiInit();
  databaseFactory = databaseFactoryFfi;

  const orgId = 'org_orphans';

  tearDownAll(() async {
    await DatabaseHelper.instance.close();
  });

  InvoiceModel header(String id, String status,
          {String payStatus = 'UNPAID', int paid = 0}) =>
      InvoiceModel(
        id: id,
        organizationId: orgId,
        partyId: 'cust_1',
        invoiceType: 'SALES',
        invoiceNumber: 'INV-T-$id',
        issueDate: '2026-12-20',
        dueDate: '2026-12-20',
        currencyCode: 'YER',
        exchangeRateScaled: DatabaseConstants.exchangeRateScale,
        subtotal: 100000,
        taxAmount: 1000,
        discountAmount: 0,
        totalAmount: 101000,
        paidAmount: paid,
        paymentStatus: payStatus,
        status: status,
      );

  test('orphan invoices and vouchers are found and repaired safely', () async {
    await DatabaseHelper.instance.close();
    DatabaseHelper.databaseNameOverride =
        'orphans_${DateTime.now().microsecondsSinceEpoch}.db';
    final now = DateTime.now();
    await OrganizationRepository().createOrganization(Organization(
        id: orgId,
        name: 'منشأة اختبار الإصلاح',
        code: 'ORPH',
        baseCurrencyCode: 'YER',
        createdAt: now,
        updatedAt: now));

    final accountRepo = AccountRepository();
    var accounts = await accountRepo.getAccountsFlat(orgId);
    if (accounts.isEmpty) {
      await accountRepo.seedStandardChartOfAccounts(orgId, 'YER');
      accounts = await accountRepo.getAccountsFlat(orgId);
    }
    final parentIds = accounts.map((a) => a.parentId).whereType<String>();
    final revenueLeaf = accounts.firstWhere(
        (a) => a.accountType == 'REVENUE' && !parentIds.contains(a.id));
    final cash = accounts.firstWhere((a) => a.isCashBank);

    await PartyRepository().createParty(PartyModel(
        id: 'cust_1',
        organizationId: orgId,
        code: 'C-001',
        partyType: 'CUSTOMER',
        nameAr: 'عميل اختبار',
        createdAt: now.toIso8601String(),
        updatedAt: now.toIso8601String()));

    final revenueHeader = accounts.firstWhere(
        (a) => a.accountType == 'REVENUE' && parentIds.contains(a.id));
    final expenseLeaf = accounts.firstWhere(
        (a) => a.accountType == 'EXPENSE' && !parentIds.contains(a.id));

    InvoiceLineModel lineFor(String invId, {String? accountId}) => InvoiceLineModel(
          id: 'line_${invId}_1',
          organizationId: orgId,
          invoiceId: invId,
          lineNumber: 1,
          accountId: accountId ?? revenueLeaf.id,
          itemDescription: 'خدمة اختبار',
          quantityScaled: 1000,
          unitPrice: 100000,
          discountAmount: 0,
          taxAmount: 1000,
          lineTotal: 101000,
        );

    final invRepo = InvoiceRepository();
    final payRepo = PaymentRepository();
    final repair = OrphanPostingRepository();
    final db = await DatabaseHelper.instance.database;

    // A healthy posted invoice (must never be listed).
    await invRepo.saveInvoice(
        invoice: header('inv_ok', 'DRAFT'),
        lines: [lineFor('inv_ok')],
        autoPost: true);

    // Orphan credit invoice with a PARTIAL payment already recorded on it.
    await expectLater(
      invRepo.saveInvoice(
          invoice: header('inv_orphan', 'POSTED',
              payStatus: 'PARTIALLY_PAID', paid: 30000),
          lines: [lineFor('inv_orphan')],
          autoPost: true),
      throwsA(predicate((e) => e.toString().contains('مرحّلة مسبقاً'))),
    );
    // Orphan CASH invoice (PAID): not provably safe -> manual review.
    await expectLater(
      invRepo.saveInvoice(
          invoice:
              header('inv_cash', 'POSTED', payStatus: 'PAID', paid: 101000),
          lines: [lineFor('inv_cash')],
          autoPost: true),
      throwsA(predicate((e) => e.toString().contains('مرحّلة مسبقاً'))),
    );
    // Orphan invoice that cannot be posted (no lines) -> repair must fail
    // and leave it exactly as it was.
    await expectLater(
      invRepo.saveInvoice(
          invoice: header('inv_nolines', 'POSTED', paid: 0),
          lines: const [],
          autoPost: true),
      throwsA(isA<Exception>()),
    );

    // Orphan invoice whose line sits on a HEADER account (the old default).
    await expectLater(
      invRepo.saveInvoice(
          invoice: header('inv_hdr', 'POSTED'),
          lines: [lineFor('inv_hdr', accountId: revenueHeader.id)],
          autoPost: true),
      throwsA(predicate((e) => e.toString().contains('مرحّلة مسبقاً'))),
    );

    // Orphan voucher without allocations.
    PaymentModel voucher(String id, int amount, int allocated) => PaymentModel(
          id: id,
          organizationId: orgId,
          partyId: 'cust_1',
          cashBankAccountId: cash.id,
          paymentType: 'RECEIPT',
          paymentNumber: 'RC-T-$id',
          paymentDate: '2026-12-20',
          currencyCode: 'YER',
          exchangeRateScaled: DatabaseConstants.exchangeRateScale,
          amount: amount,
          allocatedAmount: allocated,
          unallocatedAmount: amount - allocated,
          status: 'POSTED',
        );
    await expectLater(
      payRepo.savePayment(
          payment: voucher('pay_free', 50000, 0),
          allocations: const [],
          autoPost: true),
      throwsA(predicate((e) => e.toString().contains('مرحّل مسبقاً'))),
    );
    // Orphan voucher allocated to the healthy invoice.
    await expectLater(
      payRepo.savePayment(
          payment: voucher('pay_alloc', 40000, 40000),
          allocations: [
            PaymentAllocationModel(
              id: 'alloc_1',
              organizationId: orgId,
              paymentId: 'pay_alloc',
              invoiceId: 'inv_ok',
              allocatedAmount: 40000,
              allocationDate: '2026-12-20',
            ),
          ],
          autoPost: true),
      throwsA(predicate((e) => e.toString().contains('مرحّل مسبقاً'))),
    );

    // ---- detection (read-only) ----
    final found = await repair.findOrphans(orgId);
    final byId = {for (final o in found) o.id: o};
    expect(byId.containsKey('inv_ok'), isFalse);
    expect(byId['inv_orphan']?.repairable, isTrue);
    expect(byId['inv_cash']?.repairable, isFalse);
    expect(byId['inv_nolines']?.repairable, isTrue); // fails on repair
    expect(byId['pay_free']?.repairable, isTrue);
    expect(byId['pay_alloc']?.repairable, isFalse);

    // ---- repair invoice: entry created, payment fields untouched ----
    await repair.repairInvoice('inv_orphan', orgId);
    final fixed = await invRepo.getInvoiceById('inv_orphan', orgId);
    expect(fixed!.isPosted, isTrue);
    expect(fixed.journalEntryId, isNotNull);
    expect(fixed.paidAmount, 30000);
    expect(fixed.paymentStatus, 'PARTIALLY_PAID');
    final je = await db.query(DatabaseConstants.tableJournalEntries,
        where: 'id = ?', whereArgs: [fixed.journalEntryId]);
    expect(je.single['status'], 'POSTED');
    expect(je.single['total_base_debit'], je.single['total_base_credit']);
    expect(
        (await repair.findOrphans(orgId)).any((o) => o.id == 'inv_orphan'),
        isFalse);

    // ---- header-account lines need a chosen postable account ----
    expect(byId['inv_hdr']?.needsAccountChoice, isTrue);
    final choices = await repair.candidateAccounts('inv_hdr', orgId);
    expect(choices, isNotEmpty);
    expect(choices.any((c) => c.id == revenueHeader.id), isFalse);
    await expectLater(repair.repairInvoice('inv_hdr', orgId), throwsException);
    await expectLater(
        repair.repairInvoice('inv_hdr', orgId,
            replacementAccountId: expenseLeaf.id),
        throwsException); // wrong account type is refused
    var hdrLine = await db.query(DatabaseConstants.tableInvoiceLines,
        where: 'invoice_id = ?', whereArgs: ['inv_hdr']);
    expect(hdrLine.single['account_id'], revenueHeader.id); // untouched
    expect((await invRepo.getInvoiceById('inv_hdr', orgId))!.journalEntryId,
        isNull);

    await repair.repairInvoice('inv_hdr', orgId,
        replacementAccountId: choices.first.id);
    hdrLine = await db.query(DatabaseConstants.tableInvoiceLines,
        where: 'invoice_id = ?', whereArgs: ['inv_hdr']);
    expect(hdrLine.single['account_id'], choices.first.id);
    final hdrFixed = await invRepo.getInvoiceById('inv_hdr', orgId);
    expect(hdrFixed!.isPosted, isTrue);
    expect(hdrFixed.journalEntryId, isNotNull);
    expect(hdrFixed.totalAmount, 101000);

    // ---- repair voucher without allocations ----
    await repair.repairPayment('pay_free', orgId);
    final fixedPay = await payRepo.getPaymentById('pay_free', orgId);
    expect(fixedPay!.isPosted, isTrue);
    expect(fixedPay.journalEntryId, isNotNull);

    // ---- not provably safe -> refused, nothing changes ----
    await expectLater(repair.repairInvoice('inv_cash', orgId), throwsException);
    await expectLater(repair.repairPayment('pay_alloc', orgId), throwsException);
    final allocPay = await payRepo.getPaymentById('pay_alloc', orgId);
    expect(allocPay!.isPosted, isTrue);
    expect(allocPay.journalEntryId, isNull);
    final okInv = await invRepo.getInvoiceById('inv_ok', orgId);
    expect(okInv!.paidAmount, 0); // allocation was NOT applied a second time

    // ---- failing repair puts the record back exactly as it was ----
    await expectLater(
        repair.repairInvoice('inv_nolines', orgId), throwsException);
    final stuck = await invRepo.getInvoiceById('inv_nolines', orgId);
    expect(stuck!.isPosted, isTrue);
    expect(stuck.journalEntryId, isNull);
    expect(stuck.paidAmount, 0);

    // ---- healthy records are refused too ----
    await expectLater(repair.repairInvoice('inv_ok', orgId), throwsException);

    // Ledger still balances across the whole organisation.
    final tot = await db.rawQuery('''
      SELECT SUM(l.base_debit) AS d, SUM(l.base_credit) AS c
      FROM ${DatabaseConstants.tableJournalEntryLines} l
      JOIN ${DatabaseConstants.tableJournalEntries} e ON e.id = l.journal_entry_id
      WHERE e.organization_id = ? AND e.status = 'POSTED'
    ''', [orgId]);
    expect(tot.single['d'], tot.single['c']);
  });
}
