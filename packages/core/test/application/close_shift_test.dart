import 'package:core/application/application.dart';
import 'package:core/domain/domain.dart';
import 'package:test/test.dart';

void main() {
  const storeId = 't1';
  late InMemoryShiftRepository shifts;
  late InMemorySaleRepository sales;
  late OpenShift openShift;
  late CloseShift closeShift;
  late InMemoryShiftCashMovementRepository movements;

  setUp(() {
    shifts = InMemoryShiftRepository();
    sales = InMemorySaleRepository();
    movements = InMemoryShiftCashMovementRepository();
    openShift = OpenShift(shifts);
    final sessions = InMemorySessionProvider.supervisor();
    closeShift = CloseShift(shifts, sales, movements, sessions);
  });

  test('SC-041-01 cierre con venta efectivo', () async {
    final shift = await openShift(storeId, 50000);
    await sales.save(
      Sale(
        id: 'sale1',
        storeId: storeId,
        shiftId: shift.id,
        cartId: 'cart1',
        lines: const [],
        payments: [
          Payment(method: PaymentMethod.efectivo, amountClp: 1000),
        ],
        totalClp: 1000,
        changeClp: 0,
        createdAt: DateTime.utc(2026, 1, 1),
      ),
    );
    final report = await closeShift(storeId, shift.id, 51000);
    expect(report.salesTotalClp, 1000);
    expect(report.expectedCashClp, 51000);
    expect(report.differenceClp, 0);
  });

  test('SC-032-07 cierre ignora venta anulada', () async {
    final shift = await openShift(storeId, 50000);
    await sales.save(
      Sale(
        id: 'sale_ok',
        storeId: storeId,
        shiftId: shift.id,
        cartId: 'cart1',
        lines: const [],
        payments: [
          Payment(method: PaymentMethod.efectivo, amountClp: 1000),
        ],
        totalClp: 1000,
        changeClp: 0,
        createdAt: DateTime.utc(2026, 1, 1),
      ),
    );
    await sales.save(
      Sale(
        id: 'sale_void',
        storeId: storeId,
        shiftId: shift.id,
        cartId: 'cart2',
        lines: const [],
        payments: [
          Payment(method: PaymentMethod.efectivo, amountClp: 5000),
        ],
        totalClp: 5000,
        changeClp: 0,
        createdAt: DateTime.utc(2026, 1, 1),
        status: SaleStatus.anulada,
      ),
    );
    final report = await closeShift(storeId, shift.id, 51000);
    expect(report.salesTotalClp, 1000);
    expect(report.expectedCashClp, 51000);
  });

  test('SC-174-01 totales por medio con venta combinada', () async {
    final shift = await openShift(storeId, 0);
    await sales.save(
      Sale(
        id: 'sale_mixed',
        storeId: storeId,
        shiftId: shift.id,
        cartId: 'cart1',
        lines: const [],
        payments: [
          Payment(method: PaymentMethod.efectivo, amountClp: 6000),
          Payment(method: PaymentMethod.debito, amountClp: 4000),
        ],
        totalClp: 10000,
        changeClp: 0,
        createdAt: DateTime.utc(2026, 1, 1),
      ),
    );
    final report = await closeShift(storeId, shift.id, 6000);
    expect(report.paymentTotalsClp[PaymentMethod.efectivo], 6000);
    expect(report.paymentTotalsClp[PaymentMethod.debito], 4000);
    expect(report.expectedCashClp, 6000);
  });

  test('SC-174-02 totales excluyen venta anulada', () async {
    final shift = await openShift(storeId, 0);
    await sales.save(
      Sale(
        id: 'sale_ok',
        storeId: storeId,
        shiftId: shift.id,
        cartId: 'cart1',
        lines: const [],
        payments: [
          Payment(method: PaymentMethod.efectivo, amountClp: 1000),
        ],
        totalClp: 1000,
        changeClp: 0,
        createdAt: DateTime.utc(2026, 1, 1),
      ),
    );
    await sales.save(
      Sale(
        id: 'sale_void',
        storeId: storeId,
        shiftId: shift.id,
        cartId: 'cart2',
        lines: const [],
        payments: [
          Payment(method: PaymentMethod.debito, amountClp: 9000),
        ],
        totalClp: 9000,
        changeClp: 0,
        createdAt: DateTime.utc(2026, 1, 1),
        status: SaleStatus.anulada,
      ),
    );
    final report = await closeShift(storeId, shift.id, 1000);
    expect(report.paymentTotalsClp[PaymentMethod.efectivo], 1000);
    expect(report.paymentTotalsClp[PaymentMethod.debito], 0);
  });

  test('SC-172-05 ingreso de caja aumenta efectivo esperado', () async {
    final shift = await openShift(storeId, 1000);
    await movements.save(
      ShiftCashMovement(
        id: 'm1',
        storeId: storeId,
        shiftId: shift.id,
        kind: ShiftCashMovementKind.ingreso,
        amountClp: 500,
        createdAt: DateTime.utc(2026, 1, 1),
        actorUserId: 'usr_sup',
      ),
    );
    final report = await closeShift(storeId, shift.id, 1500);
    expect(report.expectedCashClp, 1500);
  });

  test('SC-041-02 cerrar turno inexistente → NO_ENCONTRADO', () async {
    expect(
      () => closeShift(storeId, 'nope', 100),
      throwsA(isA<NotFoundFailure>()),
    );
  });
}