import 'package:core/api/api.dart';
import 'package:core/application/application.dart';
import 'package:test/test.dart';

void main() {
  const storeId = 't1';

  test('SC-172-04 cajero sin permiso', () async {
    final shifts = InMemoryShiftRepository();
    final sales = InMemorySaleRepository();
    final movements = InMemoryShiftCashMovementRepository();
    final sessions = InMemorySessionProvider.cajero();
    final service = ShiftService(
      shiftRepository: shifts,
      saleRepository: sales,
      shiftCashMovementRepository: movements,
      sessionProvider: sessions,
    );
    await OpenShift(shifts)(storeId, 0);
    final open = await shifts.findOpenByStore(storeId);
    final result = await service.recordCashMovement(
      storeId,
      open!.id,
      const RecordShiftCashMovementRequest(
        kind: 'INGRESO',
        amountClp: 1000,
      ),
    );
    expect(result, isA<ApiFailure<ShiftCashMovementResponse>>());
    expect(
      (result as ApiFailure<ShiftCashMovementResponse>).statusCode,
      403,
    );
  });

  test('SC-172-06 API lista movimientos tras ingresos', () async {
    final shifts = InMemoryShiftRepository();
    final sales = InMemorySaleRepository();
    final movements = InMemoryShiftCashMovementRepository();
    final sessions = InMemorySessionProvider.supervisor();
    final service = ShiftService(
      shiftRepository: shifts,
      saleRepository: sales,
      shiftCashMovementRepository: movements,
      sessionProvider: sessions,
    );
    await OpenShift(shifts)(storeId, 10_000);
    final open = await shifts.findOpenByStore(storeId);
    final shiftId = open!.id;

    final first = await service.recordCashMovement(
      storeId,
      shiftId,
      const RecordShiftCashMovementRequest(kind: 'INGRESO', amountClp: 1000),
    );
    expect(first, isA<ApiSuccess<ShiftCashMovementResponse>>());
    await service.recordCashMovement(
      storeId,
      shiftId,
      const RecordShiftCashMovementRequest(
        kind: 'RETIRO',
        amountClp: 500,
        note: 'Prueba',
      ),
    );

    final list = await service.listCashMovements(storeId, shiftId);
    expect(list, isA<ApiSuccess<ListShiftCashMovementsResponse>>());
    final items = (list as ApiSuccess<ListShiftCashMovementsResponse>).data.items;
    expect(items, hasLength(2));
    expect(items.first.kind, 'INGRESO');
    expect(items.last.kind, 'RETIRO');
  });
}