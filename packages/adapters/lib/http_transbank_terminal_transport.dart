import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;

import 'transbank_terminal_transport.dart';

/// Cliente al agente driver sandbox en estación (`POST /v1/charges`).
class HttpTransbankTerminalTransport implements TransbankTerminalTransport {
  HttpTransbankTerminalTransport({
    http.Client? client,
    String? baseUrl,
    Duration? timeout,
  })  : _client = client ?? http.Client(),
        _baseUrl = _normalizeBase(
          baseUrl ??
              const String.fromEnvironment(
                'TRANSBANK_SANDBOX_URL',
                defaultValue: 'http://127.0.0.1:8091',
              ),
        ),
        _timeout = timeout ?? const Duration(seconds: 45);

  final http.Client _client;
  final String _baseUrl;
  final Duration _timeout;

  static String _normalizeBase(String raw) {
    final trimmed = raw.trim();
    if (trimmed.isEmpty) {
      return 'http://127.0.0.1:8091';
    }
    return trimmed.endsWith('/') ? trimmed.substring(0, trimmed.length - 1) : trimmed;
  }

  @override
  Future<TransbankChargeTransportResponse> charge(
    TransbankChargeTransportRequest request,
  ) async {
    final uri = Uri.parse('$_baseUrl/v1/charges');
    final body = jsonEncode({
      'storeId': request.storeId,
      'saleDraftId': request.saleDraftId,
      'amountClp': request.amountClp,
      if (request.paymentMethodHint != null)
        'paymentMethodHint': request.paymentMethodHint,
    });
    try {
      final response = await _client
          .post(
            uri,
            headers: {HttpHeaders.contentTypeHeader: 'application/json'},
            body: body,
          )
          .timeout(_timeout);

      if (response.statusCode == 408 ||
          response.statusCode >= 500 ||
          response.body.trim().isEmpty) {
        return const TransbankChargeTransportResponse(
          outcome: TransbankTransportOutcome.timeout,
          message: 'Timeout o error del agente Transbank',
        );
      }

      return _parseBody(response.statusCode, response.body);
    } on SocketException {
      return const TransbankChargeTransportResponse(
        outcome: TransbankTransportOutcome.timeout,
        message: 'Sin conexión al agente Transbank',
      );
    } on HttpException {
      return const TransbankChargeTransportResponse(
        outcome: TransbankTransportOutcome.timeout,
        message: 'Error HTTP agente Transbank',
      );
    } catch (e) {
      return TransbankChargeTransportResponse(
        outcome: TransbankTransportOutcome.timeout,
        message: e.toString(),
      );
    }
  }

  TransbankChargeTransportResponse _parseBody(int statusCode, String raw) {
    Map<String, dynamic>? json;
    try {
      final decoded = jsonDecode(raw);
      if (decoded is Map<String, dynamic>) {
        json = decoded;
      }
    } catch (_) {
      return const TransbankChargeTransportResponse(
        outcome: TransbankTransportOutcome.timeout,
        message: 'Respuesta inválida del agente Transbank',
      );
    }

    final status = (json?['status'] as String?)?.trim().toUpperCase() ?? '';
    if (status == 'APROBADO' ||
        (statusCode >= 200 && statusCode < 300 && status.isEmpty)) {
      return TransbankChargeTransportResponse(
        outcome: TransbankTransportOutcome.aprobado,
        voucherRef: json?['voucherRef'] as String?,
        authorizedAmountClp: json?['authorizedAmountClp'] as int?,
        cardBrand: json?['cardBrand'] as String?,
      );
    }
    if (status == 'RECHAZADO' || statusCode == 402) {
      return TransbankChargeTransportResponse(
        outcome: TransbankTransportOutcome.rechazado,
        message: (json?['message'] as String?) ?? 'Pago rechazado en terminal',
      );
    }
    if (status == 'TIMEOUT' || statusCode == 504) {
      return TransbankChargeTransportResponse(
        outcome: TransbankTransportOutcome.timeout,
        message: (json?['message'] as String?) ??
            'Timeout al comunicar con la terminal',
      );
    }
    return TransbankChargeTransportResponse(
      outcome: TransbankTransportOutcome.rechazado,
      message: 'Estado desconocido del agente: $status',
    );
  }
}