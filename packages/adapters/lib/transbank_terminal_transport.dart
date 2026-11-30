import 'package:core/atria_pos_core.dart';

enum TransbankTransportOutcome {
  aprobado,
  rechazado,
  timeout,
}

class TransbankChargeTransportRequest {
  const TransbankChargeTransportRequest({
    required this.storeId,
    required this.saleDraftId,
    required this.amountClp,
    this.paymentMethodHint,
  });

  final StoreId storeId;
  final String saleDraftId;
  final int amountClp;
  final String? paymentMethodHint;
}

class TransbankChargeTransportResponse {
  const TransbankChargeTransportResponse({
    required this.outcome,
    this.voucherRef,
    this.authorizedAmountClp,
    this.cardBrand,
    this.message,
  });

  final TransbankTransportOutcome outcome;
  final String? voucherRef;
  final int? authorizedAmountClp;
  final String? cardBrand;
  final String? message;
}

/// Llamada HTTP al agente sandbox local (DEC-072, runbook Transbank).
abstract class TransbankTerminalTransport {
  Future<TransbankChargeTransportResponse> charge(
    TransbankChargeTransportRequest request,
  );
}