import 'failures.dart';

enum SaleStatus {
  confirmada('CONFIRMADA'),
  anulada('ANULADA');

  const SaleStatus(this.apiValue);

  final String apiValue;

  static SaleStatus fromApi(String value) {
    final upper = value.trim().toUpperCase();
    for (final status in SaleStatus.values) {
      if (status.apiValue == upper) return status;
    }
    throw ValidationFailure('Estado de venta no válido: $value');
  }

  /// Etiqueta UI plantilla Atria POS.
  String get displayLabelAtriaPos => switch (this) {
        SaleStatus.confirmada => 'Confirmada',
        SaleStatus.anulada => 'Anulada',
      };

  static String displayLabelForApi(String value) {
    try {
      return fromApi(value).displayLabelAtriaPos;
    } on ValidationFailure {
      return value;
    }
  }
}