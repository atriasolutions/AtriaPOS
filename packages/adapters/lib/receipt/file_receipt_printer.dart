import 'dart:io';

import 'package:core/application/ports/receipt_printer.dart';
import 'package:core/domain/receipt_document.dart';

import 'esc_pos_encoder.dart';

/// Imprime a archivo binario ESC/POS (smoke CI / laboratorio).
class FileReceiptPrinter implements ReceiptPrinter {
  FileReceiptPrinter(this.outputPath);

  final String outputPath;

  @override
  Future<ReceiptPrintResult> print(ReceiptDocument document) async {
    try {
      final bytes = encodeReceiptEscPos(document);
      final file = File(outputPath);
      await file.parent.create(recursive: true);
      await file.writeAsBytes(bytes, flush: true);
      return const ReceiptPrintResult(ok: true);
    } catch (e) {
      return ReceiptPrintResult(ok: false, message: e.toString());
    }
  }
}