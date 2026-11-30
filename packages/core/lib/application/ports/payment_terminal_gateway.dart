import '../../domain/domain.dart';

/// Solicitud de cargo a terminal (API-015 / DEC-072).
class PaymentTerminalChargeRequest {
  const PaymentTerminalChargeRequest({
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

enum PaymentTerminalChargeStatus {
  aprobado,
  rechazado,
  timeout,
}

class PaymentTerminalChargeResult {
  const PaymentTerminalChargeResult({
    required this.status,
    this.voucherRef,
    this.authorizedAmountClp,
    this.cardBrand,
    this.message,
  });

  final PaymentTerminalChargeStatus status;
  final String? voucherRef;
  final int? authorizedAmountClp;
  final String? cardBrand;
  final String? message;

  bool get isApproved => status == PaymentTerminalChargeStatus.aprobado;
}

abstract class PaymentTerminalGateway {
  Future<PaymentTerminalChargeResult> charge(
    PaymentTerminalChargeRequest request,
  );
}