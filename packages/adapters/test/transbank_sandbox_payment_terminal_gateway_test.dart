import 'dart:convert';

import 'package:adapters/adapters.dart';
import 'package:core/atria_pos_core.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:test/test.dart';

void main() {
  const storeId = 't1';

  test('SC-185-01 adapter sandbox aprueba con transporte mockeado', () async {
    final transport = FakeTransbankTerminalTransport();
    final gateway = TransbankSandboxPaymentTerminalGateway(transport);
    final result = await gateway.charge(
      const PaymentTerminalChargeRequest(
        storeId: storeId,
        saleDraftId: 'cart_185_01',
        amountClp: 4200,
        paymentMethodHint: PaymentMethod.debito,
      ),
    );
    expect(result.isApproved, isTrue);
    expect(result.voucherRef, startsWith('VCH-TBK-'));
    expect(result.authorizedAmountClp, 4200);
    expect(transport.callCount, 1);
  });

  test('SC-185-02 idempotencia no repite llamada HTTP', () async {
    final transport = FakeTransbankTerminalTransport();
    final gateway = TransbankSandboxPaymentTerminalGateway(transport);
    const req = PaymentTerminalChargeRequest(
      storeId: storeId,
      saleDraftId: 'cart_dup_185',
      amountClp: 1000,
    );
    final first = await gateway.charge(req);
    final second = await gateway.charge(req);
    expect(second.voucherRef, first.voucherRef);
    expect(transport.callCount, 1);
  });

  test('SC-185-03 transport rechazado', () async {
    final transport = FakeTransbankTerminalTransport(
      mode: FakeTransbankTerminalTransportMode.reject,
    );
    final gateway = TransbankSandboxPaymentTerminalGateway(transport);
    final result = await gateway.charge(
      const PaymentTerminalChargeRequest(
        storeId: storeId,
        saleDraftId: 'cart_rej',
        amountClp: 500,
      ),
    );
    expect(result.status, PaymentTerminalChargeStatus.rechazado);
  });

  test('SC-185-04 HttpTransbankTerminalTransport parsea aprobación', () async {
    final client = MockClient((request) async {
      expect(request.method, 'POST');
      expect(request.url.path, '/v1/charges');
      final body = jsonDecode(request.body) as Map<String, dynamic>;
      expect(body['saleDraftId'], 'cart_http');
      expect(body['amountClp'], 9900);
      return http.Response(
        jsonEncode({
          'status': 'APROBADO',
          'voucherRef': 'VCH-HTTP-9',
          'authorizedAmountClp': 9900,
          'cardBrand': 'VISA',
        }),
        200,
        headers: {'content-type': 'application/json'},
      );
    });
    final transport = HttpTransbankTerminalTransport(
      client: client,
      baseUrl: 'http://127.0.0.1:8091',
    );
    final gateway = TransbankSandboxPaymentTerminalGateway(transport);
    final result = await gateway.charge(
      const PaymentTerminalChargeRequest(
        storeId: storeId,
        saleDraftId: 'cart_http',
        amountClp: 9900,
      ),
    );
    expect(result.voucherRef, 'VCH-HTTP-9');
    expect(result.isApproved, isTrue);
  });
}