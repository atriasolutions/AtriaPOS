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
}