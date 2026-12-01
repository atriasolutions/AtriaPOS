import 'package:flutter/foundation.dart' show visibleForTesting;

/// Evita doble lectura companion + HID en la misma ventana (DEC-027, SC-209-02).
class ScanDedupGate {
  static const defaultWindowMs = 500;

  ScanDedupGate({this.windowMs = defaultWindowMs});

  final int windowMs;

  String? _lastCode;
  int _lastEpochMs = 0;

  bool shouldProcess(String raw) {
    final code = raw.trim();
    if (code.isEmpty) return false;
    final now = DateTime.now().millisecondsSinceEpoch;
    if (_lastCode == code && now - _lastEpochMs < windowMs) {
      return false;
    }
    _lastCode = code;
    _lastEpochMs = now;
    return true;
  }

  @visibleForTesting
  void reset() {
    _lastCode = null;
    _lastEpochMs = 0;
  }
}