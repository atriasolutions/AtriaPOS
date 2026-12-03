import 'dart:convert';

import 'package:adapters/adapters.dart';
import 'package:core/application/application.dart';
import 'package:core/application/fakes/noop_sale_emitted_complement.dart';
import 'package:core/application/ports/sale_emitted_complement_port.dart';
import 'package:core/domain/domain.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:test/test.dart';

void main() {
  test('SC-258-01 factory noop por defecto', () {
    final port = createSaleEmittedComplementPort(
      mode: SaleEmittedComplementMode.noop,
    );
    expect(port, isA<NoOpSaleEmittedComplementPort>());
  });

  test('SC-258-02 http webhook envía payload', () async {
    Map<String, dynamic>? captured;
    final client = MockClient((request) async {
      captured = jsonDecode(request.body) as Map<String, dynamic>;
      return http.Response('ok', 200);
    });
    final port = HttpSaleEmittedComplementPort(
      url: 'https://hook.example/sale-emitted',
      client: client,
    );
    await port.onSaleEmitted(
      const SaleEmittedComplementEvent(
        storeId: 't1',
        saleId: 'sale_01',
        totalClp: 1500,
        dteDocumentType: 39,
        folio: 100,
      ),
    );
    expect(captured?['saleId'], 'sale_01');
    expect(captured?['folio'], 100);
  });

  test('SC-258-03 emitSaleDte con webhook fallido sigue EMITIDA', () async {
    final client = MockClient((_) async => http.Response('fail', 503));
    final complement = HttpSaleEmittedComplementPort(
      url: 'https://hook.example/sale-emitted',
      client: client,
    );
    final queue = InMemoryDteQueueRepository();
    final sale = Sale(
      id: 'sale_emit',
      storeId: 't1',
      shiftId: 'sh1',
      cartId: 'c1',
      lines: [
        SaleLine(
          productId: 'p1',
          productName: 'Pan',
          quantity: 1,
          unitPriceClp: 500,
        ),
      ],
      payments: [
        Payment.create(method: PaymentMethod.efectivo, amountClp: 500),
      ],
      totalClp: 500,
      changeClp: 0,
      createdAt: DateTime.utc(2026, 1, 1),
      dteStatus: DteStatus.pendienteDte,
    );
    final updated = await emitSaleDte(
      sale,
      FakeDteGateway(),
      queue,
      null,
      complement,
    );
    expect(updated.dteStatus, DteStatus.emitida);
    expect(updated.folio, isNotNull);
  });
}