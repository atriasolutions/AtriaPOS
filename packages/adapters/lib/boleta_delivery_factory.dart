import 'package:core/application/fakes/noop_boleta_delivery.dart';
import 'package:core/application/ports/boleta_delivery_port.dart';

import 'file_boleta_delivery.dart';
import 'http_boleta_delivery.dart';

enum BoletaDeliveryMode { noop, file, http }

BoletaDeliveryMode boletaDeliveryModeFromEnvironment() {
  const raw = String.fromEnvironment('BOLETA_DELIVERY', defaultValue: 'noop');
  return switch (raw) {
    'file' => BoletaDeliveryMode.file,
    'http' => BoletaDeliveryMode.http,
    _ => BoletaDeliveryMode.noop,
  };
}

/// CI/dev: `noop`; tienda: `file` o `http` (`BOLETA_DELIVERY_*`).
BoletaDeliveryPort createBoletaDeliveryPort({
  BoletaDeliveryMode? mode,
  String? filePath,
  String? httpUrl,
}) {
  final resolved = mode ?? boletaDeliveryModeFromEnvironment();
  return switch (resolved) {
    BoletaDeliveryMode.noop => const NoOpBoletaDeliveryPort(),
    BoletaDeliveryMode.file => _filePort(filePath),
    BoletaDeliveryMode.http => _httpPort(httpUrl),
  };
}

BoletaDeliveryPort _filePort(String? filePath) {
  final path =
      filePath ?? const String.fromEnvironment('BOLETA_DELIVERY_FILE_PATH');
  if (path.isEmpty) {
    return const NoOpBoletaDeliveryPort();
  }
  return FileBoletaDeliveryPort(path);
}

BoletaDeliveryPort _httpPort(String? httpUrl) {
  final url =
      httpUrl ?? const String.fromEnvironment('BOLETA_DELIVERY_HTTP_URL');
  if (url.isEmpty) {
    return const NoOpBoletaDeliveryPort();
  }
  return HttpBoletaDeliveryPort(url: url);
}