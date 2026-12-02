import 'product.dart';

/// Umbral stock bajo (RF-087 / RF-022).
class LowStockPolicy {
  static const defaultLowStockThreshold = 5;

  static int effectiveThreshold(Product product) =>
      product.lowStockThreshold ?? defaultLowStockThreshold;

  static bool isLowStock(Product product) =>
      product.stock <= effectiveThreshold(product);

  /// Unidades a pedir para llegar al umbral (DEC-075). Cero si stock ≥ umbral.
  static int suggestedRestockQty(Product product) {
    final gap = effectiveThreshold(product) - product.stock;
    return gap > 0 ? gap : 0;
  }
}