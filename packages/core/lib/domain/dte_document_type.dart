/// Tipos DTE SII usados en Atria POS.
abstract final class DteDocumentType {
  static const int boleta = 39;
  static const int factura = 33;
  static const int notaCredito = 61;

  static String displayLabel(int code) => switch (code) {
        boleta => 'Boleta',
        factura => 'Factura',
        notaCredito => 'Nota de crédito',
        _ => 'Documento $code',
      };
}