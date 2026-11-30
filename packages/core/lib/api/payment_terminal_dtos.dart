/// Cuerpo de `PaymentTerminalService.chargeTerminal` (sin `storeId`; va en parámetro).
class ChargeTerminalRequest {
  const ChargeTerminalRequest({
    required this.saleDraftId,
    required this.amountClp,
    this.paymentMethodHint,
  });

  final String saleDraftId;
  final int amountClp;
  final String? paymentMethodHint;
}

class PaymentTerminalChargeResponse {
  const PaymentTerminalChargeResponse({
    required this.status,
    this.voucherRef,
    this.authorizedAmountClp,
    this.cardBrand,
  });

  final String status;
  final String? voucherRef;
  final int? authorizedAmountClp;
  final String? cardBrand;
}