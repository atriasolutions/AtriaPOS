import 'dart:io';

import 'package:core/application/ports/receipt_printer.dart';
import 'package:core/domain/receipt_document.dart';

import 'esc_pos_encoder.dart';

/// ESC/POS por TCP (puerto 9100 habitual).
class NetworkReceiptPrinter implements ReceiptPrinter {
  NetworkReceiptPrinter({
    required this.host,
    this.port = 9100,
    this.connectTimeout = const Duration(seconds: 3),
  });

  final String host;
  final int port;
  final Duration connectTimeout;

  @override
  Future<ReceiptPrintResult> print(ReceiptDocument document) async {
    try {
      final socket = await Socket.connect(host, port, timeout: connectTimeout);
      final bytes = encodeReceiptEscPos(document);
      socket.add(bytes);
      await socket.flush();
      await socket.close();
      return const ReceiptPrintResult(ok: true);
    } catch (e) {
      return ReceiptPrintResult(ok: false, message: e.toString());
    }
  }
}