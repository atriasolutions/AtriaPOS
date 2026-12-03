import 'package:core/domain/product_margin.dart';
import 'package:test/test.dart';

void main() {
  test('SC-236-01 calcula margen cuando hay costo', () {
    final m = ProductMargin.fromPrices(salePriceClp: 1000, costClp: 600);
    expect(m, isNotNull);
    expect(m!.marginClp, 400);
    expect(m.marginPercent, 40);
  });

  test('SC-236-02 sin costo no hay margen', () {
    expect(
      ProductMargin.fromPrices(salePriceClp: 1000, costClp: null),
      isNull,
    );
  });

  test('SC-236-03 margen negativo si costo supera venta', () {
    final m = ProductMargin.fromPrices(salePriceClp: 500, costClp: 800);
    expect(m!.marginClp, -300);
    expect(m.marginPercent, -60);
  });
}