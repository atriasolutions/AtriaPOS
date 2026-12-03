import 'dart:convert';
import 'dart:io';

import 'package:core/application/ports/boleta_delivery_port.dart';

/// Registro local JSONL para integradores (DEC-088); ruta fuera del repo.
class FileBoletaDeliveryPort implements BoletaDeliveryPort {
  FileBoletaDeliveryPort(this._filePath);

  final String _filePath;

  @override
  Future<void> deliver(BoletaDeliveryRequest request) async {
    final file = File(_filePath);
    await file.parent.create(recursive: true);
    final line = jsonEncode({
      'storeId': request.storeId,
      'saleId': request.saleId,
      'channel': request.channel.apiValue,
      'destination': request.destination,
      if (request.folio != null) 'folio': request.folio,
      if (request.pdfUrl != null) 'pdfUrl': request.pdfUrl,
      'recordedAt': DateTime.now().toUtc().toIso8601String(),
    });
    await file.writeAsString('$line\n', mode: FileMode.append, flush: true);
  }
}