import '../../domain/receipt_document.dart';

class ReceiptPrintResult {
  const ReceiptPrintResult({required this.ok, this.message});

  final bool ok;
  final String? message;
}

abstract class ReceiptPrinter {
  Future<ReceiptPrintResult> print(ReceiptDocument document);
}