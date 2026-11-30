import 'package:core/domain/domain.dart';
import 'package:test/test.dart';

void main() {
  test('SC-187-04 catálogo incluye mayorista con vendedor', () {
    final mayorista = StoreOperationalPresetRegistry.resolve(
      StoreOperationalPresetId.mayorista,
    );
    expect(mayorista.overrides.sellerCodeRequired, isTrue);
    expect(mayorista.overrides.invoiceCheckoutEnabled, isTrue);
  });

  test('SC-192-01 negocio_barrio bundle doc 24', () {
    final barrio = StoreOperationalPresetRegistry.resolve(
      StoreOperationalPresetId.negocioBarrio,
    );
    expect(barrio.id.apiValue, 'negocio_barrio');
    expect(barrio.overrides.barcodeRequired, isTrue);
    expect(barrio.overrides.receiptRequiresGuiaLote, isTrue);
    expect(barrio.overrides.trackExpiryOnReceipt, isTrue);
    expect(barrio.overrides.inventoryCloseEnabled, isFalse);
    expect(barrio.overrides.dteEnabled, isTrue);
  });
}