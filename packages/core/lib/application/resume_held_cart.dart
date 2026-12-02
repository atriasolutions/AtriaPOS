import '../domain/domain.dart';
import 'auth_helpers.dart';
import 'ports/cart_repository.dart';
import 'ports/session_provider.dart';
import 'ports/shift_repository.dart';

class ResumeHeldCart {
  ResumeHeldCart(this._carts, this._shifts, this._sessions);

  final CartRepository _carts;
  final ShiftRepository _shifts;
  final SessionProvider _sessions;

  Future<Cart> call(StoreId storeId, CartId cartId) async {
    final session = requireActiveSession(_sessions);
    AuthPolicy.require(session, Permission.vender);
    final openShift = await _shifts.findOpenByStore(storeId);
    if (openShift == null) {
      throw const TurnClosedFailure(
        'No hay turno abierto. No se puede retomar un carro en espera.',
      );
    }
    final cart = await _carts.findById(storeId, cartId);
    if (cart == null) {
      throw NotFoundFailure(
        'Carro no encontrado',
        details: {'cartId': cartId},
      );
    }
    if (cart.status == CartStatus.discarded) {
      throw const ValidationFailure(
        'El carro en espera se descartó al cerrar el turno',
      );
    }
    if (cart.status != CartStatus.held) {
      throw const ValidationFailure('El carro no está en espera');
    }
    if (cart.shiftId != openShift.id) {
      throw const ValidationFailure(
        'El carro no pertenece al turno abierto',
      );
    }
    final opened = cart.markOpenFromHold();
    await _carts.save(opened);
    return opened;
  }
}
