import 'package:core/application/application.dart';
import 'package:core/domain/domain.dart';
import 'package:test/test.dart';

void main() {
  const storeId = 't1';
  late InMemoryProductRepository products;
  late InMemoryStockMovementRepository movements;
  late ListProductReceiptHistory listHistory;

  setUp(() {
    products = InMemoryProductRepository();
    movements = InMemoryStockMovementRepository();
    final sessions = InMemorySessionProvider.supervisor();
    listHistory = ListProductReceiptHistory(products, movements, sessions);
  });

  test('SC-196-01 últimas recepciones con guía y lote', () async {
    final product = Product.create(
      id: 'p1',
      storeId: storeId,
      name: 'Yogurt',
      salePriceClp: 500,
      initialStock: 0,
    );
    await products.save(product);

    await movements.save(
      StockMovement.record(
        storeId: storeId,
        productId: 'p1',
        delta: 10,
        reason: StockAdjustmentReason.recepcion,
        guideRef: 'GD-100',
        lotRef: 'L-22',
        lotExpiry: DateTime.utc(2027, 6, 1),
        createdAt: DateTime.utc(2026, 3, 1),
      ),
    );
    await movements.save(
      StockMovement.record(
        storeId: storeId,
        productId: 'p1',
        delta: 5,
        reason: StockAdjustmentReason.recepcion,
        guideRef: 'GD-101',
        lotRef: 'L-23',
        createdAt: DateTime.utc(2026, 3, 5),
      ),
    );
    await movements.save(
      StockMovement.record(
        storeId: storeId,
        productId: 'p1',
        delta: -2,
        reason: StockAdjustmentReason.merma,
      ),
    );

    final items = await listHistory(storeId, 'p1');
    expect(items, hasLength(2));
    expect(items.first.guideRef, 'GD-101');
    expect(items.first.lotRef, 'L-23');
    expect(items.last.guideRef, 'GD-100');
    expect(items.last.lotExpiry, DateTime.utc(2027, 6, 1));
  });

  test('SC-196-02 producto inexistente → NotFound', () async {
    expect(
      () => listHistory(storeId, 'missing'),
      throwsA(isA<NotFoundFailure>()),
    );
  });
}