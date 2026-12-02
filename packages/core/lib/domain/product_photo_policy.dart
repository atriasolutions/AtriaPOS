import 'failures.dart';

/// RF-108: fotos locales JPEG/PNG en disco (SLICE-216).
class ProductPhotoPolicy {
  const ProductPhotoPolicy._();

  static const maxBytes = 2 * 1024 * 1024;

  /// Detecta extensión permitida por firma de archivo.
  static String validateAndInferExtension(List<int> bytes) {
    if (bytes.isEmpty) {
      throw const ValidationFailure('La imagen no puede estar vacía');
    }
    if (bytes.length > maxBytes) {
      throw const ValidationFailure(
        'La imagen supera el tamaño máximo de 2 MB',
      );
    }
    if (bytes.length >= 3 &&
        bytes[0] == 0xFF &&
        bytes[1] == 0xD8 &&
        bytes[2] == 0xFF) {
      return 'jpg';
    }
    if (bytes.length >= 8 &&
        bytes[0] == 0x89 &&
        bytes[1] == 0x50 &&
        bytes[2] == 0x4E &&
        bytes[3] == 0x47) {
      return 'png';
    }
    throw const ValidationFailure(
      'Formato no admitido. Use JPEG o PNG.',
    );
  }
}