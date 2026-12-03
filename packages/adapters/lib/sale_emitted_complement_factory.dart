import 'package:core/application/fakes/noop_sale_emitted_complement.dart';
import 'package:core/application/ports/sale_emitted_complement_port.dart';

import 'http_sale_emitted_complement.dart';

enum SaleEmittedComplementMode { noop, http }

SaleEmittedComplementMode saleEmittedComplementModeFromEnvironment() {
  const raw =
      String.fromEnvironment('SALE_EMITTED_COMPLEMENT', defaultValue: 'noop');
  return raw == 'http'
      ? SaleEmittedComplementMode.http
      : SaleEmittedComplementMode.noop;
}

SaleEmittedComplementPort createSaleEmittedComplementPort({
  SaleEmittedComplementMode? mode,
  String? httpUrl,
}) {
  final resolved = mode ?? saleEmittedComplementModeFromEnvironment();
  return switch (resolved) {
    SaleEmittedComplementMode.noop =>
      const NoOpSaleEmittedComplementPort(),
    SaleEmittedComplementMode.http => _httpPort(httpUrl),
  };
}

SaleEmittedComplementPort _httpPort(String? httpUrl) {
  final url =
      httpUrl ?? const String.fromEnvironment('SALE_EMITTED_HTTP_URL');
  if (url.isEmpty) {
    return const NoOpSaleEmittedComplementPort();
  }
  return HttpSaleEmittedComplementPort(url: url);
}