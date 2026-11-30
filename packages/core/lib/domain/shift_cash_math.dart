import 'payment_method.dart';
import 'sale.dart';
import 'sale_status.dart';
import 'shift_cash_movement.dart';

bool saleCountsForShiftTotals(Sale sale) =>
    sale.status != SaleStatus.anulada;

int shiftSalesTotalClp(List<Sale> sales) {
  return sales
      .where(saleCountsForShiftTotals)
      .fold<int>(0, (sum, sale) => sum + sale.totalClp);
}

int shiftExpectedCashFromSalesClp(int openingCashClp, List<Sale> sales) {
  var cash = openingCashClp;
  for (final sale in sales) {
    if (!saleCountsForShiftTotals(sale)) continue;
    final hasCash =
        sale.payments.any((p) => p.method == PaymentMethod.efectivo);
    if (!hasCash) continue;
    final cashIn = sale.payments
        .where((p) => p.method == PaymentMethod.efectivo)
        .fold<int>(0, (sum, p) => sum + p.amountClp);
    cash += cashIn - sale.changeClp;
  }
  return cash;
}

int shiftExpectedCashClp(
  int openingCashClp,
  List<Sale> sales, [
  List<ShiftCashMovement> movements = const [],
]) {
  return shiftExpectedCashFromSalesClp(openingCashClp, sales) +
      shiftCashMovementNetClp(movements);
}