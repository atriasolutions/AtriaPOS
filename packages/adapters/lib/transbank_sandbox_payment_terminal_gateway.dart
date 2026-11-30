import 'package:core/atria_pos_core.dart';

import 'transbank_terminal_transport.dart';

/// `PaymentTerminalGateway` vía agente Transbank sandbox (SLICE-185).
class TransbankSandboxPaymentTerminalGateway implements PaymentTerminalGateway {
  TransbankSandboxPaymentTerminalGateway(this._transport);

  final TransbankTerminalTransport _transport;
  final _resultsByKey = <String, PaymentTerminalChargeResult>{};

  static String _key(StoreId storeId, String saleDraftId) =>
      '$storeId::$saleDraftId';

  @override
  Future<PaymentTerminalChargeResult> charge(
    PaymentTerminalChargeRequest request,
  ) async {
    final key = _key(request.storeId, request.saleDraftId);
    final cached = _resultsByKey[key];
    if (cached != null) {
      return cached;
    }

    final response = await _transport.charge(
      TransbankChargeTransportRequest(
        storeId: request.storeId,
        saleDraftId: request.saleDraftId,
        amountClp: request.amountClp,
        paymentMethodHint: request.paymentMethodHint?.apiValue,
      ),
    );

    final result = _mapResponse(response, request.amountClp);
    _resultsByKey[key] = result;
    return result;
  }

  PaymentTerminalChargeResult _mapResponse(
    TransbankChargeTransportResponse response,
    int requestedAmountClp,
  ) {
    return switch (response.outcome) {
      TransbankTransportOutcome.aprobado => PaymentTerminalChargeResult(
          status: PaymentTerminalChargeStatus.aprobado,
          voucherRef: response.voucherRef,
          authorizedAmountClp:
              response.authorizedAmountClp ?? requestedAmountClp,
          cardBrand: response.cardBrand,
        ),
      TransbankTransportOutcome.rechazado => PaymentTerminalChargeResult(
          status: PaymentTerminalChargeStatus.rechazado,
          message: response.message ?? 'Pago rechazado en terminal',
        ),
      TransbankTransportOutcome.timeout => PaymentTerminalChargeResult(
          status: PaymentTerminalChargeStatus.timeout,
          message: response.message ?? 'Timeout al comunicar con la terminal',
        ),
    };
  }
}