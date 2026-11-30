import '../../domain/domain.dart';
import '../ports/payment_terminal_gateway.dart';

enum FakePaymentTerminalMode {
  approve,
  reject,
  timeout,
}

/// Gateway simulado con idempotencia por `storeId` + `saleDraftId`.
class FakePaymentTerminalGateway implements PaymentTerminalGateway {
  FakePaymentTerminalGateway({
    this.mode = FakePaymentTerminalMode.approve,
    this.voucherPrefix = 'VCH-FAKE',
  });

  final FakePaymentTerminalMode mode;
  final String voucherPrefix;

  final _resultsByKey = <String, PaymentTerminalChargeResult>{};
  var _seq = 0;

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

    final PaymentTerminalChargeResult result;
    switch (mode) {
      case FakePaymentTerminalMode.approve:
        _seq++;
        result = PaymentTerminalChargeResult(
          status: PaymentTerminalChargeStatus.aprobado,
          voucherRef: '$voucherPrefix-$_seq',
          authorizedAmountClp: request.amountClp,
          cardBrand: request.paymentMethodHint == PaymentMethod.credito
              ? 'MASTERCARD'
              : 'VISA',
        );
      case FakePaymentTerminalMode.reject:
        result = const PaymentTerminalChargeResult(
          status: PaymentTerminalChargeStatus.rechazado,
          message: 'Rechazado por emisor (simulado)',
        );
      case FakePaymentTerminalMode.timeout:
        result = const PaymentTerminalChargeResult(
          status: PaymentTerminalChargeStatus.timeout,
          message: 'Timeout terminal (simulado)',
        );
    }

    _resultsByKey[key] = result;
    return result;
  }
}