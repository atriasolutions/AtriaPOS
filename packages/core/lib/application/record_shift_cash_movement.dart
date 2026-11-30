import '../domain/domain.dart';
import 'auth_helpers.dart';
import 'ports/sale_repository.dart';
import 'ports/session_provider.dart';
import 'ports/shift_cash_movement_repository.dart';
import 'ports/shift_repository.dart';
import 'ports/trusted_clock.dart';

class RecordShiftCashMovementInput {
  const RecordShiftCashMovementInput({
    required this.storeId,
    required this.shiftId,
    required this.kind,
    required this.amountClp,
    this.note,
  });

  final StoreId storeId;
  final ShiftId shiftId;
  final ShiftCashMovementKind kind;
  final int amountClp;
  final String? note;
}

class RecordShiftCashMovement {
  RecordShiftCashMovement(
    this._shifts,
    this._sales,
    this._movements,
    this._sessions, [
    TrustedClock? clock,
  ]) : _clock = clock ?? MutableTrustedClock();

  final ShiftRepository _shifts;
  final SaleRepository _sales;
  final ShiftCashMovementRepository _movements;
  final SessionProvider _sessions;
  final TrustedClock _clock;

  Future<ShiftCashMovement> call(RecordShiftCashMovementInput input) async {
    AuthPolicy.require(
      requireActiveSession(_sessions),
      Permission.cerrarCaja,
    );
    final actorId = requireActiveSession(_sessions).userId;
    final shift = await _shifts.findById(input.storeId, input.shiftId);
    if (shift == null) {
      throw NotFoundFailure(
        'Turno no encontrado',
        details: {'shiftId': input.shiftId},
      );
    }
    if (!shift.isOpen) {
      throw const ValidationFailure(
        'No se pueden registrar movimientos en un turno cerrado',
      );
    }
    final sales = await _sales.listByShift(input.storeId, input.shiftId);
    final existing =
        await _movements.listByShift(input.storeId, input.shiftId);
    final expected =
        shiftExpectedCashClp(shift.openingCashClp, sales, existing);
    if (input.kind == ShiftCashMovementKind.retiro &&
        expected - input.amountClp < 0) {
      throw const ValidationFailure(
        'El retiro dejaría el efectivo esperado en negativo',
      );
    }
    final movement = ShiftCashMovement.create(
      storeId: input.storeId,
      shiftId: input.shiftId,
      kind: input.kind,
      amountClp: input.amountClp,
      createdAt: _clock.now(),
      actorUserId: actorId,
      noteRaw: input.note,
    );
    await _movements.save(movement);
    return movement;
  }
}