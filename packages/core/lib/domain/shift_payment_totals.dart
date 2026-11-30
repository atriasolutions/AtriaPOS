import 'payment_method.dart';
import 'sale.dart';
import 'shift_cash_math.dart';

Map<PaymentMethod, int> shiftPaymentTotalsClp(List<Sale> sales) {
  final totals = {
    for (final m in PaymentMethod.values) m: 0,
  };
  for (final sale in sales) {
    if (!saleCountsForShiftTotals(sale)) continue;
    for (final payment in sale.payments) {
      totals[payment.method] =
          (totals[payment.method] ?? 0) + payment.amountClp;
    }
  }
  return totals;
}