import 'dart:convert';
import 'dart:io';

import 'package:adapters/adapters.dart';
import 'package:core/application/fakes/noop_boleta_delivery.dart';
import 'package:core/application/ports/boleta_delivery_port.dart';
import 'package:core/domain/domain.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:test/test.dart';

void main() {
  test('SC-257-01 factory noop por defecto', () {
    final port = createBoletaDeliveryPort(mode: BoletaDeliveryMode.noop);
    expect(port, isA<NoOpBoletaDeliveryPort>());
  });

  test('SC-257-02 file append JSONL', () async {
    final dir = await Directory.systemTemp.createTemp('atria_boleta_');
    addTearDown(() => dir.deleteSync(recursive: true));
    final path = '${dir.path}${Platform.pathSeparator}out.jsonl';
    final port = createBoletaDeliveryPort(
      mode: BoletaDeliveryMode.file,
      filePath: path,
    );
    await port.deliver(
      BoletaDeliveryRequest(
        storeId: 't1',
        saleId: 'sale_01',
        channel: BoletaDeliveryChannel.correo,
        destination: 'a@b.cl',
        folio: 9,
      ),
    );
    final lines = File(path).readAsLinesSync();
    expect(lines, hasLength(1));
    final map = jsonDecode(lines.single) as Map<String, dynamic>;
    expect(map['saleId'], 'sale_01');
    expect(map['channel'], 'CORREO');
  });

  test('SC-257-03 http webhook 200', () async {
    final client = MockClient((request) async {
      expect(request.url.toString(), 'https://hook.example/enviar');
      expect(request.headers['Content-Type'], 'application/json');
      return http.Response('ok', 200);
    });
    final port = HttpBoletaDeliveryPort(
      url: 'https://hook.example/enviar',
      client: client,
    );
    await port.deliver(
      const BoletaDeliveryRequest(
        storeId: 't1',
        saleId: 'sale_02',
        channel: BoletaDeliveryChannel.whatsapp,
        destination: '+56912345678',
      ),
    );
  });

  test('SC-257-04 http error → VALIDACION', () async {
    final client = MockClient((_) async => http.Response('fail', 502));
    final port = HttpBoletaDeliveryPort(
      url: 'https://hook.example/enviar',
      client: client,
    );
    await expectLater(
      port.deliver(
        const BoletaDeliveryRequest(
          storeId: 't1',
          saleId: 'sale_03',
          channel: BoletaDeliveryChannel.correo,
          destination: 'x@y.cl',
        ),
      ),
      throwsA(isA<ValidationFailure>()),
    );
  });
}