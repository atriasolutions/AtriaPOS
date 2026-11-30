import 'package:core/atria_pos_core.dart';
import 'package:drift/drift.dart';

import 'src/database.dart';

class DriftShiftCashMovementRepository implements ShiftCashMovementRepository {
  DriftShiftCashMovementRepository(this._db);

  final AppDatabase _db;

  @override
  Future<void> save(ShiftCashMovement movement) async {
    await _db.into(_db.shiftCashMovements).insertOnConflictUpdate(
          ShiftCashMovementsCompanion(
            id: Value(movement.id),
            storeId: Value(movement.storeId),
            shiftId: Value(movement.shiftId),
            kind: Value(movement.kind.apiValue),
            amountClp: Value(movement.amountClp),
            note: Value(movement.note),
            createdAt: Value(movement.createdAt.toUtc().toIso8601String()),
            actorUserId: Value(movement.actorUserId),
          ),
        );
  }

  @override
  Future<List<ShiftCashMovement>> listByShift(
    StoreId storeId,
    ShiftId shiftId,
  ) async {
    final rows = await (_db.select(_db.shiftCashMovements)
          ..where(
            (t) => t.storeId.equals(storeId) & t.shiftId.equals(shiftId),
          )
          ..orderBy([(t) => OrderingTerm.asc(t.createdAt)]))
        .get();
    return rows.map(_map).toList();
  }

  ShiftCashMovement _map(ShiftCashMovementRow row) {
    final kind = ShiftCashMovementKind.fromApi(row.kind);
    if (kind == null) {
      throw StateError('Movimiento de caja con tipo inválido: ${row.kind}');
    }
    return ShiftCashMovement(
      id: row.id,
      storeId: row.storeId,
      shiftId: row.shiftId,
      kind: kind,
      amountClp: row.amountClp,
      note: row.note,
      createdAt: DateTime.parse(row.createdAt).toUtc(),
      actorUserId: row.actorUserId,
    );
  }
}