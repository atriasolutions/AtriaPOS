import '../../domain/domain.dart';

abstract class ShiftCashMovementRepository {
  Future<void> save(ShiftCashMovement movement);

  Future<List<ShiftCashMovement>> listByShift(
    StoreId storeId,
    ShiftId shiftId,
  );
}