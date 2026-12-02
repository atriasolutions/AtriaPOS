import 'failures.dart';

/// Medidas informativas (RF-109, DEC-009-R9). No afectan stock ni checkout.
class ProductPhysicalSpecs {
  const ProductPhysicalSpecs({
    this.weightGrams,
    this.lengthCm,
    this.widthCm,
    this.heightCm,
  });

  final int? weightGrams;
  final int? lengthCm;
  final int? widthCm;
  final int? heightCm;

  static void validate({
    int? weightGrams,
    int? lengthCm,
    int? widthCm,
    int? heightCm,
  }) {
    void check(String label, int? value) {
      if (value != null && value < 0) {
        throw ValidationFailure('$label no puede ser negativo');
      }
    }

    check('El peso', weightGrams);
    check('El largo', lengthCm);
    check('El ancho', widthCm);
    check('El alto', heightCm);
  }
}