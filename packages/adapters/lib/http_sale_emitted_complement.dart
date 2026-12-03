import 'dart:convert';

import 'package:core/application/ports/sale_emitted_complement_port.dart';
import 'package:http/http.dart' as http;

/// Webhook POST al emitir venta (DEC-088); fallo no revierte venta (R-K4 en núcleo).
class HttpSaleEmittedComplementPort implements SaleEmittedComplementPort {
  HttpSaleEmittedComplementPort({
    required String url,
    http.Client? client,
    Duration? timeout,
    String? bearerToken,
  })  : _uri = Uri.parse(url),
        _client = client ?? http.Client(),
        _timeout = timeout ?? const Duration(seconds: 5),
        _bearerToken = bearerToken ??
            const String.fromEnvironment('SALE_EMITTED_HTTP_TOKEN');

  final Uri _uri;
  final http.Client _client;
  final Duration _timeout;
  final String _bearerToken;

  @override
  Future<void> onSaleEmitted(SaleEmittedComplementEvent event) async {
    final headers = <String, String>{'Content-Type': 'application/json'};
    if (_bearerToken.isNotEmpty) {
      headers['Authorization'] = 'Bearer $_bearerToken';
    }
    final body = jsonEncode({
      'storeId': event.storeId,
      'saleId': event.saleId,
      'totalClp': event.totalClp,
      'documentType': event.dteDocumentType,
      if (event.folio != null) 'folio': event.folio,
      if (event.emittedAt != null)
        'emittedAt': event.emittedAt!.toUtc().toIso8601String(),
    });
    final response = await _client
        .post(_uri, headers: headers, body: body)
        .timeout(_timeout);
    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw StateError(
        'Complemento venta emitida: webhook respondió ${response.statusCode}',
      );
    }
  }
}