import 'failures.dart';

const int shortPluMaxLength = 16;
final RegExp _shortPluPattern = RegExp(r'^[A-Za-z0-9-]{1,16}$');

/// PLU interno opcional por tienda (SLICE-235).
class ProductShortPlu {
  ProductShortPlu._();

  static String? normalize(String? raw) {
    if (raw == null) return null;
    final trimmed = raw.trim();
    if (trimmed.isEmpty) return null;
    return trimmed.toUpperCase();
  }

  static void validateFormat(String normalized) {
    if (!_shortPluPattern.hasMatch(normalized)) {
      throw const ValidationFailure(
        'El PLU debe tener 1 a 16 caracteres (letras, números o guion)',
      );
    }
  }
}