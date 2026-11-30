import 'package:core/api/api.dart';
import 'package:core/application/application.dart';
import 'package:core/domain/domain.dart';
import 'package:test/test.dart';

void main() {
  test('SC-187-API-01 lista presets', () async {
    final service = StoreService();
    final result = await service.listStoreOperationalPresets();
    expect(result, isA<ApiSuccess<ListStoreOperationalPresetsResponse>>());
    final items =
        (result as ApiSuccess<ListStoreOperationalPresetsResponse>).data.items;
    expect(items.map((i) => i.presetId), contains('retail_alimentos'));
    expect(items.map((i) => i.presetId), contains('negocio_barrio'));
    expect(items.length, 5);
  });

  test('SC-187-API-02 apply retail_alimentos', () async {
    final stores = InMemoryStoreRepository();
    await stores.save(
      Store.create(
        id: 't1',
        rutRaw: '12.345.678-5',
        legalName: 'Demo',
        businessLine: 'Retail',
      ),
    );
    final service = StoreService(
      storeRepository: stores,
      sessionProvider: InMemorySessionProvider.dueno(),
    );
    final result = await service.applyStoreOperationalPreset(
      't1',
      const ApplyStoreOperationalPresetRequest(presetId: 'retail_alimentos'),
    );
    expect(result, isA<ApiSuccess<StoreOperationalConfigResponse>>());
    final data = (result as ApiSuccess<StoreOperationalConfigResponse>).data;
    expect(data.templateId, 'ATRIA_POS');
    expect(data.effectiveFeatures, contains('trackExpiryOnReceipt'));
  });

  test('SC-192-API-01 apply negocio_barrio', () async {
    final stores = InMemoryStoreRepository();
    await stores.save(
      Store.create(
        id: 't1',
        rutRaw: '12.345.678-5',
        legalName: 'Demo',
        businessLine: 'Retail',
      ),
    );
    final service = StoreService(
      storeRepository: stores,
      sessionProvider: InMemorySessionProvider.dueno(),
    );
    final result = await service.applyStoreOperationalPreset(
      't1',
      const ApplyStoreOperationalPresetRequest(presetId: 'negocio_barrio'),
    );
    expect(result, isA<ApiSuccess<StoreOperationalConfigResponse>>());
    final data = (result as ApiSuccess<StoreOperationalConfigResponse>).data;
    expect(data.overrides.barcodeRequired, isTrue);
    expect(data.effectiveFeatures, contains('barcodeRequiredCatalog'));
    expect(data.effectiveFeatures, isNot(contains('inventoryClose')));
  });

  test('SC-187-API-03 preset inválido 400', () async {
    final stores = InMemoryStoreRepository();
    await stores.save(
      Store.create(
        id: 't1',
        rutRaw: '12.345.678-5',
        legalName: 'Demo',
        businessLine: 'Retail',
      ),
    );
    final service = StoreService(
      storeRepository: stores,
      sessionProvider: InMemorySessionProvider.dueno(),
    );
    final result = await service.applyStoreOperationalPreset(
      't1',
      const ApplyStoreOperationalPresetRequest(presetId: 'desconocido'),
    );
    expect(result, isA<ApiFailure<StoreOperationalConfigResponse>>());
    expect((result as ApiFailure).statusCode, 400);
  });
}