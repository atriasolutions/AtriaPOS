import 'package:core/application/application.dart';
import 'package:core/domain/domain.dart';
import 'package:test/test.dart';

void main() {
  const storeId = 't1';
  late InMemorySaleRepository sales;
  late RecordingBoletaDeliveryPort delivery;
  late SendSaleBoleta send;

  setUp(() async {
    sales = InMemorySaleRepository();
    delivery = RecordingBoletaDeliveryPort();
    send = SendSaleBoleta(
      sales,
      delivery,
      InMemorySessionProvider.supervisor(),
    );
    await sales.save(
      Sale(
        id: 'sale_01',
        storeId: storeId,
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
        createdAt: DateTime.utc(2026, 1, 2),
        dteStatus: DteStatus.emitida,
        folio: 100,
        pdfUrl: 'https://example.test/boleta.pdf',
      ),
    );
  });

  test('SC-247-01 correo con DTE emitida registra envío', () async {
    final result = await send(
      const SendSaleBoletaInput(
        storeId: storeId,
        saleId: 'sale_01',
        channel: BoletaDeliveryChannel.correo,
        destination: 'cliente@ejemplo.cl',
      ),
    );
    expect(result.channel, BoletaDeliveryChannel.correo);
    expect(delivery.deliveries, hasLength(1));
    expect(delivery.deliveries.first.folio, 100);
    expect(delivery.deliveries.first.destination, 'cliente@ejemplo.cl');
  });

  test('SC-247-02 pendiente DTE rechaza envío', () async {
    await sales.save(
      Sale(
        id: 'sale_pend',
        storeId: storeId,
        shiftId: 'sh1',
        cartId: 'c2',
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
        createdAt: DateTime.utc(2026, 1, 2),
        dteStatus: DteStatus.pendienteDte,
      ),
    );
    await expectLater(
      send(
        const SendSaleBoletaInput(
          storeId: storeId,
          saleId: 'sale_pend',
          channel: BoletaDeliveryChannel.correo,
          destination: 'cliente@ejemplo.cl',
        ),
      ),
      throwsA(isA<ValidationFailure>()),
    );
  });

  test('SC-247-03 correo inválido', () async {
    await expectLater(
      send(
        const SendSaleBoletaInput(
          storeId: storeId,
          saleId: 'sale_01',
          channel: BoletaDeliveryChannel.correo,
          destination: 'sin-arroba',
        ),
      ),
      throwsA(isA<ValidationFailure>()),
    );
  });
}