import '../domain/domain.dart';
import 'ports/shift_cash_movement_repository.dart';

class InMemoryShiftCashMovementRepository implements ShiftCashMovementRepository {
  final _items = <ShiftCashMovement>[];

  @override
  Future<void> save(ShiftCashMovement movement) async {
    _items.removeWhere((m) => m.id == movement.id);
    _items.add(movement);
  }

  @override
  Future<List<ShiftCashMovement>> listByShift(
    StoreId storeId,
    ShiftId shiftId,
  ) async {
    final list = _items
        .where((m) => m.storeId == storeId && m.shiftId == shiftId)
        .toList()
      ..sort((a, b) => a.createdAt.compareTo(b.createdAt));
    return list;
  }
}