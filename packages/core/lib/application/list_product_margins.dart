import '../domain/domain.dart';
import 'auth_helpers.dart';
import 'ports/product_repository.dart';
import 'ports/session_provider.dart';

class ProductMarginItem {
  const ProductMarginItem({
    required this.productId,
    required this.name,
    required this.salePriceClp,
    this.costClp,
    this.marginClp,
    this.marginPercent,
  });

  final ProductId productId;
  final String name;
  final int salePriceClp;
  final int? costClp;
  final int? marginClp;
  final int? marginPercent;
}

class ProductMarginsSnapshot {
  const ProductMarginsSnapshot({
    required this.asOfUtc,
    required this.items,
    required this.withCostCount,
  });

  final DateTime asOfUtc;
  final List<ProductMarginItem> items;
  final int withCostCount;
}

/// RF-061 — listado margen por SKU (supervisor).
class ListProductMargins {
  ListProductMargins(this._products, this._sessions);

  final ProductRepository _products;
  final SessionProvider _sessions;

  Future<ProductMarginsSnapshot> call(StoreId storeId) async {
    AuthPolicy.require(
      requireActiveSession(_sessions),
      Permission.consultarReportes,
    );

    final catalog = await _products.listByStore(storeId);
    final items = <ProductMarginItem>[];
    var withCost = 0;
    for (final product in catalog) {
      final margin = ProductMargin.fromPrices(
        salePriceClp: product.salePriceClp,
        costClp: product.costClp,
      );
      if (product.costClp != null) withCost++;
      items.add(
        ProductMarginItem(
          productId: product.id,
          name: product.name,
          salePriceClp: product.salePriceClp,
          costClp: product.costClp,
          marginClp: margin?.marginClp,
          marginPercent: margin?.marginPercent,
        ),
      );
    }
    items.sort((a, b) => a.name.compareTo(b.name));

    return ProductMarginsSnapshot(
      asOfUtc: DateTime.now().toUtc(),
      items: items,
      withCostCount: withCost,
    );
  }
}