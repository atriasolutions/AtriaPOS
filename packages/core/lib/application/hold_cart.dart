import '../domain/domain.dart';
import 'auth_helpers.dart';
import 'ports/cart_repository.dart';
import 'ports/session_provider.dart';
import 'ports/shift_repository.dart';

class HoldCart {
  HoldCart(this._carts, this._shifts, this._sessions);

  final CartRepository _carts;
  final ShiftRepository _shifts;
  final SessionProvider _sessions;

  Future<Cart> call(
    StoreId storeId,
    CartId cartId, {
    String? label,
  }) async {
    final session = requireActiveSession(_sessions);
    AuthPolicy.require(session, Permission.vender);
    final openShift = await _shifts.findOpenByStore(storeId);
    if (openShift == null) {
      throw const TurnClosedFailure(
        'No hay turno abierto. No se puede dejar un carro en espera.',
      );
    }
    final cart = await _carts.findById(storeId, cartId);
    if (cart == null) {
      throw NotFoundFailure(
        'Carro no encontrado',
        details: {'cartId': cartId},
      );
    }
    if (cart.status != CartStatus.open) {
      throw const ValidationFailure('El carro ya no está abierto');
    }
    if (cart.isEmpty) {
      throw const ValidationFailure(
        'No se puede dejar en espera un carro vacío',
      );
    }
    if (cart.shiftId != openShift.id) {
      throw const ValidationFailure(
        'El carro no pertenece al turno abierto',
      );
    }
    final held = await _carts.listHeldByShift(storeId, openShift.id);
    if (held.length >= HoldCartPolicy.maxHeldPerShift) {
      throw ConflictFailure(
        'Hay ${HoldCartPolicy.maxHeldPerShift} carros en espera en este turno',
        details: {'maxHeldPerShift': HoldCartPolicy.maxHeldPerShift},
      );
    }
    final updated = cart.markHeld(HoldCartPolicy.normalizeLabel(label));
    await _carts.save(updated);
    return updated;
  }
}
