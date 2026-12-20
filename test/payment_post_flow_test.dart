import 'package:algabri_erp/core/constants/database_constants.dart';
import 'package:algabri_erp/core/database/database_helper.dart';
import 'package:algabri_erp/features/accounts/data/account_repository.dart';
import 'package:algabri_erp/features/organizations/data/organization_repository.dart';
import 'package:algabri_erp/features/organizations/models/organization_model.dart';
import 'package:algabri_erp/features/parties/data/party_repository.dart';
import 'package:algabri_erp/features/parties/models/party_model.dart';
import 'package:algabri_erp/features/payments/data/payment_repository.dart';
import 'package:algabri_erp/features/payments/models/payment_model.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

/// Regression: the "post" button on the create-payment screen saved the header
/// as POSTED and then called postPayment(), which refused with
/// "السند مرحّل مسبقاً". The screen must save a DRAFT and let
/// savePayment(autoPost: true) post it and create the journal entry.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  sqfliteFfiInit();
  databaseFactory = databaseFactoryFfi;

  const orgId = 'org_pay_post';

  tearDownAll(() async {
    await DatabaseHelper.instance.close();
  });

  PaymentModel receipt(String id, String status, String cashId) => PaymentModel(
        id: id,
        organizationId: orgId,
        partyId: 'cust_1',
        cashBankAccountId: cashId,
        paymentType: 'RECEIPT',
        paymentNumber: 'RC-T-$id',
        paymentDate: '2026-12-20',
        currencyCode: 'YER',
        exchangeRateScaled: DatabaseConstants.exchangeRateScale,
        amount: 100000,
        unallocatedAmount: 100000,
        status: status,
      );

  test('a DRAFT receipt with autoPost posts and creates a journal entry',
      () async {
    await DatabaseHelper.instance.close();
    DatabaseHelper.databaseNameOverride =
        'pay_post_${DateTime.now().microsecondsSinceEpoch}.db';
    final now = DateTime.now();
    await OrganizationRepository().createOrganization(Organization(
        id: orgId,
        name: 'منشأة اختبار السندات',
        code: 'PAYP',
        baseCurrencyCode: 'YER',
        createdAt: now,
        updatedAt: now));

    final accountRepo = AccountRepository();
    var accounts = await accountRepo.getAccountsFlat(orgId);
    if (accounts.isEmpty) {
      await accountRepo.seedStandardChartOfAccounts(orgId, 'YER');
      accounts = await accountRepo.getAccountsFlat(orgId);
    }
    final cash = accounts.firstWhere((a) => a.isCashBank);

    await PartyRepository().createParty(PartyModel(
        id: 'cust_1',
        organizationId: orgId,
        code: 'C-001',
        partyType: 'CUSTOMER',
        nameAr: 'عميل اختبار',
        createdAt: now.toIso8601String(),
        updatedAt: now.toIso8601String()));

    final repo = PaymentRepository();
    await repo.savePayment(
      payment: receipt('pay_ok', 'DRAFT', cash.id),
      allocations: const [],
      autoPost: true,
    );

    final saved = await repo.getPaymentById('pay_ok', orgId);
    expect(saved, isNotNull);
    expect(saved!.isPosted, isTrue);
    expect(saved.journalEntryId, isNotNull);

    // The old screen behaviour (header already POSTED) must stay rejected,
    // so the screen has to save a draft first.
    await expectLater(
      repo.savePayment(
        payment: receipt('pay_bad', 'POSTED', cash.id),
        allocations: const [],
        autoPost: true,
      ),
      throwsA(predicate((e) => e.toString().contains('مرحّل مسبقاً'))),
    );
  });
}
