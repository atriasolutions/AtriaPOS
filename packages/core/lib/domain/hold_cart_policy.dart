import 'failures.dart';

/// Tope y etiqueta de carros en espera (DEC-075, SLICE-231).
class HoldCartPolicy {
  static const int maxHeldPerShift = 3;
  static const int maxLabelLength = 40;
  static const String defaultLabel = 'En espera';

  static String normalizeLabel(String? raw) {
    final trimmed = (raw ?? '').trim();
    if (trimmed.isEmpty) return defaultLabel;
    if (trimmed.length > maxLabelLength) {
      throw const ValidationFailure(
        'La etiqueta no puede superar 40 caracteres',
      );
    }
    return trimmed;
  }
}
