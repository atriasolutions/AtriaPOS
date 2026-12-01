/// Comprobante de caja interno (no DTE).
class ReceiptDocument {
  const ReceiptDocument({
    required this.storeName,
    required this.saleId,
    required this.createdAt,
    required this.lines,
    required this.totalClp,
    required this.payments,
    this.changeClp = 0,
  });

  final String storeName;
  final String saleId;
  final DateTime createdAt;
  final List<ReceiptLine> lines;
  final int totalClp;
  final List<ReceiptPaymentLine> payments;
  final int changeClp;
}

class ReceiptLine {
  const ReceiptLine({
    required this.productName,
    required this.quantity,
    required this.lineTotalClp,
  });

  final String productName;
  final int quantity;
  final int lineTotalClp;
}

class ReceiptPaymentLine {
  const ReceiptPaymentLine({required this.label, required this.amountClp});

  final String label;
  final int amountClp;
}