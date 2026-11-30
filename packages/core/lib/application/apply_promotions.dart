import '../domain/domain.dart';
import 'auth_helpers.dart';
import 'ports/cart_repository.dart';
import 'ports/session_provider.dart';

sealed class LinePromotionSpec {}

class LinePercentPromotionSpec extends LinePromotionSpec {
  LinePercentPromotionSpec({
    required this.promoId,
    required this.percent,
  });

  final String promoId;
  final int percent;
}

class PackNxMPromotionSpec extends LinePromotionSpec {
  PackNxMPromotionSpec({
    required this.promoId,
    required this.nPaid,
    required this.mFree,
  });

  final String promoId;
  final int nPaid;
  final int mFree;
}

class ApplyLinePromotionInput {
  const ApplyLinePromotionInput({
    required this.lineId,
    required this.spec,
  });

  final CartLineId lineId;
  final LinePromotionSpec spec;
}

class ApplyPromotionsInput {
  const ApplyPromotionsInput({
    required this.storeId,
    required this.cartId,
    required this.promotions,
  });

  final StoreId storeId;
  final CartId cartId;
  final List<ApplyLinePromotionInput> promotions;
}

class ApplyPromotions {
  ApplyPromotions(this._carts, this._sessions);

  final CartRepository _carts;
  final SessionProvider _sessions;

  Future<Cart> call(ApplyPromotionsInput input) async {
    final session = requireActiveSession(_sessions);
    _requirePromoApplicator(session);
    final cart = await _requireOpenCart(input.storeId, input.cartId);
    if (input.promotions.isEmpty) {
      throw const ValidationFailure('Indique al menos una promoción');
    }

    var working = cart;
    for (final promo in input.promotions) {
      final line = working.lines
          .where((l) => l.lineId == promo.lineId)
          .firstOrNull;
      if (line == null) {
        throw NotFoundFailure(
          'Línea no encontrada',
          details: {'lineId': promo.lineId},
        );
      }
      final updatedLine = _applySpec(line, promo.spec);
      working = working.replaceLine(updatedLine);
    }

    await _carts.save(working);
    return working;
  }

  CartLine _applySpec(CartLine line, LinePromotionSpec spec) {
    late final int discountClp;
    late final String promoId;
    switch (spec) {
      case LinePercentPromotionSpec(percent: final percent, promoId: final id):
        promoId = id;
        discountClp = PromotionPolicy.linePercentDiscountClp(
          line.lineSubtotalClp,
          percent,
        );
      case PackNxMPromotionSpec(
          nPaid: final nPaid,
          mFree: final mFree,
          promoId: final id,
        ):
        promoId = id;
        discountClp = PromotionPolicy.packNxMDiscountClp(
          quantity: line.quantity,
          unitPriceClp: line.unitPriceClp,
          nPaid: nPaid,
          mFree: mFree,
        );
    }
    if (discountClp > line.lineSubtotalClp) {
      throw const ValidationFailure('El descuento supera el subtotal de la línea');
    }
    return line.withPromotion(discountClp: discountClp, promoId: promoId);
  }

  void _requirePromoApplicator(AuthSession session) {
    AuthPolicy.require(session, Permission.vender);
    if (session.role == UserRole.cajero) {
      throw const ForbiddenFailure(
        'Solo supervisor o dueño puede aplicar promociones',
      );
    }
  }

  Future<Cart> _requireOpenCart(StoreId storeId, CartId cartId) async {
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
    return cart;
  }
}