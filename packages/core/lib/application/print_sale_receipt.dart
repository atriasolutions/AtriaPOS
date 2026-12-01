import '../domain/failures.dart';
import '../domain/receipt_document.dart';
import 'format_sale_receipt.dart';
import 'ports/receipt_printer.dart';
import 'ports/sale_repository.dart';
import 'ports/store_repository.dart';

class PrintSaleReceiptInput {
  const PrintSaleReceiptInput({
    required this.storeId,
    required this.saleId,
  });

  final String storeId;
  final String saleId;
}

class PrintSaleReceipt {
  PrintSaleReceipt(
    this._sales,
    this._stores,
    this._printer,
  );

  final SaleRepository _sales;
  final StoreRepository _stores;
  final ReceiptPrinter _printer;

  Future<ReceiptPrintResult> call(PrintSaleReceiptInput input) async {
    final sale = await _sales.findById(input.storeId, input.saleId);
    if (sale == null) {
      throw const ValidationFailure('Venta no encontrada');
    }
    final store = await _stores.findById(input.storeId);
    if (store == null) {
      throw const ValidationFailure('Tienda no encontrada');
    }
    final doc = formatSaleReceipt(store: store, sale: sale);
    return _printer.print(doc);
  }
}