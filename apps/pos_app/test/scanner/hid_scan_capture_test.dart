import 'package:flutter_test/flutter_test.dart';
import 'package:pos_app/scanner/scan_dedup_gate.dart';

void main() {
  test('SC-209-02 dedup bloquea segunda lectura en <500ms', () {
    final gate = ScanDedupGate();
    expect(gate.shouldProcess('7801234567890'), isTrue);
    expect(gate.shouldProcess('7801234567890'), isFalse);
    gate.reset();
    expect(gate.shouldProcess('7801234567890'), isTrue);
  });

  test('códigos distintos no se bloquean', () {
    final gate = ScanDedupGate();
    expect(gate.shouldProcess('111'), isTrue);
    expect(gate.shouldProcess('222'), isTrue);
  });
}