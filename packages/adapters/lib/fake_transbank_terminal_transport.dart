import 'transbank_terminal_transport.dart';

enum FakeTransbankTerminalTransportMode { approve, reject, timeout }

/// Transporte sin red para TDD del adapter sandbox.
class FakeTransbankTerminalTransport implements TransbankTerminalTransport {
  FakeTransbankTerminalTransport({
    this.mode = FakeTransbankTerminalTransportMode.approve,
    this.voucherPrefix = 'VCH-TBK',
  });

  FakeTransbankTerminalTransportMode mode;
  final String voucherPrefix;
  int callCount = 0;
  var _seq = 0;

  @override
  Future<TransbankChargeTransportResponse> charge(
    TransbankChargeTransportRequest request,
  ) async {
    callCount++;
    return switch (mode) {
      FakeTransbankTerminalTransportMode.approve => () {
          _seq++;
          return TransbankChargeTransportResponse(
            outcome: TransbankTransportOutcome.aprobado,
            voucherRef: '$voucherPrefix-$_seq',
            authorizedAmountClp: request.amountClp,
            cardBrand: request.paymentMethodHint == 'CREDITO'
                ? 'MASTERCARD'
                : 'VISA',
          );
        }(),
      FakeTransbankTerminalTransportMode.reject =>
        const TransbankChargeTransportResponse(
          outcome: TransbankTransportOutcome.rechazado,
          message: 'Rechazado por emisor (transporte fake)',
        ),
      FakeTransbankTerminalTransportMode.timeout =>
        const TransbankChargeTransportResponse(
          outcome: TransbankTransportOutcome.timeout,
          message: 'Timeout agente sandbox (fake)',
        ),
    };
  }
}