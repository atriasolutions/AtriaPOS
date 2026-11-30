import 'cart_line.dart';
import 'product_id.dart';

class SaleLine {
  SaleLine({
    required this.productId,
    required this.productName,
    required this.quantity,
    required this.unitPriceClp,
    this.discountClp = 0,
    this.promoId,
  });

  final ProductId productId;
  final String productName;
  final int quantity;
  final int unitPriceClp;
  final int discountClp;
  final String? promoId;

  int get lineSubtotalClp => quantity * unitPriceClp;

  int get lineTotalClp => lineSubtotalClp - discountClp;

  factory SaleLine.fromCartLine(CartLine line) => SaleLine(
        productId: line.productId,
        productName: line.productName,
        quantity: line.quantity,
        unitPriceClp: line.unitPriceClp,
        discountClp: line.discountClp,
        promoId: line.promoId,
      );
}