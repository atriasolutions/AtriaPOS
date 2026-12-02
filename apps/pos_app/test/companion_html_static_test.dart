import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;

void main() {
  final repoRoot = Directory.current.path.endsWith('pos_app')
      ? Directory(p.join(Directory.current.path, '..', '..')).path
      : Directory.current.path;
  final htmlRoot = p.join(repoRoot, 'apps', 'companion_html');

  test('SC-200-02 index incluye foto capture=environment', () {
    final index = File(p.join(htmlRoot, 'index.html'));
    expect(index.existsSync(), isTrue);
    final body = index.readAsStringSync();
    expect(body, contains('capture="environment"'));
    expect(body, contains('Fotografiar código'));
    expect(body, isNot(contains('getUserMedia')));
  });

  test('SC-234-01 index incluye preview y envío confirmado', () {
    final index = File(p.join(htmlRoot, 'index.html'));
    final body = index.readAsStringSync();
    expect(body, contains('id="photo_preview"'));
    expect(body, contains('id="capture_tips"'));
    expect(body, contains('id="send_detected_button"'));
    expect(body, contains('id="retry_photo_button"'));
    expect(body, contains('Enviar a la caja'));
    expect(body, contains('Otra foto'));
  });

  test('SC-234-02 app.js no envía automático tras decode', () {
    final app = File(p.join(htmlRoot, 'js', 'app.js'));
    final body = app.readAsStringSync();
    expect(body, contains('showConfirmForCode'));
    expect(body, contains('pendingCode'));
    expect(body, isNot(contains('await submitCode(codes[0])')));
  });

  test('SC-201-02 vendor zxing-wasm presente', () {
    final vendor = Directory(p.join(htmlRoot, 'vendor', 'zxing-wasm'));
    expect(vendor.existsSync(), isTrue);
    final wasm = vendor
        .listSync(recursive: true)
        .whereType<File>()
        .any((f) => f.path.endsWith('.wasm'));
    expect(wasm, isTrue, reason: 'Falta .wasm en vendor (npm install)');
  });
}