import 'package:core/api/api.dart';
import 'package:core/application/application.dart';
import 'package:core/domain/domain.dart';
import 'package:test/test.dart';

void main() {
  const storeId = 't1';

  test('SC-184-API-01 PaymentTerminalService aprueba', () async {
    final stores = InMemoryStoreRepository();
    await stores.save(
      Store.create(
        id: storeId,
        rutRaw: '12.345.678-5',
        legalName: 'Demo',
        businessLine: 'Retail',
        posTemplateId: PosTemplateId.atriaPos,
      ).withOperationalOverrides(
        const StoreOperationalOverrides(transbankEnabled: true),
      ),
    );
    final service = PaymentTerminalService(
      storeRepository: stores,
      sessionProvider: InMemorySessionProvider.cajero(),
      gateway: FakePaymentTerminalGateway(),
    );
    final result = await service.chargeTerminal(
      storeId,
      const ChargeTerminalRequest(
        saleDraftId: 'cart_api',
        amountClp: 1200,
      ),
    );
    expect(result, isA<ApiSuccess<PaymentTerminalChargeResponse>>());
    final data = (result as ApiSuccess<PaymentTerminalChargeResponse>).data;
    expect(data.status, 'APROBADO');
    expect(data.voucherRef, isNotEmpty);
  });

  test('SC-184-API-02 rechazo 402', () async {
    final stores = InMemoryStoreRepository();
    await stores.save(
      Store.create(
        id: storeId,
        rutRaw: '12.345.678-5',
        legalName: 'Demo',
        businessLine: 'Retail',
        posTemplateId: PosTemplateId.atriaPos,
      ).withOperationalOverrides(
        const StoreOperationalOverrides(transbankEnabled: true),
      ),
    );
    final service = PaymentTerminalService(
      storeRepository: stores,
      sessionProvider: InMemorySessionProvider.cajero(),
      gateway: FakePaymentTerminalGateway(
        mode: FakePaymentTerminalMode.reject,
      ),
    );
    final result = await service.chargeTerminal(
      storeId,
      const ChargeTerminalRequest(
        saleDraftId: 'cart_rej',
        amountClp: 1200,
      ),
    );
    expect(result, isA<ApiFailure<PaymentTerminalChargeResponse>>());
    expect((result as ApiFailure).statusCode, 402);
  });
}