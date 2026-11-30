import '../domain/domain.dart';
import 'auth_helpers.dart';
import 'ports/session_provider.dart';
import 'ports/shift_cash_movement_repository.dart';
import 'ports/shift_repository.dart';

class ListShiftCashMovements {
  ListShiftCashMovements(
    this._shifts,
    this._movements,
    this._sessions,
  );

  final ShiftRepository _shifts;
  final ShiftCashMovementRepository _movements;
  final SessionProvider _sessions;

  Future<List<ShiftCashMovement>> call(StoreId storeId, ShiftId shiftId) async {
    AuthPolicy.require(
      requireActiveSession(_sessions),
      Permission.cerrarCaja,
    );
    final shift = await _shifts.findById(storeId, shiftId);
    if (shift == null) {
      throw NotFoundFailure(
        'Turno no encontrado',
        details: {'shiftId': shiftId},
      );
    }
    return _movements.listByShift(storeId, shiftId);
  }
}