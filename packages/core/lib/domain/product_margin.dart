/// RF-061 — margen sobre precio de venta (DEC-078).
class ProductMargin {
  const ProductMargin({
    required this.marginClp,
    required this.marginPercent,
  });

  final int marginClp;
  final int marginPercent;

  static ProductMargin? fromPrices({
    required int salePriceClp,
    int? costClp,
  }) {
    if (costClp == null) return null;
    final marginClp = salePriceClp - costClp;
    if (salePriceClp <= 0) {
      return ProductMargin(marginClp: marginClp, marginPercent: 0);
    }
    final marginPercent =
        ((marginClp * 100) / salePriceClp).round();
    return ProductMargin(
      marginClp: marginClp,
      marginPercent: marginPercent,
    );
  }
}