import '../domain/domain.dart';
import 'auth_helpers.dart';
import 'ports/payment_terminal_gateway.dart';
import 'ports/session_provider.dart';
import 'ports/store_repository.dart';

class ChargePaymentTerminalInput {
  const ChargePaymentTerminalInput({
    required this.storeId,
    required this.saleDraftId,
    required this.amountClp,
    this.paymentMethodHint,
  });

  final StoreId storeId;
  final String saleDraftId;
  final int amountClp;
  final PaymentMethod? paymentMethodHint;
}

class ChargePaymentTerminal {
  ChargePaymentTerminal(
    this._gateway,
    this._stores,
    this._sessions,
  );

  final PaymentTerminalGateway _gateway;
  final StoreRepository _stores;
  final SessionProvider _sessions;

  Future<PaymentTerminalChargeResult> call(
    ChargePaymentTerminalInput input,
  ) async {
    AuthPolicy.require(
      requireActiveSession(_sessions),
      Permission.vender,
    );

    final store = await _stores.findById(input.storeId);
    if (store == null) {
      throw NotFoundFailure(
        'Tienda no encontrada',
        details: {'storeId': input.storeId},
      );
    }
    final template = StoreOperationalConfigResolver.effectiveTemplate(store);
    if (!template.hasFeature(PosFeature.transbankIntegration)) {
      throw ForbiddenFailure(
        'Integración Transbank no está habilitada en esta tienda',
      );
    }

    if (input.amountClp <= 0) {
      throw const ValidationFailure('El monto debe ser mayor que cero');
    }
    if (input.saleDraftId.trim().isEmpty) {
      throw const ValidationFailure('saleDraftId es obligatorio');
    }

    final result = await _gateway.charge(
      PaymentTerminalChargeRequest(
        storeId: input.storeId,
        saleDraftId: input.saleDraftId.trim(),
        amountClp: input.amountClp,
        paymentMethodHint: input.paymentMethodHint,
      ),
    );

    return switch (result.status) {
      PaymentTerminalChargeStatus.aprobado => result,
      PaymentTerminalChargeStatus.rechazado => throw PaymentTerminalRejectedFailure(
          result.message ?? 'Pago rechazado en terminal',
        ),
      PaymentTerminalChargeStatus.timeout => throw PaymentTerminalTimeoutFailure(
          result.message ?? 'Timeout al comunicar con la terminal',
        ),
    };
  }
}