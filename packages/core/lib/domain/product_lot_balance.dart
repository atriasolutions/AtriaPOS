import 'failures.dart';
import 'product_id.dart';
import 'store_id.dart';

/// Saldo de unidades por lote en un SKU (RF-085 ext., SLICE-219).
class ProductLotBalance {
  const ProductLotBalance({
    required this.storeId,
    required this.productId,
    required this.lotRef,
    required this.quantity,
    this.lotExpiry,
  });

  final StoreId storeId;
  final ProductId productId;
  final String lotRef;
  final int quantity;
  final DateTime? lotExpiry;

  ProductLotBalance withConsumption(int delta) {
    if (delta <= 0) {
      throw const ValidationFailure('El consumo por lote debe ser mayor a cero');
    }
    if (delta > quantity) {
      throw const ValidationFailure('No hay unidades suficientes en el lote');
    }
    return ProductLotBalance(
      storeId: storeId,
      productId: productId,
      lotRef: lotRef,
      quantity: quantity - delta,
      lotExpiry: lotExpiry,
    );
  }

  ProductLotBalance withReceipt(int delta, {DateTime? lotExpiry}) {
    if (delta <= 0) {
      throw const ValidationFailure(
        'El ingreso por lote debe ser mayor a cero',
      );
    }
    return ProductLotBalance(
      storeId: storeId,
      productId: productId,
      lotRef: lotRef,
      quantity: quantity + delta,
      lotExpiry: lotExpiry ?? this.lotExpiry,
    );
  }

  static int compareFefo(ProductLotBalance a, ProductLotBalance b) {
    final aExp = a.lotExpiry;
    final bExp = b.lotExpiry;
    if (aExp == null && bExp == null) {
      return a.lotRef.compareTo(b.lotRef);
    }
    if (aExp == null) return 1;
    if (bExp == null) return -1;
    final cmp = aExp.compareTo(bExp);
    if (cmp != 0) return cmp;
    return a.lotRef.compareTo(b.lotRef);
  }
}