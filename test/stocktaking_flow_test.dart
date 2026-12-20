import 'package:algabri_erp/core/constants/database_constants.dart';
import 'package:algabri_erp/core/database/database_helper.dart';
import 'package:algabri_erp/features/inventory/data/inventory_repository.dart';
import 'package:algabri_erp/features/inventory/models/item_model.dart';
import 'package:algabri_erp/features/inventory/models/stock_document_line_model.dart';
import 'package:algabri_erp/features/inventory/models/stock_document_model.dart';
import 'package:algabri_erp/features/organizations/data/organization_repository.dart';
import 'package:algabri_erp/features/organizations/models/organization_model.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

/// Regression: approving a stocktaking session failed with a FOREIGN KEY error
/// (the adjustment lines used the literal unit id 'base'), and a session with
/// both surplus and deficit lines produced one wrongly-signed document.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  sqfliteFfiInit();
  databaseFactory = databaseFactoryFfi;

  const orgId = 'org_stk_flow';

  tearDownAll(() async {
    await DatabaseHelper.instance.close();
  });

  test('stocktaking with surplus and deficit posts correct stock', () async {
    await DatabaseHelper.instance.close();
    DatabaseHelper.databaseNameOverride =
        'stk_flow_${DateTime.now().microsecondsSinceEpoch}.db';
    final now = DateTime.now();
    await OrganizationRepository().createOrganization(Organization(
        id: orgId,
        name: 'منشأة اختبار الجرد',
        code: 'STK1',
        baseCurrencyCode: 'YER',
        createdAt: now,
        updatedAt: now));

    final repo = InventoryRepository();
    final wh = (await repo.getWarehouses(orgId)).first;
    final unit = (await repo.getUnitsOfMeasure(orgId)).first;
    final iso = now.toUtc().toIso8601String();

    for (final c in ['A', 'B']) {
      await repo.createItem(ItemModel(
        id: 'item_$c',
        organizationId: orgId,
        itemCode: 'SKU-$c',
        nameAr: 'صنف $c',
        itemType: ItemType.merchandise,
        baseUnitId: unit.id,
        purchasePrice: 5000,
        sellingPrice: 8000,
        createdAt: iso,
      ));
    }

    const docId = 'stk_doc_open';
    await repo.saveStockDocument(
      document: StockDocumentModel(
        id: docId,
        organizationId: orgId,
        documentNumber: 'STK-RC-T-0001',
        documentType: StockDocumentType.receipt,
        documentDate: '2026-12-20',
        destinationWarehouseId: wh.id,
        status: StockDocumentStatus.draft,
        totalCost: 100000,
        createdAt: iso,
      ),
      lines: [
        for (var i = 0; i < 2; i++)
          StockDocumentLineModel(
            id: 'line_${docId}_$i',
            organizationId: orgId,
            documentId: docId,
            lineNumber: i + 1,
            itemId: i == 0 ? 'item_A' : 'item_B',
            unitId: unit.id,
            quantity: 10000,
            conversionFactor: 1000,
            baseQuantity: 10000,
            unitCost: 5000,
            totalCost: 50000,
          ),
      ],
    );
    await repo.postStockDocument(docId, orgId);

    final session = await repo.startStocktakingSession(
        organizationId: orgId, warehouseId: wh.id);
    expect(session.lines, hasLength(2));
    for (final l in session.lines) {
      await repo.updateStocktakingCount(
        lineId: l.id,
        organizationId: orgId,
        countedQuantity: l.itemId == 'item_A' ? 8000 : 12000,
      );
    }

    final adj = await repo.postStocktakingAdjustment(session.id, orgId);
    expect(adj.status, StockDocumentStatus.posted);

    expect(await repo.getItemStock('item_A', orgId), 8000);
    expect(await repo.getItemStock('item_B', orgId), 12000);

    final after = await repo.getStocktakingSessionById(session.id, orgId);
    expect(after!.isPosted, isTrue);
  });
}
