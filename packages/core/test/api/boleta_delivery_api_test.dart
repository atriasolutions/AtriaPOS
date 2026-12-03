import 'package:core/api/api.dart';
import 'package:core/application/application.dart';
import 'package:core/domain/domain.dart';
import 'package:test/test.dart';

void main() {
  const storeId = 't1';
  late SaleService saleService;
  late RecordingBoletaDeliveryPort delivery;

  setUp(() async {
    delivery = RecordingBoletaDeliveryPort();
    final sales = InMemorySaleRepository();
    await sales.save(
      Sale(
        id: 'sale_api',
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
        folio: 42,
      ),
    );
    saleService = SaleService(
      saleRepository: sales,
      sessionProvider: InMemorySessionProvider.supervisor(),
      boletaDeliveryPort: delivery,
    );
  });

  test('SC-247-API-01 200 envío correo', () async {
    final result = await saleService.sendBoletaDelivery(
      storeId,
      'sale_api',
      const SendBoletaDeliveryRequest(
        channel: 'CORREO',
        destination: 'cliente@ejemplo.cl',
      ),
    );
    expect(result, isA<ApiSuccess<SendBoletaDeliveryResponse>>());
    expect(delivery.deliveries, hasLength(1));
  });

  test('SC-247-API-02 canal inválido 400', () async {
    final result = await saleService.sendBoletaDelivery(
      storeId,
      'sale_api',
      const SendBoletaDeliveryRequest(
        channel: 'SMS',
        destination: '+56912345678',
      ),
    );
    expect(result, isA<ApiFailure<SendBoletaDeliveryResponse>>());
    expect((result as ApiFailure).statusCode, 400);
  });
}