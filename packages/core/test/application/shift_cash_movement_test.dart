import 'package:core/application/application.dart';
import 'package:core/domain/domain.dart';
import 'package:test/test.dart';

void main() {
  const storeId = 't1';
  late InMemoryShiftRepository shifts;
  late InMemorySaleRepository sales;
  late InMemoryShiftCashMovementRepository movements;
  late InMemorySessionProvider sessions;
  late OpenShift openShift;
  late RecordShiftCashMovement record;
  late ListShiftCashMovements list;

  setUp(() {
    shifts = InMemoryShiftRepository();
    sales = InMemorySaleRepository();
    movements = InMemoryShiftCashMovementRepository();
    sessions = InMemorySessionProvider.supervisor();
    openShift = OpenShift(shifts);
    record = RecordShiftCashMovement(shifts, sales, movements, sessions);
    list = ListShiftCashMovements(shifts, movements, sessions);
  });

  test('SC-172-01 ingreso persiste', () async {
    final shift = await openShift(storeId, 10000);
    final item = await record(
      RecordShiftCashMovementInput(
        storeId: storeId,
        shiftId: shift.id,
        kind: ShiftCashMovementKind.ingreso,
        amountClp: 5000,
        note: 'Cambio',
      ),
    );
    expect(item.amountClp, 5000);
    final listed = await list(storeId, shift.id);
    expect(listed, hasLength(1));
  });

  test('SC-172-02 retiro excesivo rechazado', () async {
    final shift = await openShift(storeId, 1000);
    expect(
      () => record(
        RecordShiftCashMovementInput(
          storeId: storeId,
          shiftId: shift.id,
          kind: ShiftCashMovementKind.retiro,
          amountClp: 5000,
        ),
      ),
      throwsA(isA<ValidationFailure>()),
    );
  });

  test('SC-172-03 turno cerrado rechazado', () async {
    final shift = await openShift(storeId, 10000);
    final closed = shift.close(countedCashClp: 10000, closedAt: DateTime.utc(2026, 1, 2));
    await shifts.save(closed);
    expect(
      () => record(
        RecordShiftCashMovementInput(
          storeId: storeId,
          shiftId: shift.id,
          kind: ShiftCashMovementKind.ingreso,
          amountClp: 100,
        ),
      ),
      throwsA(isA<ValidationFailure>()),
    );
  });
}