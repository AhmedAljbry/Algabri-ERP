import 'package:algabri_erp/core/constants/database_constants.dart';
import 'package:algabri_erp/core/database/database_helper.dart';
import 'package:algabri_erp/features/accounts/data/account_repository.dart';
import 'package:algabri_erp/features/invoices/data/invoice_repository.dart';
import 'package:algabri_erp/features/invoices/models/invoice_line_model.dart';
import 'package:algabri_erp/features/invoices/models/invoice_model.dart';
import 'package:algabri_erp/features/organizations/data/organization_repository.dart';
import 'package:algabri_erp/features/organizations/models/organization_model.dart';
import 'package:algabri_erp/features/parties/data/party_repository.dart';
import 'package:algabri_erp/features/parties/models/party_model.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

/// Regression: the "post invoice" button on the create-invoice screen saved
/// the header as POSTED and then called postInvoice(), which refused with
/// "الفاتورة مرحّلة مسبقاً". The screen must save a DRAFT and let
/// saveInvoice(autoPost: true) post it and create the journal entry.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  sqfliteFfiInit();
  databaseFactory = databaseFactoryFfi;

  const orgId = 'org_inv_post';

  tearDownAll(() async {
    await DatabaseHelper.instance.close();
  });

  InvoiceModel header(String id, String status) => InvoiceModel(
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
        status: status,
      );

  test('a DRAFT header with autoPost posts and creates a journal entry',
      () async {
    await DatabaseHelper.instance.close();
    DatabaseHelper.databaseNameOverride =
        'inv_post_${DateTime.now().microsecondsSinceEpoch}.db';
    final now = DateTime.now();
    await OrganizationRepository().createOrganization(Organization(
        id: orgId,
        name: 'منشأة اختبار الفواتير',
        code: 'INVP',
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

    await PartyRepository().createParty(PartyModel(
        id: 'cust_1',
        organizationId: orgId,
        code: 'C-001',
        partyType: 'CUSTOMER',
        nameAr: 'عميل اختبار',
        createdAt: now.toIso8601String(),
        updatedAt: now.toIso8601String()));

    InvoiceLineModel lineFor(String invId) => InvoiceLineModel(
          id: 'line_${invId}_1',
          organizationId: orgId,
          invoiceId: invId,
          lineNumber: 1,
          accountId: revenueLeaf.id,
          itemDescription: 'خدمة اختبار',
          quantityScaled: 1000,
          unitPrice: 100000,
          discountAmount: 0,
          taxAmount: 1000,
          lineTotal: 101000,
        );

    final repo = InvoiceRepository();
    await repo.saveInvoice(
      invoice: header('inv_ok', 'DRAFT'),
      lines: [lineFor('inv_ok')],
      autoPost: true,
    );

    final saved = await repo.getInvoiceById('inv_ok', orgId);
    expect(saved, isNotNull);
    expect(saved!.isPosted, isTrue);
    expect(saved.journalEntryId, isNotNull);

    // The old screen behaviour (header already POSTED) must keep being
    // rejected, so the screen is the one that has to save a draft first.
    await expectLater(
      repo.saveInvoice(
        invoice: header('inv_bad', 'POSTED'),
        lines: [lineFor('inv_bad')],
        autoPost: true,
      ),
      throwsA(predicate((e) => e.toString().contains('مرحّلة مسبقاً'))),
    );
  });
}
