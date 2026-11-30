import 'package:core/application/application.dart';
import 'package:core/domain/domain.dart';
import 'package:test/test.dart';

Future<Store> _storeWithTransbank(InMemoryStoreRepository stores) async {
  final store = Store.create(
    id: 't1',
    rutRaw: '12.345.678-5',
    legalName: 'Demo',
    businessLine: 'Retail',
    posTemplateId: PosTemplateId.atriaPos,
  ).withOperationalOverrides(
    const StoreOperationalOverrides(transbankEnabled: true),
  );
  await stores.save(store);
  return store;
}

void main() {
  test('SC-184-01 ChargePaymentTerminal con feature ON', () async {
    final stores = InMemoryStoreRepository();
    await _storeWithTransbank(stores);
    final gateway = FakePaymentTerminalGateway();
    final sessions = InMemorySessionProvider.cajero();
    final charge = ChargePaymentTerminal(gateway, stores, sessions);

    final result = await charge(
      const ChargePaymentTerminalInput(
        storeId: 't1',
        saleDraftId: 'cart_99',
        amountClp: 2500,
      ),
    );
    expect(result.voucherRef, isNotEmpty);
  });

  test('SC-184-02 rechazo no devuelve éxito', () async {
    final stores = InMemoryStoreRepository();
    await _storeWithTransbank(stores);
    final gateway = FakePaymentTerminalGateway(
      mode: FakePaymentTerminalMode.reject,
    );
    final sessions = InMemorySessionProvider.cajero();
    final charge = ChargePaymentTerminal(gateway, stores, sessions);

    expect(
      () => charge(
        const ChargePaymentTerminalInput(
          storeId: 't1',
          saleDraftId: 'cart_fail',
          amountClp: 2500,
        ),
      ),
      throwsA(isA<PaymentTerminalRejectedFailure>()),
    );
  });

  test('SC-184-03 feature OFF prohibido', () async {
    final stores = InMemoryStoreRepository();
    final store = Store.create(
      id: 't1',
      rutRaw: '12.345.678-5',
      legalName: 'Demo',
      businessLine: 'Retail',
      posTemplateId: PosTemplateId.atriaPos,
    );
    await stores.save(store);
    final gateway = FakePaymentTerminalGateway();
    final charge = ChargePaymentTerminal(
      gateway,
      stores,
      InMemorySessionProvider.cajero(),
    );

    expect(
      () => charge(
        const ChargePaymentTerminalInput(
          storeId: 't1',
          saleDraftId: 'cart_1',
          amountClp: 100,
        ),
      ),
      throwsA(isA<ForbiddenFailure>()),
    );
  });
}