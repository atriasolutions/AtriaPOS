import 'package:core/application/application.dart';
import 'package:core/domain/domain.dart';
import 'package:test/test.dart';

void main() {
  test('SC-187-01 retail_alimentos activa overrides del bundle', () async {
    final stores = InMemoryStoreRepository();
    await stores.save(
      Store.create(
        id: 't1',
        rutRaw: '12.345.678-5',
        legalName: 'Demo',
        businessLine: 'Retail',
      ),
    );
    final apply = ApplyStoreOperationalPreset(
      UpdateStoreOperationalConfig(
        stores,
        InMemorySessionProvider.dueno(userId: 'u1'),
        InMemoryDteQueueRepository(),
        InMemoryStoreConfigEventRepository(),
      ),
    );
    final result = await apply(
      const ApplyStoreOperationalPresetInput(
        storeId: 't1',
        presetId: StoreOperationalPresetId.retailAlimentos,
      ),
    );
    expect(
      result.effectiveTemplate.hasFeature(PosFeature.stockReceiptGuiaLote),
      isTrue,
    );
    expect(
      result.effectiveTemplate.hasFeature(PosFeature.trackExpiryOnReceipt),
      isTrue,
    );
    expect(
      result.effectiveTemplate.hasFeature(PosFeature.inventoryClose),
      isTrue,
    );
    expect(result.effectiveTemplate.hasFeature(PosFeature.dteQueue), isTrue);
    expect(result.templateId, PosTemplateId.atriaPos);
  });

  test('SC-187-02 preset desconocido → VALIDACION', () {
    expect(
      () => StoreOperationalPresetId.parse('botilleria'),
      throwsA(isA<ValidationFailure>()),
    );
  });

  test('SC-192-02 apply negocio_barrio', () async {
    final stores = InMemoryStoreRepository();
    await stores.save(
      Store.create(
        id: 't1',
        rutRaw: '12.345.678-5',
        legalName: 'Demo',
        businessLine: 'Retail',
      ),
    );
    final apply = ApplyStoreOperationalPreset(
      UpdateStoreOperationalConfig(
        stores,
        InMemorySessionProvider.dueno(userId: 'u1'),
        InMemoryDteQueueRepository(),
        InMemoryStoreConfigEventRepository(),
      ),
    );
    final result = await apply(
      const ApplyStoreOperationalPresetInput(
        storeId: 't1',
        presetId: StoreOperationalPresetId.negocioBarrio,
      ),
    );
    expect(
      result.effectiveTemplate.hasFeature(PosFeature.barcodeRequiredCatalog),
      isTrue,
    );
    expect(
      result.effectiveTemplate.hasFeature(PosFeature.stockReceiptGuiaLote),
      isTrue,
    );
    expect(
      result.effectiveTemplate.hasFeature(PosFeature.trackExpiryOnReceipt),
      isTrue,
    );
    expect(result.effectiveTemplate.hasFeature(PosFeature.dteQueue), isTrue);
    expect(
      result.effectiveTemplate.hasFeature(PosFeature.inventoryClose),
      isFalse,
    );
  });

  test('SC-187-03 cajero no aplica preset', () async {
    final stores = InMemoryStoreRepository();
    await stores.save(
      Store.create(
        id: 't1',
        rutRaw: '12.345.678-5',
        legalName: 'Demo',
        businessLine: 'Retail',
      ),
    );
    final apply = ApplyStoreOperationalPreset(
      UpdateStoreOperationalConfig(
        stores,
        InMemorySessionProvider.cajero(),
        InMemoryDteQueueRepository(),
        InMemoryStoreConfigEventRepository(),
      ),
    );
    expect(
      () => apply(
        const ApplyStoreOperationalPresetInput(
          storeId: 't1',
          presetId: StoreOperationalPresetId.servicios,
        ),
      ),
      throwsA(isA<ForbiddenFailure>()),
    );
  });
}