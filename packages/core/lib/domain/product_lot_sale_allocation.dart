/// Desglose de unidades vendidas por lote (SLICE-220).
class ProductLotSaleAllocation {
  const ProductLotSaleAllocation({
    required this.lotRef,
    required this.quantity,
    this.lotExpiry,
  });

  final String lotRef;
  final int quantity;
  final DateTime? lotExpiry;
}