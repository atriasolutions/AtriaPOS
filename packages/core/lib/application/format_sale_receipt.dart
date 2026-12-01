import '../domain/domain.dart';
import '../domain/receipt_document.dart';

ReceiptDocument formatSaleReceipt({
  required Store store,
  required Sale sale,
}) {
  return ReceiptDocument(
    storeName: store.legalName,
    saleId: sale.id,
    createdAt: sale.createdAt,
    totalClp: sale.totalClp,
    changeClp: sale.changeClp,
    lines: sale.lines
        .map(
          (l) => ReceiptLine(
            productName: l.productName,
            quantity: l.quantity,
            lineTotalClp: l.lineTotalClp,
          ),
        )
        .toList(),
    payments: sale.payments
        .map(
          (p) => ReceiptPaymentLine(
            label: p.method.apiValue,
            amountClp: p.amountClp,
          ),
        )
        .toList(),
  );
}