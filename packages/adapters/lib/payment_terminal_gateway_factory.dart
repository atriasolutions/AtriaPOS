import 'package:core/atria_pos_core.dart';

import 'fake_transbank_terminal_transport.dart';
import 'http_transbank_terminal_transport.dart';
import 'transbank_sandbox_payment_terminal_gateway.dart';
import 'transbank_terminal_transport.dart';

enum PaymentTerminalGatewayMode { fake, sandbox }

PaymentTerminalGatewayMode paymentTerminalGatewayModeFromEnvironment() {
  const raw = String.fromEnvironment('TRANSBANK_GATEWAY', defaultValue: 'fake');
  return raw == 'sandbox' ? PaymentTerminalGatewayMode.sandbox : PaymentTerminalGatewayMode.fake;
}

/// CI y dev: `fake`; piloto con agente local: `sandbox` + `TRANSBANK_SANDBOX_URL`.
PaymentTerminalGateway createPaymentTerminalGateway({
  PaymentTerminalGatewayMode? mode,
  TransbankTerminalTransport? transportOverride,
  FakePaymentTerminalGateway? fakeOverride,
}) {
  final resolved = mode ?? paymentTerminalGatewayModeFromEnvironment();
  return switch (resolved) {
    PaymentTerminalGatewayMode.fake =>
      fakeOverride ?? FakePaymentTerminalGateway(),
    PaymentTerminalGatewayMode.sandbox => TransbankSandboxPaymentTerminalGateway(
        transportOverride ?? HttpTransbankTerminalTransport(),
      ),
  };
}