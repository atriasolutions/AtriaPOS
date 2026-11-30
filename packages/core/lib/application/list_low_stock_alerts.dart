import '../domain/domain.dart';
import 'auth_helpers.dart';
import 'ports/product_repository.dart';
import 'ports/session_provider.dart';

class LowStockAlertItem {
  const LowStockAlertItem({
    required this.productId,
    required this.name,
    required this.stock,
    required this.lowStockThreshold,
    required this.salePriceClp,
  });

  final ProductId productId;
  final String name;
  final int stock;
  final int lowStockThreshold;
  final int salePriceClp;
}

class LowStockAlertsSnapshot {
  const LowStockAlertsSnapshot({
    required this.asOfUtc,
    required this.defaultLowStockThreshold,
    required this.alertCount,
    required this.items,
  });

  final DateTime asOfUtc;
  final int defaultLowStockThreshold;
  final int alertCount;
  final List<LowStockAlertItem> items;
}

/// RF-022 — listado operativo bajo umbral (sin ranking RF-087).
class ListLowStockAlerts {
  ListLowStockAlerts(this._products, this._sessions);

  final ProductRepository _products;
  final SessionProvider _sessions;

  Future<LowStockAlertsSnapshot> call(StoreId storeId) async {
    AuthPolicy.require(
      requireActiveSession(_sessions),
      Permission.consultarStock,
    );

    final catalog = await _products.listByStore(storeId);
    final items = <LowStockAlertItem>[];
    for (final product in catalog) {
      if (!LowStockPolicy.isLowStock(product)) continue;
      items.add(
        LowStockAlertItem(
          productId: product.id,
          name: product.name,
          stock: product.stock,
          lowStockThreshold: LowStockPolicy.effectiveThreshold(product),
          salePriceClp: product.salePriceClp,
        ),
      );
    }
    items.sort((a, b) {
      final byStock = a.stock.compareTo(b.stock);
      if (byStock != 0) return byStock;
      return a.name.compareTo(b.name);
    });

    return LowStockAlertsSnapshot(
      asOfUtc: DateTime.now().toUtc(),
      defaultLowStockThreshold: LowStockPolicy.defaultLowStockThreshold,
      alertCount: items.length,
      items: items,
    );
  }

  /// Ítems en alerta entre los `productIds` (p. ej. líneas de una venta).
  Future<List<LowStockAlertItem>> forProductIds(
    StoreId storeId,
    Iterable<ProductId> productIds,
  ) async {
    final snapshot = await call(storeId);
    final ids = productIds.toSet();
    return snapshot.items.where((i) => ids.contains(i.productId)).toList();
  }
}