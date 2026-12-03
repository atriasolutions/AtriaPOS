import 'dart:convert';

import 'package:core/application/ports/boleta_delivery_port.dart';
import 'package:core/domain/domain.dart';
import 'package:http/http.dart' as http;

/// Webhook genérico POST JSON (DEC-088); credenciales vía entorno local.
class HttpBoletaDeliveryPort implements BoletaDeliveryPort {
  HttpBoletaDeliveryPort({
    required String url,
    http.Client? client,
    Duration? timeout,
    String? bearerToken,
  })  : _uri = Uri.parse(url),
        _client = client ?? http.Client(),
        _timeout = timeout ?? const Duration(seconds: 10),
        _bearerToken = bearerToken ??
            const String.fromEnvironment('BOLETA_DELIVERY_HTTP_TOKEN');

  final Uri _uri;
  final http.Client _client;
  final Duration _timeout;
  final String _bearerToken;

  @override
  Future<void> deliver(BoletaDeliveryRequest request) async {
    final headers = <String, String>{
      'Content-Type': 'application/json',
    };
    if (_bearerToken.isNotEmpty) {
      headers['Authorization'] = 'Bearer $_bearerToken';
    }
    final body = jsonEncode({
      'storeId': request.storeId,
      'saleId': request.saleId,
      'channel': request.channel.apiValue,
      'destination': request.destination,
      if (request.folio != null) 'folio': request.folio,
      if (request.pdfUrl != null) 'pdfUrl': request.pdfUrl,
    });
    final response = await _client
        .post(_uri, headers: headers, body: body)
        .timeout(_timeout);
    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw const ValidationFailure('No se pudo enviar boleta al webhook');
    }
  }
}