import 'failures.dart';
import 'shift_cash_movement_id.dart';
import 'shift_id.dart';
import 'user_id.dart';

enum ShiftCashMovementKind {
  retiro('RETIRO'),
  ingreso('INGRESO');

  const ShiftCashMovementKind(this.apiValue);
  final String apiValue;

  static ShiftCashMovementKind? fromApi(String raw) {
    final upper = raw.trim().toUpperCase();
    for (final k in ShiftCashMovementKind.values) {
      if (k.apiValue == upper) return k;
    }
    return null;
  }

  int signedAmountClp(int amountClp) => switch (this) {
        ShiftCashMovementKind.ingreso => amountClp,
        ShiftCashMovementKind.retiro => -amountClp,
      };
}

class ShiftCashMovement {
  const ShiftCashMovement({
    required this.id,
    required this.storeId,
    required this.shiftId,
    required this.kind,
    required this.amountClp,
    required this.createdAt,
    required this.actorUserId,
    this.note,
  });

  final ShiftCashMovementId id;
  final String storeId;
  final ShiftId shiftId;
  final ShiftCashMovementKind kind;
  final int amountClp;
  final String? note;
  final DateTime createdAt;
  final UserId actorUserId;

  static ShiftCashMovement create({
    required String storeId,
    required ShiftId shiftId,
    required ShiftCashMovementKind kind,
    required int amountClp,
    required DateTime createdAt,
    required UserId actorUserId,
    String? noteRaw,
  }) {
    if (amountClp <= 0) {
      throw const ValidationFailure('El monto debe ser mayor a cero');
    }
    final note = noteRaw?.trim();
    if (note != null && note.length > 200) {
      throw const ValidationFailure('La nota no puede superar 200 caracteres');
    }
    return ShiftCashMovement(
      id: newShiftCashMovementId(),
      storeId: storeId,
      shiftId: shiftId,
      kind: kind,
      amountClp: amountClp,
      note: note?.isEmpty == true ? null : note,
      createdAt: createdAt,
      actorUserId: actorUserId,
    );
  }
}

int shiftCashMovementNetClp(List<ShiftCashMovement> movements) {
  return movements.fold<int>(
    0,
    (sum, m) => sum + m.kind.signedAmountClp(m.amountClp),
  );
}