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

/// Regression: posting a stock document used to fail with
/// "table audit_logs has no column named entity_name" because the inventory
/// repository wrote columns that the real audit_logs schema does not have.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  sqfliteFfiInit();
  databaseFactory = databaseFactoryFfi;

  const orgId = 'org_inv_audit';

  tearDownAll(() async {
    await DatabaseHelper.instance.close();
  });

  test('posting a receipt writes a valid audit_logs row', () async {
    await DatabaseHelper.instance.close();
    DatabaseHelper.databaseNameOverride =
        'inv_audit_${DateTime.now().microsecondsSinceEpoch}.db';
    final now = DateTime.now();
    await OrganizationRepository().createOrganization(Organization(
        id: orgId,
        name: 'منشأة اختبار المخزون',
        code: 'INV1',
        baseCurrencyCode: 'YER',
        createdAt: now,
        updatedAt: now));

    final repo = InventoryRepository();
    final warehouses = await repo.getWarehouses(orgId);
    final units = await repo.getUnitsOfMeasure(orgId);
    expect(warehouses, isNotEmpty);
    expect(units, isNotEmpty);

    final iso = now.toUtc().toIso8601String();
    await repo.createItem(ItemModel(
      id: 'item_audit_1',
      organizationId: orgId,
      itemCode: 'SKU-A1',
      nameAr: 'صنف اختبار',
      itemType: ItemType.merchandise,
      baseUnitId: units.first.id,
      purchasePrice: 5000,
      sellingPrice: 8000,
      createdAt: iso,
    ));

    const docId = 'stk_doc_audit_1';
    await repo.saveStockDocument(
      document: StockDocumentModel(
        id: docId,
        organizationId: orgId,
        documentNumber: 'STK-RC-TEST-0001',
        documentType: StockDocumentType.receipt,
        documentDate: '2026-12-20',
        destinationWarehouseId: warehouses.first.id,
        status: StockDocumentStatus.draft,
        totalCost: 50000,
        createdAt: iso,
      ),
      lines: [
        StockDocumentLineModel(
          id: 'line_${docId}_1',
          organizationId: orgId,
          documentId: docId,
          lineNumber: 1,
          itemId: 'item_audit_1',
          unitId: units.first.id,
          quantity: 10000,
          conversionFactor: 1000,
          baseQuantity: 10000,
          unitCost: 5000,
          totalCost: 50000,
        ),
      ],
    );

    await repo.postStockDocument(docId, orgId);

    final db = await DatabaseHelper.instance.database;
    final rows = await db.query(
      DatabaseConstants.tableAuditLogs,
      where: 'table_name = ? AND record_id = ? AND action = ?',
      whereArgs: [DatabaseConstants.tableStockDocuments, docId, 'POST'],
    );
    expect(rows, hasLength(1));
    expect(await repo.getItemStock('item_audit_1', orgId), 10000);

    // Regression: filtering items by warehouse used to return nothing because
    // the warehouse placeholder (in the JOIN) was bound to the wrong value.
    final inWarehouse = await repo.getItems(
        organizationId: orgId, warehouseId: warehouses.first.id);
    expect(inWarehouse.map((i) => i.id), contains('item_audit_1'));
    expect(
        inWarehouse.firstWhere((i) => i.id == 'item_audit_1').currentStock,
        10000);

    // ...which made every stocktaking session start with zero items.
    final session = await repo.startStocktakingSession(
        organizationId: orgId, warehouseId: warehouses.first.id);
    expect(session.lines.map((l) => l.itemId), contains('item_audit_1'));
  });
}
