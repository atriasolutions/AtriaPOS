import '../domain/domain.dart';
import 'auth_helpers.dart';
import 'ports/cart_repository.dart';
import 'ports/session_provider.dart';
import 'ports/shift_repository.dart';

class ListHeldCarts {
  ListHeldCarts(this._carts, this._shifts, this._sessions);

  final CartRepository _carts;
  final ShiftRepository _shifts;
  final SessionProvider _sessions;

  Future<List<Cart>> call(StoreId storeId) async {
    final session = requireActiveSession(_sessions);
    AuthPolicy.require(session, Permission.vender);
    final openShift = await _shifts.findOpenByStore(storeId);
    if (openShift == null) {
      throw const TurnClosedFailure(
        'No hay turno abierto. No hay carros en espera.',
      );
    }
    return _carts.listHeldByShift(storeId, openShift.id);
  }
}
