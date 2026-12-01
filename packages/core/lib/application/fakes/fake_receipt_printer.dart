import '../ports/receipt_printer.dart';
import '../../domain/receipt_document.dart';

class FakeReceiptPrinter implements ReceiptPrinter {
  ReceiptDocument? lastDocument;
  var failNext = false;

  @override
  Future<ReceiptPrintResult> print(ReceiptDocument document) async {
    if (failNext) {
      failNext = false;
      return const ReceiptPrintResult(ok: false, message: 'fallo simulado');
    }
    lastDocument = document;
    return const ReceiptPrintResult(ok: true);
  }
}