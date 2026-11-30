import 'failures.dart';

/// RF-033 v1 — descuento % línea y pack N×M (DEC-071, DEC-008 enteros CLP).
class PromotionPolicy {
  const PromotionPolicy._();

  static int linePercentDiscountClp(int lineSubtotalClp, int percent) {
    if (percent < 1 || percent > 50) {
      throw const ValidationFailure(
        'El porcentaje de descuento debe estar entre 1 y 50',
      );
    }
    if (lineSubtotalClp <= 0) return 0;
    return (lineSubtotalClp * percent + 50) ~/ 100;
  }

  static int packNxMDiscountClp({
    required int quantity,
    required int unitPriceClp,
    required int nPaid,
    required int mFree,
  }) {
    if (nPaid < 1 || mFree < 1) {
      throw const ValidationFailure('Pack inválido: N y M deben ser al menos 1');
    }
    if (quantity <= 0 || unitPriceClp <= 0) return 0;
    final bundleSize = nPaid + mFree;
    final fullBundles = quantity ~/ bundleSize;
    final remainder = quantity % bundleSize;
    final paidUnits = fullBundles * nPaid + (remainder < nPaid ? remainder : nPaid);
    final freeUnits = quantity - paidUnits;
    if (freeUnits <= 0) return 0;
    return freeUnits * unitPriceClp;
  }
}