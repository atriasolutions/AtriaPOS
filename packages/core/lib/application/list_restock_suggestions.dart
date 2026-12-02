import '../domain/domain.dart';
import 'auth_helpers.dart';
import 'ports/product_repository.dart';
import 'ports/session_provider.dart';

class RestockSuggestionItem {
  const RestockSuggestionItem({
    required this.productId,
    required this.name,
    required this.stock,
    required this.lowStockThreshold,
    required this.suggestedQty,
  });

  final ProductId productId;
  final String name;
  final int stock;
  final int lowStockThreshold;
  final int suggestedQty;
}

class RestockSuggestionsSnapshot {
  const RestockSuggestionsSnapshot({
    required this.asOfUtc,
    required this.defaultLowStockThreshold,
    required this.items,
  });

  final DateTime asOfUtc;
  final int defaultLowStockThreshold;
  final List<RestockSuggestionItem> items;
}

/// RF-022 ext. — “pedir X” = umbral − stock; no es OC (DEC-075).
class ListRestockSuggestions {
  ListRestockSuggestions(this._products, this._sessions);

  final ProductRepository _products;
  final SessionProvider _sessions;

  Future<RestockSuggestionsSnapshot> call(StoreId storeId) async {
    AuthPolicy.require(
      requireActiveSession(_sessions),
      Permission.consultarReportes,
    );

    final catalog = await _products.listByStore(storeId);
    final items = <RestockSuggestionItem>[];
    for (final product in catalog) {
      final qty = LowStockPolicy.suggestedRestockQty(product);
      if (qty <= 0) continue;
      items.add(
        RestockSuggestionItem(
          productId: product.id,
          name: product.name,
          stock: product.stock,
          lowStockThreshold: LowStockPolicy.effectiveThreshold(product),
          suggestedQty: qty,
        ),
      );
    }
    items.sort((a, b) {
      final byQty = b.suggestedQty.compareTo(a.suggestedQty);
      if (byQty != 0) return byQty;
      return a.name.compareTo(b.name);
    });

    return RestockSuggestionsSnapshot(
      asOfUtc: DateTime.now().toUtc(),
      defaultLowStockThreshold: LowStockPolicy.defaultLowStockThreshold,
      items: items,
    );
  }
}
